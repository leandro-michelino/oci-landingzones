# Redis Cache Landing Zone

Use this blueprint when an application team needs a private Redis-compatible
cache for sessions, API acceleration, queue-adjacent state, or low-latency read
patterns. It provides OCI Cache with Redis cluster wiring, NSG hand-off, alarm
hooks, and IAM policy scaffolding.

## At A Glance

| Item | Details |
| --- | --- |
| Folder | `blueprints/extensions/redis-cache` |
| Best fit | Private cache/session layer for application platforms. |
| Terraform shape | Redis cluster, Monitoring alarms, Vault secret hand-off, IAM policy. |
| Default posture | Cluster creation is disabled until subnet, node sizing, and access model are reviewed. |
| Customer paths | Extension-only with an existing app VCN, or base-plus-extension after Core and Networking. |

## Use Cases

| Use Case | Why This Blueprint Fits |
| --- | --- |
| Session cache | Provides a private Redis-compatible endpoint for web and API session state. |
| API acceleration | Places low-latency cache capacity close to private application subnets. |
| Shared platform cache | Lets multiple app teams consume a governed cache with NSG, alarms, and IAM hand-off. |
| Queue-adjacent transient state | Supports fast ephemeral state beside asynchronous workers or event-driven services. |
| Cache operations baseline | Captures node sizing, cluster mode, alarms, secret references, and endpoint outputs before apply. |

## What This Deploys

| Resource | Enable Flag |
| --- | --- |
| OCI Cache with Redis cluster | `create_cluster` |
| Monitoring alarms | `alarms` map |
| IAM policy shell | `policy_statements` not empty |
| Vault secret reference | `vault_secret_id` |

## Inputs To Decide

| Input | What To Decide |
| --- | --- |
| `subnet_id`, `nsg_ids` | Which private app subnets may reach Redis. |
| `software_version` | OCI Cache engine version. Use the service/API version for the selected engine and region. |
| `node_count`, `node_memory_in_gbs` | Capacity and HA posture. |
| `cluster_mode`, `shard_count` | Standalone cache or sharded cache. |
| `oci_cache_config_set_id` | Whether to apply a customer config set. |
| `alarms` | Memory pressure, evictions, connection saturation, and failover signals. |

OCI Cache added [Valkey 9.2](https://docs.oracle.com/en-us/iaas/releasenotes/oci-cache/dec2026-valkey-9-2-support.htm)
as the Console default for new clusters. When selecting it at creation, supply
the corresponding API version for `software_version`. Upgrade existing Redis
7.0 or Valkey 7.2 clusters through Valkey 8.1 first. OCI offers configurable
database counts on Valkey 9.2 sharded clusters through a matching configuration
set. Verify the client and configuration set before migrating. The Terraform
default remains Redis 7.0.5.

## Deployment Order

1. Confirm whether Redis is session state, transient cache, or shared platform cache.
2. Confirm subnet, NSG, and application caller boundaries.
3. Choose node count, memory, cluster mode, and backup/restore posture.
4. Run `terraform plan` or `ansible-playbook ansible/plan.yml`.
5. Hand endpoint outputs and Vault secret references to the app team.

## Outputs

| Output | Meaning |
| --- | --- |
| `redis_cluster_id` | Redis cluster OCID. |
| `redis_primary_endpoint` | Primary FQDN when Terraform creates the cluster. |
| `redis_discovery_endpoint` | Discovery FQDN when Terraform creates the cluster. |
| `vault_secret_id` | Optional application auth-material hand-off secret. |
| `alarm_ids` | Monitoring alarm OCIDs. |

## Validation

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
ansible-playbook ansible/plan.yml
```

See `architecture/README.md` before customer review.

## Architecture Diagram

![Architecture](architecture/architecture.png)

[Editable draw.io and resource detail pages](architecture/architecture.drawio) · [Architecture notes](architecture/README.md)
