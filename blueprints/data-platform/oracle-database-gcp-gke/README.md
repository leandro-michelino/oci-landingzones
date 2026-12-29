# Oracle Database@Google Cloud for GKE Applications

Use this blueprint to connect an application in an existing private Google
Kubernetes Engine (GKE) cluster to an existing Oracle Database@Google Cloud
service over its approved private Oracle Net path. Terraform can look up an
existing Autonomous AI Database and grants the application's Kubernetes service
account access to the existing Secret Manager secrets it needs.

## What This Deploys

| Item | Ownership |
| --- | --- |
| Secret IAM | Opt-in `roles/secretmanager.secretAccessor` membership on each selected global secret for one GKE project-pool principal. |
| Database resource discovery | Optional read-only `google_oracle_database_autonomous_database` lookup by Google Cloud project, region, and resource ID. |
| Kubernetes workload | The platform owner applies the example service account and SecretProviderClass after reviewing their namespace and secret references. |
| GKE, database, network, DNS, and secrets | Existing resources remain under their current owners. The database administrator provides a private connect descriptor and a dedicated database user. |

Google identity controls secret access. Oracle database authorization uses the
separate database user. Terraform handles secret IDs and IAM only. Passwords and
wallet contents are populated and rotated by the secret owner in Secret
Manager, and mounted read-only in the application pod.

## Prerequisites

