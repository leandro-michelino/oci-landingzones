# Disposable OKE Hello World lab

Use this procedure to prepare an OKE origin for the
[Apigee X and OKE blueprint](../../blueprints/extensions/apigee-oke-api/).
The [architecture overview](../../blueprints/extensions/apigee-oke-api/architecture/README.md)
links the editable draw.io diagram, PNGs, and inventory. The
[December 29 validation record](../OKE-HELLO-API-VALIDATION-20261229.md)
describes the checks completed against a temporary OCI cluster.

## Approve the execution scope

- Select the OCI profile, region, and an approved compartment. Confirm
  permissions to create and delete an isolated network, OKE cluster, pool, and
  instances. Give the lab an ownership tag and record its resource identifiers
  separately from shared infrastructure.
- Choose an OCI region and supported Kubernetes version. Query the current OKE
  cluster and node pool options, and match the worker shape and managed image
  to the selected version and availability domain. Review compute, volume,
  public IP, and traffic charges for the proposed resources. [OCI pricing](https://www.oracle.com/cloud/price-list/).
- Choose how the operator will reach the Kubernetes API. Use an authorized VCN
  path for a private endpoint. For a temporary public endpoint, scope port
  6443 to approved operator egress addresses. Verify the certificate with the CA
  supplied in the OCI-generated kubeconfig.

## Create the OCI lab

1. Create the VCN, API endpoint subnet, and private worker subnet. Keep the
   route to the Internet Gateway in the public API subnet's route table. Use
   the regional service gateway and NAT gateway for the private workers'
   required service and image-pull routes. [OKE network configuration](https://docs.oracle.com/en-us/iaas/Content/ContEng/Concepts/contengnetworkconfig.htm).
2. Use OCI Basic, Flannel, and one managed worker for this smoke-test shape.
   Choose distinct, non-overlapping VCN, pod, and service CIDRs.
   Wait for the cluster and node pool work requests and their resources to
   become active. Keep the OKE-assigned worker names. Use short names that
   conform to the [provider naming rules](../NAMING-CONVENTIONS.md), such as
   `lz-dev-jnb-oke-hello-a1b2c3` and `lz-dev-jnb-np-hello-a1b2c3`.
3. Record the IDs of the cluster, node pool, worker instance, associated boot
   volume, and the network resources. If a gateway allocates a public IP, record
   that resource ID for cleanup verification.

The [OKE extension](../../blueprints/extensions/oke/) accepts VCN and subnet
IDs from the network owner. Its Terraform and local Ansible workflows cover
the cluster and node pool. Use the sample application for the Kubernetes step.

## Smoke-test the workload

Run the [sample API procedure](../../blueprints/extensions/apigee-oke-api/sample-app/README.md)
with the approved OCI profile, region, and cluster ID. Set `OKE_KUBE_ENDPOINT`
to the authoritatively reachable OCI endpoint type.

The runner obtains an OCI-generated kubeconfig and verifies the API server at
`/version` before creating a lab namespace. If TLS verification fails, resolve
the endpoint identity and network path before retrying. From the temporary
namespace, the runner checks `GET /healthz` and `GET /hello` through the
`hello-api` ClusterIP Service. It checks the temporary namespace is absent
after deletion.

## Handle GCP costs and access

For a test with a zero-GCP-cost requirement, validate the Apigee proxy bundle
locally and limit GCP steps to authorized metadata reads. The evaluation
organization has no charge by itself, while supporting Compute Engine and
network resources can incur charges. Budget alerts report usage. [Apigee evaluation prerequisites](https://docs.cloud.google.com/apigee/docs/api-platform/get-started/prerequisites)
and [Google Cloud budget behavior](https://docs.cloud.google.com/billing/docs/how-to/budgets).

For an access-only check, ask the project administrator for a short-lived,
federated identity restricted to the approved project, with
`resourcemanager.projects.get` and `serviceusage.services.list`.
These permissions cover project and project billing metadata and the list of
enabled APIs. Use the organization's approved credential flow.
[Workload identity federation](https://docs.cloud.google.com/iam/docs/workload-identities),
[project billing lookup](https://docs.cloud.google.com/billing/docs/reference/rest/v1/projects/getBillingInfo),
and [Service Usage roles](https://docs.cloud.google.com/iam/docs/roles-permissions/serviceusage).

An authorized full Apigee test also needs an environment and an HTTPS origin
that accepts Apigee's client certificate, plus an API product and test app.
Its deployment and pricing scope is specified separately in the
[Apigee blueprint guide](../../blueprints/extensions/apigee-oke-api/README.md).

## Verify teardown

Delete the temporary workload and namespace, then the lab's managed pool and
cluster. After the cluster deletion completes, remove its dedicated subnets,
security lists, route tables, gateways, and VCN in dependency order. Verify
each recorded resource is absent or terminal, and check the authorized
compartment for any active resources with the run tag.
[OKE cluster deletion and associated resources](https://docs.oracle.com/en-us/iaas/Content/ContEng/Tasks/contengdeletingcluster.htm).
