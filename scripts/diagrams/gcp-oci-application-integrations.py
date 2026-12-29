#!/usr/bin/env python3
"""Build the GKE database client and Apigee to OKE architecture overviews."""

import argparse
import importlib.util
import os
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[2]
BUILDER = Path(
    os.environ.get("OCI_DIAGRAM_SKILL", Path.home() / ".codex/skills/oci-architecture-diagrams")
)
TOOLKIT = os.environ.get("OCI_TOOLKIT", str(BUILDER / "toolkit"))
sys.path.insert(0, str(BUILDER / "scripts"))
from ocidraw import Diagram

icons_spec = importlib.util.spec_from_file_location(
    "cloud_icons", Path(__file__).with_name("cloud-icons.py")
)
cloud_icons = importlib.util.module_from_spec(icons_spec)
icons_spec.loader.exec_module(cloud_icons)


def database_gke():
    title = "Private GKE application with Oracle Database@Google Cloud"
    diagram = Diagram(toolkit=TOOLKIT, title=title)
    diagram.text(title, 32, 18, 1520, 46, size=26, bold=True)
    diagram.text(
        "Secret access uses the GKE workload identity. Database sessions use the private TCPS endpoint.",
        32, 70, 1520, 25, size=14,
    )

    google = diagram.group("thirdparty", "Google Cloud / Existing GKE project and VPC", 32, 112, 1020, 520)
    oracle = diagram.group(
        "region", "OCI / Oracle Database@Google Cloud", 1160, 112, 430, 520
    )
    network = diagram.group("component", "", 26, 175, 376, 253, parent=oracle)
    diagram.text(
        "Existing ODB Network and subnet", 20, 14, 335, 30,
        parent=network, size=16, bold=True, align="center",
    )
    cluster = diagram.group("component", "", 40, 190, 780, 226, parent=google)
    diagram.text(
        "Existing private GKE cluster", 20, 14, 250, 24, parent=cluster, size=16, bold=True
    )
    cloud_icons.icon(
        diagram, "google_container_cluster", 120, 108, parent=cluster, size=64,
        label="GKE", label_pos="bottom",
    )
    secrets = diagram.box(
        "Existing Secret Manager secrets\nDatabase user/password and optional wallet",
        260, 58, 375, 86, parent=google, kind="thirdparty_component",
    )
    pod = diagram.box(
        "Application Pod\nExample service account oracle-client\nExample namespace oracle-app",
        220, 62, 375, 122, parent=cluster,
    )
    database = diagram.icon(
        "Autonomous Database", 188, 138, parent=network, size=70,
        label="Existing Autonomous AI Database\nPrivate TCPS endpoint", label_pos="bottom",
    )
    diagram.connect(
        pod, secrets,
        label="GKE Workload Identity Federation / Secret Manager CSI mount",
        straight=True, exit=(0.5, 0), entry=(0.5, 1), label_offset=(180, 0),
    )
    diagram.connect(
        pod, database,
        label="Private TCPS\nApproved VPC routes and DNS",
        straight=True, exit=(1, 0.5), entry=(0, 0.5), label_offset=(0, -28),
    )
    diagram.text(
        "The Terraform root grants Secret Accessor on explicit secret IDs to the exact KSA principal.",
        42, 453, 930, 34, parent=google, size=14,
    )
    return diagram


def apigee_oke():
    title = "Apigee X to an OKE Hello API over HTTPS and mTLS"
    diagram = Diagram(toolkit=TOOLKIT, title=title)
    diagram.text(title, 32, 18, 1820, 46, size=26, bold=True)
    diagram.text(
        "The proxy verifies the client API key and forwards to an existing operator-managed ingress.",
        32, 70, 1820, 26, size=14,
    )
    google = diagram.group("thirdparty", "Google Cloud / Existing Apigee X", 324, 114, 465, 455)
    oracle = diagram.group("region", "OCI / Existing OKE cluster and ingress", 920, 114, 948, 455)
    client = diagram.box("API client", 32, 300, 136, 88, kind="thirdparty_component")
    proxy = diagram.box(
        "Apigee API proxy\nExisting environment group hostname",
        53, 174, 354, 112, parent=google, kind="thirdparty_component",
    )
    ingress = diagram.box(
        "Existing OCI ingress\nRequires the Apigee client certificate",
        58, 174, 232, 112, parent=oracle,
    )
    service = diagram.box(
        "Kubernetes ClusterIP\nhello-api:8080", 377, 174, 202, 112, parent=oracle,
    )
    pods = diagram.box("Ready Hello API Pods\nGET /hello", 666, 174, 223, 112, parent=oracle)
    diagram.icon(
        "OCI Container Engine for Kubernetes", 480, 91, parent=oracle, size=63, label="OKE"
    )
    diagram.connect(
        client, proxy, label="HTTPS / x-api-key", straight=True,
        exit=(1, 0.5), entry=(0, 0.5), label_offset=(0, -27),
    )
    diagram.connect(
        proxy, ingress, label="HTTPS + mTLS / TCP 443", straight=True,
        exit=(1, 0.5), entry=(0, 0.5), label_offset=(0, -27),
    )
    diagram.connect(
        ingress, service, label="Service routing", straight=True,
        exit=(1, 0.5), entry=(0, 0.5), label_offset=(0, -27),
    )
    diagram.connect(
        service, pods, label="Ready endpoints", straight=True,
        exit=(1, 0.5), entry=(0, 0.5), label_offset=(0, -27),
    )
    diagram.text(
        "GET /oke-api/hello\nVerify API product key and remove x-api-key before forwarding.",
        55, 330, 350, 62, parent=google, size=14,
    )
    diagram.text(
        "The ingress forwards GET /hello to its existing ClusterIP target.",
        58, 330, 810, 42, parent=oracle, size=14,
    )
    return diagram


BUILDERS = {
    "data-platform/oracle-database-gcp-gke": database_gke,
    "extensions/apigee-oke-api": apigee_oke,
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output-dir", type=Path, default=ROOT / "blueprints")
    parser.add_argument("--render", action="store_true", help="Export PNGs with draw.io Desktop")
    args = parser.parse_args()

    for slug, build in BUILDERS.items():
        diagram = build()
        warnings = diagram.check()
        if warnings:
            raise RuntimeError(f"{slug}: {warnings}")
        path = args.output_dir / slug / "architecture/architecture.drawio"
        path.parent.mkdir(parents=True, exist_ok=True)
        diagram.save(str(path))
        with path.open("a", encoding="utf-8") as stream:
            stream.write("\n")
        if args.render and not diagram.render(str(path.with_suffix(".png")), scale=1.5):
            raise RuntimeError(f"draw.io Desktop did not export {path}")


if __name__ == "__main__":
    main()
