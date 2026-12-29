# Azure + OCI Cross-Cloud Disaster Recovery Design Record

This document preserves the original architecture design that was later
available in `blueprints/disaster-recovery/azure-oci-cross-cloud-dr/`.

Use the blueprint folder as the deployment source of truth. Keep this file as
design history and rationale context.

## Deployment Purpose

Deliver a tested cross-cloud DR pattern between Azure and OCI with clear RTO,
RPO, ownership boundaries, and repeatable runbooks for failover and failback.

## Primary Outcomes

- Cross-cloud resilience for business-critical workloads.
- Explicit RTO and RPO target alignment by application tier.
- Automated or operator-assisted failover runbook.
- DNS and ingress switching model with controlled rollback.
- Recovery evidence for audit and governance.

## Architecture At A Glance

| Item | Details |
| --- | --- |
| Primary workload | The deployed blueprint uses OCI as primary. A reverse-direction design requires its own recovery review. |
| Standby workload | Azure Container Apps foundation with application deployment handled by the workload owner. |
| Replication | Database, object, and configuration replication lanes |
| Failover control | Runbook-driven with approvals and health checks |
| Traffic steering | DNS or global traffic manager cutover |
| Recovery model | Failover to standby, then controlled failback |

## Architecture

```text
+--------------------------------------------------------------------------------------------------+
| Azure + OCI Cross-Cloud DR                                                                       |
+--------------------------------------------------------------------------------------------------+
| [Users / Clients]                                                                                |
|      |                                                                                            |
|      v                                                                                            |
| [Global DNS / Traffic Steering] -- points to --> [Primary Cloud App Endpoint]                    |
|      |                                         (Azure or OCI)                                     |
|      |                                                                                            |
|      `-- failover switch --> [Standby Cloud App Endpoint]                                        |
|                                                                                                  |
| [Data Replication Plane]                                                                          |
|   |-- Database replication (engine-specific)                                                      |
|   |-- Object/data sync                                                                            |
|   `-- Config/secrets/policy sync                                                                  |
|                                                                                                  |
| [DR Orchestration]                                                                                |
|   |-- Health checks and readiness gates                                                           |
|   |-- Approval workflow for failover/failback                                                     |
|   `-- Evidence capture (timestamps, RTO/RPO, test logs)                                           |
+--------------------------------------------------------------------------------------------------+
```

## Recovery Design

### Application Tier

- Keep IaC parity between primary and standby environments.
- Maintain version pinning for application artifacts.
- Validate dependency startup order during DR tests.

### Data Tier

- Select engine-specific replication design per workload.
- Define data consistency mode by business criticality.
- Track lag and replication health in both clouds.

### Control Tier

- Treat failover as an explicit change event with approvals.
- Maintain break-glass procedures for manual override.
- Keep runbook evidence for compliance and post-incident review.

## Inputs To Settle Before Build

- Application RTO/RPO targets by tier.
- Primary and standby cloud designation per workload.
- Replication technology for each data store.
- DNS authority and cutover ownership.
- DR test cadence and sign-off stakeholders.
- Failback tolerances and data reconciliation process.

## Output Contract

OCI Terraform outputs for the DR hand-off:

```text
primary_target
standby_target
connectivity_contract
dns_failover_contract
runbook_contract
dr_evidence_bucket_name
dr_alert_topic_id
```

Read `azureStandbyEndpoint`, `containerAppId`, and `managedEnvironmentId`
from the separate Azure Bicep deployment. Record replication channels, health
results, and audit evidence in the workload runbook.

## Rollout Plan

1. Tier classification:
Classify workloads and assign RTO/RPO targets.
2. Standby enablement:
Stand up standby topology and replication channels.
3. Controlled test:
Run a non-production failover and failback rehearsal.
4. Production readiness:
Approve production runbook, monitoring, and evidence workflow.

## Validation Checklist

- Measured RTO and RPO meet agreed objectives.
- Failover and failback runbooks are executable end-to-end.
- Data consistency checks pass after recovery events.
- DNS or traffic steering cutover is deterministic.
- Audit evidence captures approval, timing, and outcome details.

## Production Readiness Criteria

The [deployable foundation](../../blueprints/disaster-recovery/azure-oci-cross-cloud-dr/README.md)
provides the OCI and Azure deployment entry points. Before production use:

- Tiered RTO/RPO policy is approved.
- Replication mechanism and ownership are finalized.
- Runbooks pass at least one full rehearsal.
- Evidence and compliance requirements are documented.
