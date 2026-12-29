"""Exercise HelloHandler over loopback mTLS and check the Apigee proxy XML."""

import json
import ssl
import subprocess
import tempfile
import threading
import unittest
from http.client import HTTPSConnection
from http.server import ThreadingHTTPServer
from pathlib import Path
from xml.etree import ElementTree

from app import HelloHandler


def openssl(directory, *args):
    subprocess.run(
        ["openssl", *args],
        cwd=directory,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        check=True,
    )


def create_test_certificates(directory):
    ca_config = directory / "ca.cnf"
    ca_config.write_text(
        "[req]\n"
        "distinguished_name = subject\n"
        "[subject]\n"
        "[ca_extensions]\n"
        "basicConstraints = critical,CA:TRUE,pathlen:0\n"
        "keyUsage = critical,keyCertSign,cRLSign\n",
        encoding="utf-8",
    )
    openssl(
        directory, "req", "-x509", "-newkey", "rsa:2048", "-nodes", "-sha256",
        "-days", "1", "-subj", "/CN=Apigee OKE Test CA", "-config", ca_config.name,
        "-extensions", "ca_extensions", "-keyout", "ca.key", "-out", "ca.pem",
    )

    for purpose, extended_usage in (("origin", "serverAuth"), ("client", "clientAuth")):
        extensions = directory / f"{purpose}.cnf"
        san = "subjectAltName = DNS:localhost\n" if purpose == "origin" else ""
        extensions.write_text(
            "basicConstraints = critical,CA:FALSE\n"
            "keyUsage = critical,digitalSignature,keyEncipherment\n"
            f"extendedKeyUsage = {extended_usage}\n{san}",
            encoding="utf-8",
        )
        openssl(
            directory, "req", "-new", "-newkey", "rsa:2048", "-nodes",
            "-subj", f"/CN={purpose}", "-keyout", f"{purpose}.key",
            "-out", f"{purpose}.csr",
        )
        openssl(
            directory, "x509", "-req", "-in", f"{purpose}.csr",
            "-CA", "ca.pem", "-CAkey", "ca.key", "-CAcreateserial",
            "-out", f"{purpose}.pem", "-days", "1", "-sha256",
            "-extfile", extensions.name,
        )


class QuietHelloHandler(HelloHandler):
    def log_message(self, *_args):
        pass


class OriginTLSTest(unittest.TestCase):
    def request_json(self, host, port, path, context):
        connection = HTTPSConnection(host, port, timeout=5, context=context)
        try:
            connection.request("GET", path)
            response = connection.getresponse()
            self.assertEqual(response.status, 200)
            self.assertEqual(response.headers.get_content_type(), "application/json")
            return json.loads(response.read())
        finally:
            connection.close()

    def test_origin_requires_mutual_tls(self):
        with tempfile.TemporaryDirectory(prefix="oke-origin-tls-") as workdir:
            directory = Path(workdir)
            create_test_certificates(directory)

            server_context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
            server_context.minimum_version = ssl.TLSVersion.TLSv1_2
            server_context.load_cert_chain(directory / "origin.pem", directory / "origin.key")
            server_context.load_verify_locations(directory / "ca.pem")
            server_context.verify_mode = ssl.CERT_REQUIRED
            authorized = ssl.create_default_context(cafile=directory / "ca.pem")
            authorized.load_cert_chain(directory / "client.pem", directory / "client.key")
            no_certificate = ssl.create_default_context(cafile=directory / "ca.pem")
            # In TLS 1.2 the client observes the handshake failure before writing HTTP.
            no_certificate.maximum_version = ssl.TLSVersion.TLSv1_2

            with ThreadingHTTPServer(("127.0.0.1", 0), QuietHelloHandler) as server:
                port = server.server_port
                server.socket = server_context.wrap_socket(server.socket, server_side=True)
                serving = threading.Thread(target=server.serve_forever)
                serving.start()
                try:
                    with self.subTest("hello returns OKE JSON"):
                        self.assertEqual(
                            self.request_json("localhost", port, "/hello", authorized),
                            {"message": "Hello, world!", "platform": "OKE"},
                        )
                    with self.subTest("health returns ready status"):
                        self.assertEqual(
                            self.request_json("localhost", port, "/healthz", authorized),
                            {"status": "ok"},
                        )
                    with self.subTest("omitting the client certificate fails TLS"):
                        with self.assertRaises(ssl.SSLError):
                            self.request_json("localhost", port, "/hello", no_certificate)
                    with self.subTest("origin certificate only covers localhost DNS"):
                        with self.assertRaises(ssl.SSLCertVerificationError) as error:
                            self.request_json("127.0.0.1", port, "/hello", authorized)
                        self.assertIn("mismatch", error.exception.verify_message.lower())
                finally:
                    server.shutdown()
                    serving.join()

    def test_apigee_proxy_configures_the_same_trust_boundaries(self):
        proxy_dir = Path(__file__).resolve().parent.parent / "proxy"
        target = ElementTree.parse(proxy_dir / "target-endpoint.xml.tftpl").getroot()
        connection = target.find("HTTPTargetConnection")
        self.assertEqual(connection.findtext("URL"), "https://${target_hostname}")
        tls = connection.find("SSLInfo")
        self.assertEqual(tls.findtext("Enabled"), "true")
        self.assertEqual(tls.findtext("Enforce"), "true")
        self.assertEqual(tls.findtext("ClientAuthEnabled"), "true")
        self.assertEqual(tls.findtext("KeyStore"), "ref://${client_keystore_ref}")
        self.assertEqual(tls.findtext("KeyAlias"), "${client_key_alias}")
        self.assertEqual(tls.findtext("TrustStore"), "ref://${server_truststore_ref}")

        proxy = ElementTree.parse(proxy_dir / "proxy-endpoint.xml.tftpl").getroot()
        steps = [step.text for step in proxy.findall("PreFlow/Request/Step/Name")]
        self.assertEqual(steps, ["Verify-Client-Key", "Remove-Client-Key"])
        self.assertEqual(proxy.findtext("RouteRule/TargetEndpoint"), target.get("name"))

        verify = ElementTree.parse(proxy_dir / "verify-client-key.xml").getroot()
        self.assertEqual(verify.get("continueOnError"), "false")
        self.assertEqual(verify.find("APIKey").get("ref"), "request.header.x-api-key")
        remove = ElementTree.parse(proxy_dir / "remove-client-key.xml").getroot()
        self.assertEqual(remove.find("Remove/Headers/Header").get("name"), "x-api-key")


if __name__ == "__main__":
    unittest.main(verbosity=2)
