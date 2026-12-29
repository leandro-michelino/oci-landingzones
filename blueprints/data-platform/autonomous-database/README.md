# Autonomous Database

Start here for `blueprints/data-platform/autonomous-database`: what it builds, which inputs deserve a careful look, how to run Terraform or the local Ansible wrappers, and where the detailed architecture notes live.

## At A Glance

| Item | Details |
|---|---|
| Folder | `blueprints/data-platform/autonomous-database` |
| Best fit | Private ATP or ADW database for application and data-platform landing zones. |
| Terraform shape | Optional private VCN/subnet/NSG, `oci_database_autonomous_database.this`, optional manual backup |
| Inputs to settle first | Private network mode, workload, admin password, compute/storage sizing, license model, backup policy, and KMS. |
| Outputs to hand off | `blueprint_name`, `name_prefix`, `resource_ids`, `private_network`, `autonomous_database_id`, `autonomous_database_connection_strings`, `manual_backup_id` |
| Local runner | `terraform plan` for quick iteration; `ansible/plan.yml` and guarded `ansible/apply.yml` for the repo-standard flow. |

## Deployment Purpose

Deploys a private Autonomous Database pattern for ATP or ADW with optional
private VCN/subnet/NSG creation, manual backup, KMS, NSG controls, private
endpoint inputs, and explicit license model selection.

## When To Use This Deployment

- Private ATP or ADW database for application and data-platform landing zones.
- You need a reusable, reviewable OCI deployment folder with local Terraform and Ansible runners.
- Outputs from this pattern must be handed off to application, platform, or security teams.

## Use Cases

| Use Case | Why This Blueprint Fits |
|---|---|
| Private application database | Creates an Autonomous Database with optional private network resources and connection profiles for app-team hand-off. |
| Data warehouse landing zone | Supports ADW-style workloads, private endpoint placement, storage sizing, backup retention, and license review in one folder. |
| Rapid proof of value | Can create a compact private VCN/subnet/NSG plus database for isolated demos or short-lived validation. |
| Secure database foundation | Captures KMS, NSG, admin password, and backup decisions before apply. |
| Downstream data-platform dependency | Produces database IDs, connection strings, and optional backup IDs for APEX, analytics, and integration blueprints. |

## Deployment Modes

| Mode | Use It When | Main Inputs |
|---|---|---|
| Private endpoint with new network | Fastest complete deployment for demos, tests, or isolated app landing zones. | `create_private_network = true`, `vcn_cidr_block`, `subnet_cidr_block`, `allowed_client_cidrs` |
| Private endpoint with existing network | Production or shared environments already have approved network foundations. | `subnet_id`, `nsg_ids`, `create_private_network = false` |
| Public or service-default endpoint | A non-private endpoint is explicitly approved for the workload. | Leave `subnet_id` empty and review access controls carefully. |
| Validation only | You want CI or local validation without creating a database. | `enable_autonomous_database = false` |

## Quick Start

For a complete private deployment, start with the example file and fill in
approved compartment, sizing, and credential values:

```bash
cd blueprints/data-platform/autonomous-database
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform validate
terraform plan
```

For a smoke deployment through the local Ansible wrapper, keep the password
outside committed files:

```bash
cd blueprints/data-platform/autonomous-database
export TF_VAR_admin_password='<secure-password-from-your-vault-or-shell>'
ansible-playbook -i localhost, -c local ansible/plan.yml
CONFIRM_APPLY=true ansible-playbook -i localhost, -c local ansible/apply.yml
CONFIRM_DESTROY=true ansible-playbook -i localhost, -c local ansible/destroy.yml
```

## What This Deploys

Everything needed for this deployment starts in this folder: Terraform composes the OCI resource graph, while the local Ansible files provide the same plan/apply/destroy rhythm everywhere in the repo.

| Kind | Name | Source Or Role |
|---|---|---|
| Resource | `oci_core_vcn.adb`, `oci_core_subnet.adb`, `oci_core_security_list.adb`, `oci_core_network_security_group.adb` | Optional private network created when `create_private_network` is enabled. |
| Resource | `oci_core_network_security_group_security_rule.database_ingress` | Optional database ingress from the configured client CIDRs when the private network is created. |
| Resource | `oci_database_autonomous_database.this` | Declared directly in `main.tf` |
| Resource | `oci_database_autonomous_database_backup.manual` | Declared directly in `main.tf` |

Use `variables.tf` as the input contract, then keep real OCIDs, CIDRs, names, and enable flags in an ignored local `terraform.tfvars`.

## Folder Contract

```text
blueprints/data-platform/autonomous-database/
|-- README.md
|-- architecture/README.md
|-- main.tf
|-- variables.tf
|-- outputs.tf
|-- providers.tf
|-- versions.tf
|-- terraform.tfvars.example
`-- ansible/
    |-- plan.yml
    |-- apply.yml
    `-- destroy.yml
```

## Inputs To Decide

Start with `terraform.tfvars.example`, then create a local ignored `terraform.tfvars` with real OCIDs, names, recipients, and enable flags.

### Base Tenancy And Naming