- Complete Google Cloud Marketplace and OCI onboarding for Oracle
  Database@Google Cloud. Confirm the [supported region and SKU](https://docs.cloud.google.com/oracle/database/docs/regions-and-zones)
  and the approved license and commercial terms with the database owner.
  [Purchase and billing](https://docs.cloud.google.com/oracle/database/docs/purchase-and-billing)
  · [Oracle licensing and pricing](https://www.oracle.com/cloud/google/oracle-database-at-google-cloud/pricing/).
  The non-billable Google Cloud Free Trial account cannot use Marketplace.
  [Google Cloud Free Trial restrictions](https://docs.cloud.google.com/free/docs/free-cloud-features).
- Have the Oracle service attached to the correct ODB Network and subnet and
  verify private routing and DNS resolution from the GKE workload network.
  Use the existing VPC or Shared VPC arrangement approved by the two network
  owners. Confirm the permitted pod source ranges, database listener port,
  return routes, and TLS server identity. [Oracle Database@Google Cloud environment setup](https://docs.cloud.google.com/oracle/database/docs/setup-oracle-database-environment).
- Have Workload Identity Federation for GKE and the managed Secret Manager
  add-on enabled. Standard clusters should schedule the workload on a
  Workload Identity-enabled node pool. Keep Secret Manager API access
  available to that workload through the approved Google APIs path.
  [GKE Workload Identity](https://docs.cloud.google.com/kubernetes-engine/docs/how-to/workload-identity)
  · [GKE Secret Manager add-on](https://docs.cloud.google.com/secret-manager/docs/secret-manager-managed-csi-component).
- Confirm that the application namespace and service account name are unique
  within the trust boundary of the GKE project. Other clusters in the same
  project pool can match the same principal if they use those names. For
  mutually untrusted clusters, place them in separate projects or configure a
  dedicated identity boundary before granting secret access.
  [Identity sameness](https://docs.cloud.google.com/kubernetes-engine/docs/concepts/workload-identity#identity_sameness).
- Use dedicated global Secret Manager secrets and active versions for this
  application. Supply the application database username and password. When
  the chosen service and client use mTLS, obtain the appropriate wallet from
  the database administrator. Choose the TLS or mTLS connect descriptor
  provisioned for that database. Check mount support and size limits for the
  wallet with the secret owner and the chosen driver.
- The Terraform operator needs permissions to read and update IAM on the
  selected secrets. To perform the optional database lookup, enable the
  Oracle Database@Google Cloud API in the database project and authorize the
  operator to read the selected database. Authenticate the Google provider
  with Application Default Credentials.
  [Database lookup permission](https://docs.cloud.google.com/oracle/database/docs/reference/rest/v1/projects.locations.autonomousDatabases/get).
- Coordinate any existing authoritative secret IAM policy with its owner
  before using additive grants in a separate deployment.
  [Provider rules for secret IAM](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/secret_manager_secret_iam).

## Plan The Integration

Copy [terraform.tfvars.example](terraform.tfvars.example) to an ignored local
`terraform.tfvars`. Keep `enable_workload_secret_access` set to `false` for
the first plan. The project, namespace, service account, and secret names are
identifiers. Keep credential values in Secret Manager.

| Input | What To Decide |
| --- | --- |
| `gke_project_id`, `gke_project_number` | ID and numeric project number for the GKE project that hosts the Workload Identity pool. Verify that both identify the same project. |
| `namespace`, `service_account_name` | Dedicated application namespace and Kubernetes service account used by the actual running pod. |
| `secret_project_id`, `secret_ids` | Existing global secrets in a single project. The secret project defaults to `gke_project_id`. |
| `enable_workload_secret_access` | Opt in to additive IAM on only the listed secrets. |
| `autonomous_database` | Optional Google Cloud project, region, and short ID of an existing Autonomous AI Database. Leave unset for a database service managed through another Oracle workflow. |

```bash
cd blueprints/data-platform/oracle-database-gcp-gke
terraform init
terraform validate
terraform plan -out=integration.tfplan
```

For the approved grant, set `enable_workload_secret_access = true`, plan
again, and inspect each principal and secret before applying the reviewed
plan. Store saved plans and deployment files securely. The
[Ansible plan](ansible/plan.yml), [apply](ansible/apply.yml), and
[destroy](ansible/destroy.yml) playbooks use the shared local runner with the
usual `CONFIRM_APPLY=true` and `CONFIRM_DESTROY=true` guards. Use the same
deployment directory and state backend consistently. For a shared backend,
configure and initialize it through the platform's approved Terraform
workflow.

## Deploy The Application

1. Use the `kubernetes_service_account` output to match the namespace and
   account in [oracle-client-secrets.yaml](examples/oracle-client-secrets.yaml).
   Match the SecretProviderClass resource paths to `secret_resource_names`
   and to the approved secret versions. Remove the wallet entry when the
   approved connection uses TLS without a client wallet. This example
   assumes the namespace already exists.
2. Apply the reviewed manifest to the intended cluster. Merge this wiring
   into the application's Deployment pod spec and use the approved application
   image. If using a Standard cluster, follow the linked GKE instructions
   for the metadata-server node selector.

   ```yaml
   serviceAccountName: oracle-client
   containers:
     - name: oracle-app
       image: APPLICATION_IMAGE
       volumeMounts:
         - name: oracle-secrets
           mountPath: /var/run/oracle-secrets
           readOnly: true
   volumes:
     - name: oracle-secrets
       csi:
         driver: secrets-store-gke.csi.k8s.io
         readOnly: true
         volumeAttributes:
           secretProviderClass: oracle-client-secrets
   ```

3. Configure the Oracle client with the database owner's private descriptor,
   service name, and TLS hostname or certificate checks. Read the login from
   the mounted secret files. For wallet-based clients that need an unpacked
   wallet, use an application-specific initialization step to extract it into
   a restricted, pod-local volume and configure `TNS_ADMIN` or the driver's
   wallet directory. Keep secret contents out of environment dumps,
   application logs, images, and ConfigMaps.
4. From the application pod, confirm private DNS, listener reachability, and
   TLS verification. Execute a connection check such as
   `SELECT 1 FROM DUAL` through the application's normal Oracle client.
   Exercise a credential and wallet rotation before promoting the workload.
   Observe the configured version and roll the workload when its client
   requires a reconnect.

Review [architecture and trust boundaries](architecture/README.md) before
changing routes, secret grants, or workload identities.

## Rollback And Validation

Coordinate workload rollback before removing the IAM grants. Use the guard
on the destroy runner or review a plan that removes the selected grants.
The database, ODB Network, cluster, Kubernetes objects and secret versions
remain under their existing owners.

The [mocked plan tests](tests/access.tftest.hcl) cover disabled operation,
the per-secret principal and role, missing grants prerequisites, and the
optional database lookup. These cases are independent of live database
access, DNS, routing, TLS, or application readiness.

On 2026-12-29, Terraform 1.12.0 formatting and initialization passed with
`hashicorp/google` 7.46.2. Ansible Core 2.19.15 syntax checks passed for the
three playbooks, and the Kubernetes example YAML parsed. Provider validation
and mocked plans stopped at the provider's local Unix socket permission
check. No cloud resources were changed.
