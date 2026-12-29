# OCI HeatWave and GCP MySQL DR

| Item | Details |
| --- | --- |
| Best fit | OCI MySQL primary with optional HeatWave and a private GCP MySQL recovery foundation. |
| OCI root | Explicit compartment, region and DEFAULT profile; independently reviewed plan. |
| GCP root | Separate `gcp/` execution, ADC identity, project, region and deployment state. |
| Safe defaults | All creation, workload and cost approval flags false. |
| Evidence | Local schema/mocked checks only; no live cloud acceptance. |

## Deployment Purpose

OCI MySQL primary with optional HeatWave and a private GCP MySQL recovery foundation.

OCI composes the generic MySQL HeatWave blueprint with optional private network, DB System and optional HeatWave cluster. GCP creates private networking, a dedicated service-peering range/connection, a regional MySQL 8.0 or 8.4 Cloud SQL instance, encrypted-only connections, automated binlogs/backups and an explicitly supplied sensitive admin password.

## Architecture

![OCI and GCP architecture](architecture/architecture.png)

[Editable overview and native resource pages](architecture/architecture.drawio) · [Architecture notes](architecture/README.md)

## Prerequisites

- Explicit approved OCI compartment/region and separately approved Google project/billing.
- OCI profile DEFAULT unless the operator explicitly changes it; Google ADC is independent.
- Required Google Compute and service-specific APIs pre-enabled by the project owner.
- Non-overlapping routed cloud, workload, pod, service, control-plane and service-peering ranges.
- Appropriate regional service quota, supported versions, IAM permissions and approved cost scope.
- Existing circuits/VPN, private DNS, routing and transport where the workload pattern references them.
- Protected secret inputs and separately owned backend/deployment records for each cloud root.

## Configuration

Copy both disabled `terraform.tfvars.example` files into ignored local inputs.
Review the OCI and GCP plans independently. No directory reads the other's outputs automatically.
Exchange only the required non-secret identifiers through approved handoff records.
Never commit tokens, passwords, private keys, pairing keys, PSKs or saved plans.

The examples pair OCI `mysql_version = "8.4.13"` with GCP
`cloud_sql_database_version = "MYSQL_8_4"`. Confirm that both services offer the
target versions in the deployment regions. Cloud SQL's external replication
API and CLI workflow requires the destination to match the source release
series or be at most one series later. Review prerequisites for the exact HeatWave configuration before relying
on cross-cloud replication. Existing inputs still default the GCP instance to
8.0 and allow OCI to select its release. Review upgrades explicitly. Google
lists January 1, 2027 as the start of extended support for Cloud SQL MySQL 8.0.
[OCI patch release](https://docs.oracle.com/en-us/iaas/releasenotes/mysql-database/heatwave-261001-9741-84131.htm)
· [Cloud SQL versions](https://docs.cloud.google.com/sql/docs/mysql/db-versions)
· [External replication prerequisites](https://docs.cloud.google.com/sql/docs/mysql/replication/configure-replication-from-external)

## Deployment Workflow

1. Review ownership, billing, required APIs, versions, quota and address plan.
2. Keep creation disabled and run local validation and mocked tests first.
3. Enable one approved foundation at a time and inspect its saved plan.
4. Configure any conditional service-specific features only after prerequisites are complete.
5. Supply explicit cross-cloud endpoint/identity/route handoffs; no automatic trust is installed.
6. Run positive and negative network, identity and workload acceptance separately.
7. Rehearse data recovery, cutover and rollback before declaring production readiness.
8. Teardown dependency resources first, then foundations; verify both providers' inventories.

## Scope And Limitations

The Cloud SQL instance is independent until an external replication/import workflow is configured. No MySQL replication channel, external source registration, DMS job, replication account, secret exchange, DNS cutover or automatic promotion is created. Verify OCI source binlog/GTID/version compatibility, TLS, routable source/target addresses and the external-source workflow before calling it DR. HeatWave analytics capacity is not replicated to Cloud SQL. Private Service Access return advertisements and export-custom-routes need separate review. Passwords are sensitive inputs, still requiring protected deployment records.

Paid creation is disabled by default. Local schema validation and mocked plans are not
proof of cloud availability, live permissions, connectivity, HA, RPO/RTO or runtime safety.
No environment was deployed or exercised during this implementation.

## Local Checks

```bash
terraform init -backend=false
terraform validate
terraform test
terraform -chdir=gcp init -backend=false
terraform -chdir=gcp validate
terraform -chdir=gcp test
```

Use the shared `terraform_runner` through `ansible/plan.yml`, `apply.yml`, `destroy.yml`
and the corresponding `gcp-*.yml` runners. Apply/destroy confirmations remain enforced.
The GCP source entry is `gcp/infrastructure.tf`; Terraform loads all `.tf` files there.

## Cleanup And Ownership

Use dedicated deployment backends and protected local inputs for each cloud.
Deletion-protected resources need an explicit reviewed protection change before teardown.
Versioned backup buckets retain data and use force_destroy=false; archive or remove data explicitly.
Do not delete existing OCI networks, project APIs, shared identities or operator-managed circuits.
No cloud deployment occurred here, so no live cleanup or API inventory was claimed.

## References

[Provider/service design reference](https://docs.cloud.google.com/sql/docs/mysql/replication/external-server).
[Validation and handoff record](../../../docs/multicloud/GCP-COUNTERPARTS-20261028.md).

## Repository-wide transport review — 2026-11-04

Prefer a supported native Interconnect or reviewed private partner circuit for private cross-cloud workload traffic. VPN is a separately configured backup or alternative when dedicated connectivity cannot be used. FastConnect/Interconnect and VPN must use separate connectors and transport segments; application replication/API arrows describe a different relationship. This design preference does not create missing gateways, circuits, VPN peers, route policy or automatic failover; prerequisites shown as external remain operator-owned.

See the [repository review](../../../docs/REPOSITORY-REVIEW-20261104.md) and [dated commercial region matrix](../../../docs/multicloud/INTERCONNECT-REGIONS.md). Availability, activation, permissions and traffic need separate acceptance.
