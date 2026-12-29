# Disposable OKE Hello World lab

Use this procedure to prepare an OKE origin for the
[Apigee X and OKE blueprint](../../blueprints/extensions/apigee-oke-api/).
The [architecture overview](../../blueprints/extensions/apigee-oke-api/architecture/README.md)
links the editable draw.io diagram, PNGs, and inventory. The
[Evaluation and private OKE validation](../APIGEE-OKE-EVALUATION-VALIDATION-20261229.md)
records the cross-cloud run. The [earlier validation](../OKE-HELLO-API-VALIDATION-20261229.md)
records the initial OCI infrastructure run.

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

For a private endpoint, start a regional OCI Cloud Shell session and attach
an approved private network. Select the worker subnet or another subnet
whose DNS and ingress rules allow access to the OKE API. Generate a kubeconfig
with `--kube-endpoint VCN_HOSTNAME` and verify `kubectl get --raw=/version`
with the generated CA before starting the smoke test. This requires a
Console session and permission to attach Cloud Shell to that subnet.
[OCI Cloud Shell](https://docs.oracle.com/en-us/iaas/Content/API/Concepts/cloudshellintro.htm)
and [Cloud Shell private networking](https://docs.oracle.com/en-us/iaas/Content/API/Concepts/cloudshellintro_topic-Cloud_Shell_Networking.htm).

A temporary Compute runner with no public IP can also access the API from the
VCN. Use the private endpoint and CA from the OCI kubeconfig and a
short-lived OKE token. Transfer the token through an authorized private
channel. Remove the runner, its boot volume, and any temporary credential
handoff resources during teardown.

## Handle GCP costs and access

For a test with a zero-GCP-cost requirement, validate the Apigee proxy bundle
locally and limit GCP steps to authorized metadata reads. The evaluation
organization has no charge by itself, while supporting Compute Engine and
network resources can incur charges. Budget alerts report usage. [Apigee evaluation prerequisites](https://docs.cloud.google.com/apigee/docs/api-platform/get-started/prerequisites)
and [Google Cloud budget behavior](https://docs.cloud.google.com/billing/docs/how-to/budgets).

Private Service Connect and load balancer resources can incur hourly or
traffic charges. Internal-only peered deployments require a client with VPC
reachability. Confirm any available client and network billing before a
live zero-cost trial; free-tier coverage depends on the billing account's
eligibility and remaining allowance.
[Apigee internal access](https://docs.cloud.google.com/apigee/docs/api-platform/get-started/accessing-internal-proxies),
[VPC pricing](https://cloud.google.com/vpc/network-pricing),
and [Google Cloud Free Tier](https://docs.cloud.google.com/free/docs/free-cloud-features).

A local smoke test starts the actual Hello API over loopback HTTPS, requires a
client certificate, and tests both route responses. It also inspects the
Apigee proxy bundle's authentication policies and origin TLS configuration.
Run it with Python 3 and OpenSSL from the repository root.

```bash
python3 blueprints/extensions/apigee-oke-api/sample-app/test-origin-tls.py
```

This verifies the configured Apigee policy and the sample application's HTTPS
origin locally. A cloud end-to-end test must still send a request through an
authorized Apigee environment to the OKE origin.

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

## Run an authorized Evaluation test

1. Confirm the approved project, active billing, and the Apigee, Compute
   Engine, and Cloud KMS APIs. Verify project-level access for the lab
   identity. Apigee Organization Admin manages the Evaluation and its
   proxies. Compute Load Balancer Admin manages the HTTPS edge. Compute
   Network Admin is needed when the lab creates a disposable VPC and subnet.
   [Apigee permissions](https://docs.cloud.google.com/apigee/docs/api-platform/get-started/permissions)
   and [Compute Engine roles](https://docs.cloud.google.com/compute/docs/access/iam).
2. List the accessible Apigee organizations and verify that the approved
   project does not already host one. Use the
   [Evaluation provisioning API](https://docs.cloud.google.com/apigee/docs/reference/apis/apigee/rest/v1/projects/provisionOrganization)
   with `disableVpcPeering` set to `true`. Record the operation and wait for
   the Evaluation organization and its runtime instance to become active.
   Select runtime and analytics regions from the
   [Apigee locations list](https://docs.cloud.google.com/apigee/docs/locations).
3. Read the active instance's service attachment. Use the
   [Evaluation edge Terraform root](../../blueprints/extensions/apigee-oke-api/evaluation-edge/)
   to create the dedicated VPC, subnet, PSC endpoint group, and global HTTPS
   edge. Match the environment group hostname to the client-facing
   certificate. Test the Apigee route before configuring the OKE origin.
4. Verify the OKE origin is reachable from the Apigee runtime over HTTPS.
   Deploy the Hello proxy and verify the response with an approved
   application key, rejection without the key, and rejection by the origin
   without the Apigee client certificate. Use the distinct edge and origin
   certificate identities throughout.
5. Destroy the edge resources and remove the lab certificate. Remove the
   runtime attachments, instance, and any endpoint attachments owned by the
   run. Delete the Evaluation organization and verify that the organization,
   forwarding rule, IP address, and PSC endpoint group are absent. Have the
   project administrator revoke the temporary roles and delete any service
   account created solely for the test.
   [Apigee deletion procedure](https://docs.cloud.google.com/apigee/docs/api-platform/system-administration/delete-organization).

### Use an OCI API Gateway origin

The gateway can use its OCI-provided public hostname and server certificate.
Attach a dedicated client CA bundle and enable verified client certificates
on the API deployment. Restrict the deployment to the lab client identity
and route only `GET /hello` to the private OKE NodePort. Permit that port
from the dedicated gateway subnet. Match the Apigee target base URL to the
gateway deployment prefix so the `/hello` suffix reaches the correct route.
[OCI API Gateway mTLS](https://docs.oracle.com/en-us/iaas/Content/APIGateway/Tasks/apigatewayaddingmtlssupport.htm),
[default gateway certificates](https://docs.oracle.com/en-us/iaas/Content/APIGateway/Tasks/apigatewaysettingupcustomdomainscerts.htm),
and [private HTTP backends](https://docs.oracle.com/en-us/iaas/Content/APIGateway/Tasks/apigatewayusinghttpbackend.htm).

Delete the gateway deployment, gateway, and lab CA bundle before removing
their subnet. Inventory the dedicated gateway resources separately from the
cluster. Use the assigned hostname and an authorized trust store for TLS
verification from Apigee.

## Verify teardown

Delete the temporary workload and namespace, then the lab's managed pool and
cluster. After the cluster deletion completes, remove its dedicated subnets,
security lists, route tables, gateways, and VCN in dependency order. Verify
each recorded resource is absent or terminal, and check the authorized
compartment for any active resources with the run tag.
[OKE cluster deletion and associated resources](https://docs.oracle.com/en-us/iaas/Content/ContEng/Tasks/contengdeletingcluster.htm).
