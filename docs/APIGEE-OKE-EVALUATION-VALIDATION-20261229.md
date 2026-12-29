# Apigee X Evaluation and OKE lab validation

## Scope

Validation date was December 29, 2026.

The disposable lab used OCI `af-johannesburg-1` with OKE Basic and one
managed Kubernetes 1.34.10 worker. The Google Cloud request used the
Evaluation provisioning API with VPC peering disabled and the runtime and
analytics in `africa-south1`. Only synthetic Hello World data was in scope.

## Verified OKE workload

| Check | Result |
| --- | --- |
| Private Kubernetes API | An OCI Compute runner in the VCN reached the private endpoint with the CA from the OCI kubeconfig. |
| Workload | The repository's Python Hello API reached one ready replica. |
| `GET /healthz` | HTTP 200 with `{"status":"ok"}` through the Kubernetes Service. |
| `GET /hello` | HTTP 200 with `{"message":"Hello, world!","platform":"OKE"}` through the Kubernetes Service. |

The Resource Manager private endpoint was tried first. The job obtained a
kubeconfig, then timed out connecting to the Kubernetes API. The job's
stack, endpoint, and scoped ingress rule were verified removed. The Compute
runner reached the same cluster and let the test continue.

OCI infrastructure was operated through OCI SDK 2.195.1 and OCI CLI 3.99.1.
The OCI API Gateway used the default public server certificate, a dedicated
temporary client CA bundle, and an mTLS policy on the Hello API deployment.
Its only route used the OKE worker's private NodePort.

## Verified Google Cloud infrastructure

The provisioning operation completed. The organization reported
`billingType=EVALUATION` and `disableVpcPeering=true`, and the runtime
reported `ACTIVE` in `africa-south1`. The regional Private Service Connect
endpoint group reported `ACCEPTED`. No Google Cloud VM or managed instance
group was used.

Google Cloud CLI 596.0.2 operated the lab networking. The reusable root
uses Google Terraform provider 7.46.2. Terraform formatting, provider
initialization, and local template checks completed. This executor blocked
the Unix socket required for provider validation, so the live network
operations used the Google Cloud CLI.

## End-to-end results

The Apigee proxy's first revision reached the `READY` deployment state in
the Evaluation environment. The application product authorized only
`GET /hello`. The service used HTTPS with mTLS from Apigee to the OCI API
Gateway. The gateway forwarded the request to the private OKE NodePort.

| Request from the OCI test runner | Result |
| --- | --- |
| Apigee sample endpoint `GET /hello-world` | HTTP 200 over the verified lab HTTPS ingress. |
| Apigee `GET /oke-lab/hello` without an API key | HTTP 401. |
| Apigee `GET /oke-lab/hello` with the approved key | HTTP 200 with the exact OKE Hello JSON. |
| Direct OCI origin `GET /oke-lab/hello` without a client certificate | HTTP 401. |

The successful client verified the HTTPS ingress using the temporary edge
CA. Apigee used its public trust roots and enforced hostname and chain
validation for the OCI-provided server certificate. Detailed checks and
provider records are retained in the private lab evidence. Git excludes
request credentials, private keys, and provider resource identifiers.

## Teardown verification

- OCI confirmed removal of the API deployment, API Gateway, client CA
  bundle, temporary Compute runner, its boot volume, Resource Manager
  resources, and private object handoffs. Independent reads confirmed the
  remaining recorded lab infrastructure was absent or terminal. The tag
  search returned zero active lab VCNs, clusters, pools, and instances.
- Google Cloud confirmed absence of the forwarding rule, target HTTPS
  proxy, SSL certificate, URL map, backend service, regional PSC endpoint
  group, global IPv4 address, subnet, and VPC. The Evaluation instance and
  organization were deleted. The organization was absent in both a direct
  API read and the organization inventory.
- The project administrator's Google Cloud CLI output confirmed removal
  of the three temporary project IAM bindings and deletion of the lab
  service account.

See the [lab runbook](multicloud/OKE-HELLO-API-LAB.md) and the
[Evaluation edge Terraform root](../blueprints/extensions/apigee-oke-api/evaluation-edge/).
