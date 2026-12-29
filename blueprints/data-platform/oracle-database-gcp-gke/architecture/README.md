# Oracle Database@Google Cloud and Private GKE Architecture

## Deployment Purpose

Give an application in a private GKE cluster a scoped identity for retrieving
its Oracle database credentials and wallet from Secret Manager. The application
uses the Oracle listener over the existing private network path.

## Architecture At A Glance

| Boundary | Responsibility |
| --- | --- |
| Terraform operator | Owns only selected global secret IAM members. Can look up an existing Autonomous AI Database for deployment evidence. |
| Kubernetes platform | Owns the cluster, namespace, service account, managed CSI add-on, pod configuration, and scheduling. |
| Network owners | Own the VPC, ODB Network and subnets, routes, DNS, firewalls, and database access rules. |
| Database and secret owners | Own the existing Oracle service, database identity, client connect descriptor, and secret contents and rotation. |

## Architecture

![Private GKE workload with Secret Manager CSI access and a separate private TCPS path to Oracle Database@Google Cloud](architecture.png)

[Editable draw.io source](architecture.drawio)

## Resource Detail And Coverage

- [Google Cloud Terraform declarations](gcp-resources.png) and [editable page](gcp-resources.drawio)
- [Existing resources and inputs](existing-resources.png) and [editable page](existing-resources.drawio)
- [Resource inventory](resource-inventory.json)

## Terraform Components

| Declaration | Purpose |
| --- | --- |
| `google_secret_manager_secret_iam_member.workload` | Grants `roles/secretmanager.secretAccessor` on each existing secret, using one exact project-pool workload principal. |
| `data.google_oracle_database_autonomous_database.existing` | Optional read-only lookup of the Autonomous AI Database metadata in the selected project and region. |

## Request And Deployment Flow

1. The cloud and database owners activate the commercial service and establish
   the private database endpoint, network path, and client authorization.
2. The secret owner adds the app's credential and optional wallet versions to
   the existing secrets.
3. The Terraform operator reviews and applies the individual IAM members.
4. The platform owner configures the GKE account and mounts the selected
   versions with the managed Secret Manager add-on.
5. The pod's Oracle client opens a private connection using the Oracle
   database identity and verifies the database TLS identity.

## Traffic And Trust Boundaries

- The control plane uses the operator's Google credentials for Terraform
  reads and IAM updates.
- The workload identity is eligible only for the explicitly granted Secret
  Manager access. GKE cluster peers that share the project identity pool can
  match that same identity if they share the namespace and account name.
- The private database path uses the existing cloud routes and Oracle
  listener. Match the database-provided connect descriptor, endpoint and
  service name to the approved private network and firewall rules.
- Database user privileges and isolation remain within the Oracle service.

## Detailed Architecture Notes

- Use a database account scoped to the application. Keep its credential and
  any wallet in dedicated secrets with an owner and rotation procedure.
- Keep WIF, Secret Manager, and Oracle data paths separate in diagnostics.
  A successful IAM plan says nothing about pod credentials, private name
  resolution, listener access, or a successful SQL session.
- Restrict the mounting and wallet extraction paths to the application pod.
  Keep any extracted files on a private volume and require TLS certificate
  verification.

## Operational Boundaries

- The deployment uses existing GKE, database, networking, and secret
  resources through their current owners.
- The Kubernetes service account and SecretProviderClass are applied as
  reviewed workload manifests.
- Removing the IAM members can immediately affect secret reads and workload
  restarts. Coordinate rollback with the application and database owners.

## Review Checklist

- Confirm the GKE project ID and project number, Kubernetes namespace and
  service account, and target secret project.
- Confirm that each secret serves this application and that the exact
  principal has the expected access.
- Confirm DNS, network routes, listener TLS identity, database login, and
  minimal application queries from the actual pod.
- Confirm the live access and rotation evidence before production hand-off.

See the [integration guide](../README.md) for the deployment sequence.
