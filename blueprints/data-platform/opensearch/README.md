# OpenSearch Search And Vector Platform

Start here for `blueprints/data-platform/opensearch`: what it builds, which inputs deserve a careful look, how to run Terraform or the local Ansible wrappers, and where the detailed architecture notes live.

## At A Glance

| Item | Details |
| --- | --- |
| Folder | `blueprints/data-platform/opensearch` |
| Best fit | Managed OpenSearch cluster for search and vector index workloads. |
| Terraform shape | Optional private VCN/subnet/ingress-empty security list/NSG rules, `oci_opensearch_opensearch_cluster.this`, optional snapshot bucket, optional IAM policy. |
| Inputs to settle first | Private network mode, cluster sizing, security mode, snapshot bucket, and IAM policy statements. |
| Outputs to hand off | `blueprint_name`, `name_prefix`, `resource_ids`, `private_network`, `opensearch_cluster_id`, `opensearch_endpoint`, `opendashboard_endpoint`, `snapshot_bucket_name`, `access_policy_id` |
| Local runner | `terraform plan` for quick iteration; `ansible/plan.yml` and guarded `ansible/apply.yml` for the repo-standard flow. |

## Deployment Purpose

Deploys an OCI Search with OpenSearch foundation for application search,
log-style indexing, semantic search, vector indexes, and RAG workloads. The
blueprint can consume an existing private subnet or create a small private VCN,
subnet, and NSG. Access on TCP/9200 and TCP/5601 requires separate approved client CIDRs; both are denied by default.

## When To Use This Deployment

- Application teams need managed OpenSearch without running search nodes.
- AI teams need a vector/search target for embedding or retrieval workflows.
- Platform teams need sizing, network placement, snapshot, and IAM decisions
  captured before apply.
- Outputs must be handed off to application, platform, or security teams.

## Use Cases

| Use Case | Why This Blueprint Fits |
| --- | --- |
| Application search service | Creates a managed OpenSearch endpoint for product, catalog, document, or operational search. |
| Vector and RAG retrieval target | Provides a search/vector platform for embedding pipelines, semantic search, and retrieval-augmented generation. |
| Log-style indexing | Supports private indexing and dashboard access for teams that need searchable operational or application events. |
| Isolated search sandbox | Can create its own small private VCN/subnet/NSG for demos, tests, and workload validation. |
| Snapshot and export foundation | Optional bucket and IAM policy settings prepare the cluster for snapshot, export, or backup workflows. |

## Deployment Modes

| Mode | Use It When | Main Inputs |
| --- | --- | --- |
| Private cluster with new network | Fastest complete deployment for demos, tests, or isolated app landing zones. | `create_private_network = true`, `vcn_cidr_block`, `subnet_cidr_block` |
| Private cluster with existing network | Production or shared environments already have approved network foundations. | `vcn_id`, `subnet_id`, `nsg_id`, `create_private_network = false` |
| Snapshot-only extension | A cluster exists and you only need an export/backup bucket and IAM policy. | `create_cluster = false`, `create_snapshot_bucket = true` |
| Validation only | You want CI or local validation without creating cost-bearing resources. | `create_cluster = false`, `create_snapshot_bucket = false` |

## Quick Start

For a complete private deployment, start with the example file and fill in the
approved compartment, sizing, and network values:

```bash
cd blueprints/data-platform/opensearch
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform validate
terraform plan
```

For the repo-standard guarded flow:

```bash
cd blueprints/data-platform/opensearch
ansible-playbook -i localhost, -c local ansible/plan.yml
CONFIRM_APPLY=true ansible-playbook -i localhost, -c local ansible/apply.yml
CONFIRM_DESTROY=true ansible-playbook -i localhost, -c local ansible/destroy.yml
```

For a disposable end-to-end lifecycle test that always attempts cleanup after
apply, use the repository script with a local ignored tfvars file:

```bash
OPENSEARCH_LIFECYCLE_CONFIRM=true \
  scripts/test-opensearch-lifecycle.sh \
  --var-file blueprints/data-platform/opensearch/terraform.tfvars \
  --profile YOUR_OCI_PROFILE \
  --region sa-saopaulo-1
```

Add `--keep-resources` when the test should stop after apply and verification
so the cluster can remain available for manual database/index validation.

## What This Deploys

