# Apigee X and OKE API Architecture

## Deployment Purpose

An API consumer calls a published Apigee endpoint. Apigee authenticates the
client application and forwards authorized requests to a private Kubernetes
Service through an existing mTLS-enabled origin ingress in OCI.

## Architecture At A Glance

| Boundary | Component | Owner |
| --- | --- | --- |
| Consumer | API app and its approved Apigee developer key | API consumer and producer |
| Google Cloud edge | Environment group hostname, certificate and Apigee runtime | Existing Apigee platform |
| Proxy | API bundle and enabled deployment | This Terraform root |
| Cross-cloud path | Approved TCP 443 reachability and DNS | Network teams |
| OCI ingress | TLS server certificate and Apigee client-certificate validation | OCI platform |
| Kubernetes | Private Service `hello-api` and sample pods | Workload team |

## Architecture

![Apigee X validates the client API key and connects over HTTPS with mTLS to an OKE ingress serving the Hello API](architecture.png)

[Editable draw.io source](architecture.drawio)

## Evaluation Edge

The [optional Evaluation edge root](../evaluation-edge/) connects a global
external HTTPS load balancer to an Evaluation runtime through Private Service
Connect. The Apigee-to-OKE path continues to use HTTPS with mTLS.

![Global external HTTPS load balancer connected to the Apigee X Evaluation runtime through a regional PSC endpoint group](evaluation-edge.png)

[Editable Evaluation edge diagram](evaluation-edge.drawio)

## Resource Detail And Coverage

- [Google Cloud Terraform declarations](gcp-resources.png) and [editable page](gcp-resources.drawio)
- [Existing resources and inputs](existing-resources.png) and [editable page](existing-resources.drawio)
- [Resource inventory](resource-inventory.json)

## Terraform Components

- `archive_file.proxy` renders the XML proxy, policies and target configuration
  to a local bundle using the configured path and target TLS references.
- `google_apigee_api.proxy` imports that bundle as a dedicated Apigee proxy.
- `google_apigee_api_deployment.proxy` deploys the resulting revision in the
  existing environment after the operator enables the deployment.
- The [sample application](../sample-app/README.md) is delivered separately as
  a container and Kubernetes manifests maintained by the workload owner.

## Request And Deployment Flow

1. The platform team provides the edge hostname and an existing Apigee runtime.
2. The workload team deploys the sample to an existing cluster. The OCI
   platform team configures the origin hostname and mTLS ingress.
3. The operator imports the proxy, verifies the approved runtime path and
   enables revision deployment. The API owner issues app credentials through
   an Apigee API product for `GET /hello`.
4. A client sends `GET /oke-api/hello` with `x-api-key` to the edge hostname.
   Apigee validates the key against the product, strips the header and sends
   `GET /hello` to the mTLS origin.
5. The ingress authenticates Apigee and routes the request to the ClusterIP
   Service. Kubernetes forwards it to a ready sample pod.

## Traffic And Trust Boundaries

- The client validates the Apigee edge server certificate. API key checking
  provides application-level access at the edge.
- Apigee validates the origin certificate and presents its client
  certificate. The OCI ingress must enforce client authentication for that
  identity and control the enabled application routes.
- The sample Service is cluster-internal. Review ingress-to-pod protection,
  namespace policy and service authorization independently for production.
- The cross-cloud route is an external prerequisite. No private endpoint,
  transitively routed peering, FastConnect, or VPN is created here.

## Detailed Architecture Notes

- Maintain separate edge and target hostnames. Keep the OKE API behind the
  authorized origin so an end user cannot bypass the Apigee API product.
- Rotate Apigee client certificates through its environment keystore
  reference. Preserve the expected key alias on replacement, test origin
  trust and monitor certificate expiry.
- Select an origin that resolves from the Apigee runtime and returns the
  certificate for the configured hostname. Confirm network routing and TLS
  as separate checks.
- Keep readiness probes on `/healthz` inside the Kubernetes deployment. The
  API product exposes only the application path required by the client.

## Operational Boundaries

Separate the Apigee state from existing environment and cluster state. Confirm
readiness and negative authorization tests before sharing the client endpoint.
Observe edge errors, origin mTLS rejections and pod health separately. Roll
back the revision or the workload through its own deployment workflow.

## Review Checklist

- Existing runtime, environment group, hostname and certificate confirmed.
- Proxy name and base path available and scoped to one owning state.
- API product limits the approved app to the intended environment and operation.
- Positive and negative tests for edge key, origin mTLS and OKE readiness recorded.
- Provider charges, rollback and teardown approved by each infrastructure owner.
