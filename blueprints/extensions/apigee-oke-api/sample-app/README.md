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
Kubernetes endpoint. The runner creates a temporary kubeconfig, deploys the API
in a unique namespace, verifies both endpoints through the Service, and then
deletes that namespace and checks that it is absent. It uses an ownership
label before deletion and leaves the existing cluster and node pools in place.
See the [OCI CLI kubeconfig command](https://docs.oracle.com/en-us/iaas/tools/oci-cli/latest/oci_cli_docs/cmdref/ce/cluster/create-kubeconfig.html).

## Apigee Upstream

For a persistent Apigee proxy, place the Service behind a TLS-enabled OKE
ingress that validates Apigee's client certificate. Apply the manifests in
the namespace selected for that integration, and point the ingress at
`hello-api:8080`. Operators who build a custom image can use the included
Dockerfile and publish it through their approved registry. See the
[Apigee and OKE guide](../README.md) for target connectivity and certificates.