| Input | What To Decide |
|---|---|
| `tenancy_ocid` | Required base value for naming, provider configuration, or compartment targeting. |
| `current_user_ocid` | Required base value for naming, provider configuration, or compartment targeting. |
| `region` | Required base value for naming, provider configuration, or compartment targeting. |
| `org` | Required base value for naming, provider configuration, or compartment targeting. |
| `environment` | Required base value for naming, provider configuration, or compartment targeting. |
| `region_key` | Required base value for naming, provider configuration, or compartment targeting. |
| `compartment_ocid` | Compartment where Autonomous Database and optional network resources are created. |
| `defined_tags` | Defined tags applied to resources. |
| `freeform_tags` | Freeform tags applied to resources. |

### Deployment-Specific Decisions

| Input | What To Decide |
|---|---|
| `enable_autonomous_database` | Keep `false` for validation-only runs; set `true` only for an approved deployment. |
| `create_private_network` | Create a private VCN, subnet, and NSG for a complete deployment. |
| `vcn_cidr_block`, `subnet_cidr_block`, `allowed_client_cidrs` | CIDR model for the optional private network and approved client ranges. |
| `db_name`, `database_display_name`, `db_workload` | Database identity and ATP/ADW workload behavior. |
| `admin_password` | Secure password source for the Autonomous Database admin account. |
| `compute_model`, `compute_count`, `data_storage_size_in_tbs` | Capacity model and baseline sizing. |
| `subnet_id`, `nsg_ids`, `private_endpoint_label` | Private endpoint placement and source controls. |
| `kms_key_id` | Optional customer-managed encryption key. |
| `license_model` | Use `LICENSE_INCLUDED` or `BRING_YOUR_OWN_LICENSE` after DBA and commercial review. |
| `backup_retention_period_in_days`, `create_manual_backup` | Automatic retention and optional first manual backup. |

Manage access policies for DBAs, operators, and application groups in the
landing-zone IAM deployment.

### Enable Flags And Switches

All cost-bearing resources are disabled by default where possible. Turn on only the resources approved for the target environment.

## Outputs And Hand-Off

| Output | Hand-Off Meaning |
|---|---|
| `blueprint_name` | Stable deployment identifier for runbooks and reporting. |
| `name_prefix` | Resolved prefix for downstream naming. |
| `resource_ids` | Consolidated network, database, and backup OCIDs when created. |
| `private_network` | Optional VCN, subnet, and NSG OCIDs created by this blueprint. |
| `autonomous_database_id` | OCID to use when inspecting the deployed database or wiring downstream services. |
| `autonomous_database_connection_strings` | Connection profiles returned by the database. |
| `manual_backup_id` | OCID of the manual backup when requested. |

## Terraform And Ansible Workflow

```bash
cd blueprints/data-platform/autonomous-database
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform validate
terraform plan
```

```bash
cd blueprints/data-platform/autonomous-database
ansible-playbook -i localhost, -c local ansible/plan.yml
CONFIRM_APPLY=true ansible-playbook -i localhost, -c local ansible/apply.yml
CONFIRM_DESTROY=true ansible-playbook -i localhost, -c local ansible/destroy.yml
```

## Deployment Order

1. Confirm whether this blueprint creates the private network or consumes an
   approved subnet and NSGs.
2. Confirm database workload, compute/storage sizing, license model, and KMS.
3. Populate `terraform.tfvars` with real values from approved sources.
4. Run plan and review endpoint placement, credential source, and backup
   retention. Confirm the required IAM permissions with the tenancy owner.
5. Apply only after the platform, DBA, or application owner approves the output
   shape.

## Architecture

The full detailed Architecture is local to this deployment:

```text
architecture/README.md
```

## Review Before Apply

For databases used with Select AI, the service now accepts [Select AI Guardrails](https://docs.oracle.com/en-us/iaas/releasenotes/autonomous-database-serverless/2026-12-selectai-guardrails.htm)
with OCI Generative AI or AWS Bedrock in detect or enforce mode. The database
application owner configures and tests the policies and credentials separately
from this database infrastructure.

- Confirm admin password handling uses a secure variable source.
- Confirm `license_model` matches approved Oracle Database licensing rights.
- Confirm private endpoint subnet, NSGs, KMS key, workload type, and storage sizing.
- Confirm backup retention and auto-scaling expectations before apply.
- Confirm the local `architecture/README.md` still matches `main.tf`, `variables.tf`, and `outputs.tf`.
- Confirm no generated Terraform files, state files, plans, or local tfvars are committed.

## Validation

From the repository root:

```bash
./scripts/validate-changed.sh
```

Use `./scripts/validate-all.sh` before release work or broad shared changes.

## October 2026 Item Review

Disabled/public-mode plans now support absent private endpoint inputs. The optional private network creates a VCN, private subnet, and NSG. allowed_client_cidrs is empty by default; when supplied, only database_port (default mTLS 1522) is permitted. Additional tool/HTTPS flows require explicit NSG configuration. The live test created only this network and one client rule, not a database, backup, application, or connection session. Always Free requires the actual tenancy home region and cannot use private endpoints or manual backups; sizing/feature eligibility still requires a separate check.

The OCI provider ignores only Oracle-managed provenance tags. Validation comments remain in English and separate schema/mocked checks from live provisioning.

The private subnet attaches an explicit ingress/egress-empty security list instead of inheriting the VCN default SSH/ICMP rules. Security lists and NSGs are additive, so the empty list leaves ingress controlled by the explicit NSG rules. Stateful return traffic is allowed by the corresponding NSG session; application-initiated flows require separately configured egress rules.
