# Hello World API on OKE

The service returns JSON from `GET /hello` and `GET /healthz` on port 8080.
The Deployment uses a non-root container with a read-only root filesystem.
Kustomize mounts the API source into the official Python runtime and creates a
`ClusterIP` Service. The demo needs no image build or registry push.

## Local Request

Run from this directory in one terminal.

```bash
BIND_ADDRESS=127.0.0.1 python3 app.py
```

In a second terminal, request both endpoints.

```bash
curl --fail http://127.0.0.1:8080/hello
curl --fail http://127.0.0.1:8080/healthz
```

Run `python3 test-origin-tls.py` to exercise the Hello API with a temporary
local CA and client certificate. The test also checks the Apigee bundle's
TLS, routing, and API key policy wiring. It requires OpenSSL on `PATH`.

## Temporary OKE Smoke Test

Use an approved existing cluster with worker capacity and access to the
Python image. Install the OCI CLI and kubectl. The operator needs access to
the cluster API, permission to create and delete a temporary namespace, and
permission to manage its workloads and use `kubectl exec`. Connect to the
cluster's VCN before using a private Kubernetes endpoint.

```bash
OKE_CLUSTER_ID=ocid1.cluster.oc1.example \
OKE_REGION=af-johannesburg-1 \
OCI_CLI_PROFILE=DEFAULT \
bash smoke-oke.sh
```

Set `OKE_KUBE_ENDPOINT=PUBLIC_ENDPOINT` if the approved cluster uses a public
Kubernetes endpoint. The runner creates a temporary kubeconfig and checks the
Kubernetes API server over TLS. It then deploys the API in a unique namespace,
verifies both endpoints through the Service, and deletes the namespace after
checking its ownership label. It checks that the namespace is absent after
deletion.
See the [OCI CLI kubeconfig command](https://docs.oracle.com/en-us/iaas/tools/oci-cli/latest/oci_cli_docs/cmdref/ce/cluster/create-kubeconfig.html).

For a new disposable cluster, follow the
[OKE lab runbook](../../../../docs/multicloud/OKE-HELLO-API-LAB.md). The
[December 29 evidence](../../../../docs/OKE-HELLO-API-VALIDATION-20261229.md)
records the live infrastructure checks, workload blocker, and teardown.

## Apigee Upstream

For a persistent Apigee proxy, place the Service behind a TLS-enabled OKE
ingress that validates Apigee's client certificate. Apply the manifests in
the namespace selected for that integration, and point the ingress at
`hello-api:8080`. Operators who build a custom image can use the included
Dockerfile and publish it through their approved registry. See the
[Apigee and OKE guide](../README.md) for target connectivity and certificates.