| Resource | Enable Flag |
| --- | --- |
| Optional private VCN/subnet/NSG | `create_private_network` |
| Explicit ingress-empty subnet security list | `create_private_network`; prevents attachment to the VCN default list |
| OpenSearch and Dashboard NSG ingress | `allowed_search_client_cidrs`, `allowed_dashboard_client_cidrs`; empty sets deny ingress |
| OpenSearch cluster | `create_cluster` |
| Snapshot/export bucket | `create_snapshot_bucket` |
| IAM policy shell | `policy_statements` not empty |

## Inputs To Decide

| Input | What To Decide |
| --- | --- |
| `create_private_network`, `vcn_id`, `subnet_id`, `nsg_id` | Private network placement. |
| `allowed_search_client_cidrs`, `allowed_dashboard_client_cidrs` | Independent client ranges for API TCP/9200 and Dashboard TCP/5601. For an existing network, configure and audit its NSG and subnet security lists separately. |
| `master_node_*`, `data_node_*`, `opendashboard_*` | Cluster shape and cost profile. Leader and data nodes should be reviewed against the current OCI minimums. |
| `security_*` | OpenSearch security mode and admin identity. |
| `create_snapshot_bucket`, `snapshot_bucket_name`, `kms_key_id` | Snapshot/export bucket and encryption behavior. |
| `policy_statements` | Admin, writer, and read-only consumer access. |

The `software_version` input can select a current version offered by OCI for
the deployment. Compare OCI's [supported versions](https://docs.oracle.com/en-us/iaas/Content/search-opensearch/Concepts/supportedversions.htm)
before creating a cluster. [OpenSearch 3.9](https://docs.oracle.com/en-us/iaas/releasenotes/search-opensearch/opensearch-v39-support.htm)
adds native neural sparse search and new vector storage and compression
options. The blueprint keeps its 2.11 default for existing configurations. For a
major upgrade, check the [OCI upgrade path](https://docs.oracle.com/en-us/iaas/Content/search-opensearch/Tasks/inlineupgradingacluster.htm),
snapshot and test API, plugin and index compatibility before changing the input.

## Deployment Order

1. Confirm whether this blueprint creates the private network or consumes an
   approved subnet and NSG.
2. Review OpenSearch version, node counts, OCPU, memory, and storage sizing.
3. Decide whether a snapshot/export bucket and IAM policy are part of day one.
4. Populate `terraform.tfvars` with real values from approved sources.
5. Run plan and review endpoints, private IPs, and IAM scope.
6. Apply only after the platform, application, or AI owner approves the output
   shape.

## Outputs

| Output | Meaning |
| --- | --- |
| `private_network` | Optional VCN, subnet, ingress-empty security list, and NSG OCIDs created by this blueprint. |
| `opensearch_cluster_id` | OpenSearch cluster OCID. |
| `opensearch_endpoint` | Search endpoint FQDN. |
| `opendashboard_endpoint` | Dashboard endpoint FQDN. |
| `snapshot_bucket_name` | Snapshot/export bucket name. |
| `access_policy_id` | IAM policy OCID. |

## Architecture

The full detailed Architecture is local to this deployment:

```text
architecture/README.md
```

## Review Before Apply

- Confirm OpenSearch version, node counts, OCPU, memory, and storage values.
- Confirm private subnet, NSG, and optional created network CIDRs.
- Confirm the created subnet uses its dedicated ingress-empty security list. For an existing subnet, inspect every attached security list; the blueprint cannot change those rules.
- OpenSearch API TCP/9200 and Dashboard TCP/5601 are separate allowlists. Supply approved client CIDRs only when traffic is required ([Oracle connectivity guide](https://docs.oracle.com/en-us/iaas/Content/search-opensearch/Tasks/ingestingociopensearchdata.htm)).
- Confirm security mode, master user handling, and any secret hand-off process.
- Confirm snapshot bucket naming, KMS behavior, and retention/export ownership.
- Creating a bucket does not register a snapshot repository, configure exports, or verify recovery.
- Confirm IAM policy statements are scoped to approved admin, writer, and reader groups.
- Confirm no generated Terraform files, state files, plans, or local tfvars are committed.

## Validation

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
ansible-playbook -i localhost, -c local ansible/plan.yml
```

## Samples

Reusable non-secret sample inputs live under `samples/`:

- `samples/private-network-cluster.tfvars.example`
- `samples/existing-network-cluster.tfvars.example`

Test fixtures for validation-only and private-network scenarios live under
`tests/fixtures/opensearch/`.
