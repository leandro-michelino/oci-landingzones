# Apigee X with an OKE Hello World API

Use an existing Google Cloud Apigee X environment to front an HTTP API running
on Oracle Kubernetes Engine. This Terraform root can import and deploy an
Apigee proxy. The [sample API](sample-app/README.md) provides a container
and Kubernetes manifests for a separate OKE deployment.

| Item | Contract |
| --- | --- |
| Client request | `GET https://<edge-host>/oke-api/hello` with an approved Apigee API key in `x-api-key`. |
| Edge | Existing Apigee environment group, hostname, ingress, and certificate. |
| Origin | An approved hostname serving HTTPS with mutual TLS in front of the private OKE Service. |
| Terraform ownership | Apigee proxy import and optional revision deployment. |
| Default | Both operations disabled. |

See [architecture](architecture/README.md) for the request path and the
separate Google Cloud and OCI ownership boundaries.
Use the [OKE lab runbook](../../../docs/multicloud/OKE-HELLO-API-LAB.md) to
prepare a disposable origin and review the
[live OCI validation record](../../../docs/OKE-HELLO-API-VALIDATION-20261229.md).

## Prerequisites

- An existing Apigee X organization, an environment attached to an active
  instance and to the intended environment group, and a working edge hostname
  and certificate. Confirm current [Apigee pricing](https://cloud.google.com/apigee/pricing)
  and account approval before deploying a revision.
- Approved Google Cloud Application Default Credentials with scoped permissions
  to import the proxy and, when enabled, deploy it in the selected environment.
  Consult the [Apigee IAM roles](https://docs.cloud.google.com/apigee/docs/api-platform/system-administration/apigee-roles).
- An existing OKE cluster and a reviewed origin ingress path that routes
  `/hello` to the sample's `hello-api` Service on port 8080. The target hostname
  must resolve and connect from the **Apigee runtime**. Configure the ingress
  to require the authorized Apigee client certificate. Limit ingress
  reachability according to the approved network design.
- An existing Apigee environment keystore reference, a client key alias with
  a certificate containing the `clientAuth` extended key usage, and a
  truststore reference for the origin's server CA. The origin's certificate
  must cover the target hostname. Check that the environment does not
  override strict TLS enforcement to false. See the
  [Apigee target TLS configuration](https://docs.cloud.google.com/apigee/docs/api-platform/reference/api-proxy-configuration-reference#tlsssl_targetendpoint_configuration).
- A dedicated proxy name and unused edge base path. Manage this proxy in one
  Terraform root and import or deploy additional revisions through the same
  workflow.

For an approved public HTTPS ingress, run mTLS and origin access verification
before exposure. For a private target, the network owners must design the
supported path and DNS independently. See the
[Apigee southbound networking guide](https://docs.cloud.google.com/apigee/docs/api-platform/architecture/southbound-networking-patterns-endpoints)
and the repository's
[Interconnect location and activation matrix](../../../docs/multicloud/INTERCONNECT-REGIONS.md).
An OCI IP address or hostname alone establishes no cross-cloud route.

### Evaluation Environment

For a test using synthetic data, Google offers a
[60-day Apigee evaluation organization](https://docs.cloud.google.com/apigee/docs/api-platform/get-started/overview-eval).
The evaluation requires an active Google Cloud billing account. Supporting
infrastructure can incur charges. Verify the trial environment's ingress,
origin routing, and certificate configuration before enabling a proxy
deployment. See the [provisioning prerequisites](https://docs.cloud.google.com/apigee/docs/api-platform/get-started/prerequisites).

For a disposable environment with approved networking costs, use the
[Evaluation edge root](evaluation-edge/) to connect a non-peered Evaluation
instance to a global external HTTPS load balancer through Private Service
Connect. Follow the [Evaluation lab sequence](../../../docs/multicloud/OKE-HELLO-API-LAB.md#run-an-authorized-evaluation-test)
for organization creation, testing, and cleanup. See the
[December 29 Evaluation and OKE validation record](../../../docs/APIGEE-OKE-EVALUATION-VALIDATION-20261229.md)
for the observed results.

## Inputs And Outputs

| Input | Use |
| --- | --- |
| `create_proxy` | Import the XML proxy bundle into the selected organization. |
| `deploy_proxy` | Deploy the managed proxy revision after review. Requires `create_proxy`. |
| `proxy_name`, `base_path` | Dedicated Apigee proxy name and edge route prefix. |
| `apigee` | Existing organization, environment, edge/target hostnames and the references used for origin mTLS. |
| `apigee.target_base_path` | Optional upstream route prefix, such as `/oke-lab` for an OCI API Gateway deployment. |
| `apigee.ingress_verified` | Operator acknowledgment that runtime DNS, routing and origin authentication were reviewed. |

`resource_ids` and `proxy_revision` describe managed Apigee resources.
`hello_url` is the configured endpoint when deployment is enabled. It does
not report runtime health.

## Plan And Deploy

From this blueprint directory:

```bash
terraform init -backend=false
terraform validate
terraform test
```

The local plan tests use mocked providers. For a real plan, configure the
approved state backend and credentials, copy the example into ignored
`terraform.tfvars`, then initialize the intended backend. An approved operator
can enable `create_proxy` for import first. Leave `deploy_proxy = false` until
the OKE app and HTTPS origin have passed the ingress review. Run
`terraform plan -out=tfplan.tfplan` and review the changes before applying that
plan. Apply a separate reviewed plan to enable deployment.

Before allowing clients, create an [Apigee API product](https://docs.cloud.google.com/apigee/docs/api-platform/publish/what-api-product)
for the proxy and environment, authorize only the `GET /hello` operation, and
approve the developer app associated with that product. Store its API key in
the approved secret system. The proxy validates the header before forwarding
and removes it from the request to OKE. Application authorization beyond the
development API key, quotas, payload controls and production logging are
separate operator decisions.

The target URL consists of the HTTPS origin hostname and optional upstream
route prefix. Apigee
[sends the path suffix](https://docs.cloud.google.com/apigee/docs/api-platform/fundamentals/understanding-handling-request-response-data#how-is-request-data-passed-to-the-backend-server),
so a client call to `/oke-api/hello` reaches the origin at `/hello` by default,
or at `/oke-lab/hello` when `apigee.target_base_path = "/oke-lab"`.

Run the [sample API's local checks](sample-app/README.md) before deployment.
After approval and deployment, check that an unauthenticated edge request is
rejected and an approved key returns the sample JSON. Configure
`APIGEE_API_KEY` from the secret system and keep verbose tracing disabled:

```bash
APIGEE_HELLO_URL="$(terraform output -raw hello_url)"
printf 'x-api-key: %s\n' "${APIGEE_API_KEY:?Set the approved Apigee app key}" |
  curl --fail --silent --show-error --header @- "$APIGEE_HELLO_URL"
```

Also verify from an authorized test context that the origin rejects callers
without the approved client certificate and that deployed route behavior and
response contents match the local sample.

## Updates And Cleanup

Review the plan for each revision change, confirm the previously deployed
revision and schedule a rollback window if Terraform plans deployment
replacement. Test the new revision from the edge after rollout. The resources
manage a dedicated proxy, so removal of the Terraform proxy also removes its
API object. For cleanup, remove the deployment first, then retire the proxy,
edge product access and the OKE sample through their respective owners. Shared
Apigee and OKE foundations are outside this root.

See the Terraform provider documentation for
[proxy import](https://registry.terraform.io/providers/hashicorp/google/7.46.2/docs/resources/apigee_api)
and
[proxy deployment](https://registry.terraform.io/providers/hashicorp/google/7.46.2/docs/resources/apigee_api_deployment).
