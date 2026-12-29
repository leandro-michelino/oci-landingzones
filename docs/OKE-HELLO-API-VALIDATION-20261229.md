# OKE Hello World lab validation, 2026-12-29

This follow-up covers the OCI infrastructure for the
[Apigee X with an OKE Hello World API blueprint](../blueprints/extensions/apigee-oke-api/)
at source commit `7656afd`. See the [lab runbook](multicloud/OKE-HELLO-API-LAB.md)
and the earlier [repository integration review](REPOSITORY-DOCUMENTATION-REVIEW-20261229.md).

The later [Evaluation and private OKE validation](APIGEE-OKE-EVALUATION-VALIDATION-20261229.md)
records the successful workload and cross-cloud tests in a separate lab run.

## Scope and results

| Check | Observed result |
| --- | --- |
| OCI region and tooling | `af-johannesburg-1`. OCI SDK 2.195.1 performed the managed infrastructure operations. OCI CLI 3.99.1 generated the kubeconfig and kubectl 1.33.0 performed the endpoint checks. |
| OCI networking | Created an isolated VCN with two subnets, two route tables, two security lists, and three gateways. Verified all ten names and their ownership tags against the OCI API. The public API subnet had scoped TCP/6443 ingress and the worker subnet was private. |
| OKE | The OKE Basic cluster reached `ACTIVE` on Kubernetes `v1.34.10`. The work request for its single managed `VM.Standard.E4.Flex` worker completed successfully. |
| Hello World API | Local HTTP and Kustomize checks passed. The live smoke run stopped at Kubernetes API discovery before it could create the namespace or reach `/hello` and `/healthz` on OKE. |
| Kubernetes TLS | The kubeconfig's public IP failed identity verification because the presented certificate lacked that IP in its SANs. The check with the OCI-reported VCN hostname and original CA also failed certificate verification. The VCN hostname kubeconfig failed with an untrusted certificate. |
| Apigee and GCP | Verified the five proxy XML files locally, including the route, API key policy order, and configured origin mTLS. Project, billing metadata, and enabled-API reads stopped because Google Cloud authentication was unavailable. This run created zero GCP resources. |

## Corrections verified during the run

1. OCI rejected a public-subnet route table that combined the Internet Gateway
   default route with an all-services Service Gateway route. The lab resources
   from that attempt were removed. The corrected public route table used the
   Internet Gateway and kept the Service Gateway on the private worker route
   table. [OCI routing constraints](https://docs.oracle.com/en-us/iaas/Content/Resources/Assets/whitepapers/learn-routing-in-oci-networking-with-examples.pdf).
2. The Basic cluster reached active, and OCI rejected a node pool name longer
   than 32 characters. The cluster and network were removed. The next
   attempt used `lz-dev-jnb-oke-hello-<suffix>` for the cluster and
   `lz-dev-jnb-np-hello-<suffix>` for the pool, and both creation work requests
   completed successfully.
3. The runner now checks the Kubernetes API with the generated kubeconfig
   before submitting the namespace create request. Use a client with verified
   reachability to the selected Kubernetes endpoint and retain the OCI
   cluster CA. [OCI kubeconfig endpoint options](https://docs.oracle.com/en-us/iaas/tools/oci-cli/latest/oci_cli_docs/cmdref/ce/cluster/create-kubeconfig.html).

## Cleanup

After the workload check stopped, the node pool and Basic cluster were
deleted. Independent OCI API reads confirmed that the cluster, managed
worker instance, and its boot volume were terminal, and that the pool,
ten network resources, and NAT public IP allocation were absent. Inventory
checks returned zero active lab-tagged VCNs, clusters, node pools, and compute
instances in the approved compartment. The earlier attempts also had
verified cleanup.

Raw work request identifiers, resource IDs, and temporary kubeconfigs are
private execution evidence. The results above establish the tested
infrastructure lifecycle. Workload connectivity still requires a successful
Kubernetes API connection and smoke test, and an end-to-end Apigee test
requires separately approved GCP infrastructure.
