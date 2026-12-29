# Healthcare PCI Compliance

Start here for `blueprints/compliance/healthcare-pci`: what it builds, which inputs deserve a careful look, how to run Terraform or the local Ansible wrappers, and where the detailed architecture notes live.

## At A Glance

| Item | Details |
|---|---|
| Folder | `blueprints/compliance/healthcare-pci` |
| Best fit | HIPAA, PCI DSS, or mixed regulated environments that need explicit control evidence. |
| Terraform shape | `oci_identity_policy.guardrails`, `oci_budget_budget.this`, `oci_budget_alert_rule.this`, `oci_data_safe_target_database.this` |
| Inputs to settle first | Base tenancy values plus the deployment-specific enable flags and service IDs in `variables.tf`. |
| Outputs to hand off | `blueprint_name`, `name_prefix`, `resource_ids`, `guardrail_policy_id`, `budget_id`, `budget_alert_rule_id`, `data_safe_target_database_id` |
| Local runner | `terraform plan` for quick iteration; `ansible/plan.yml` and guarded `ansible/apply.yml` for the repo-standard flow. |

## Deployment Purpose

Deploys a regulated landing-zone control pack with IAM guardrail policy, budget alerting, and optional Data Safe target registration.

## When To Use This Deployment

- HIPAA, PCI DSS, or mixed regulated environments that need explicit control evidence.
- You need a reusable, reviewable OCI deployment folder with local Terraform and Ansible runners.
- Outputs from this pattern must be handed off to application, platform, or security teams.

## Practical Use Cases

- **Healthcare control evidence:** Prepare HIPAA-oriented network, logging, and governance evidence for protected workloads.
- **PCI workload landing zone:** Create a clearer path for cardholder-data-adjacent systems with explicit controls.
- **Mixed regulated environment:** Support teams that need both healthcare and payment-control language in one design.
- **Audit conversation starter:** Give compliance teams concrete OCI resources and outputs to review.

## What This Deploys

Everything needed for this deployment starts in this folder: Terraform composes the OCI resource graph, while the local Ansible files provide the same plan/apply/destroy rhythm everywhere in the repo.

| Kind | Name | Source Or Role |
|---|---|---|
| Resource | `oci_identity_policy.guardrails` | Declared directly in `main.tf` |
| Resource | `oci_budget_budget.this` | Declared directly in `main.tf` |
| Resource | `oci_budget_alert_rule.this` | Declared directly in `main.tf` |
| Resource | `oci_data_safe_target_database.this` | Declared directly in `main.tf` |

Use `variables.tf` as the input contract, then keep real OCIDs, CIDRs, names, and enable flags in an ignored local `terraform.tfvars`.

## Folder Contract

```text
blueprints/compliance/healthcare-pci/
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
| `compartment_ocid` | Required base value for naming, provider configuration, or compartment targeting. |
| `defined_tags` | Defined tags applied to resources. |
| `freeform_tags` | Freeform tags applied to resources. |

### Deployment-Specific Decisions

Review every variable after the base section in `variables.tf`, especially enable flags, private endpoint IDs, policy statements, notification recipients, and service-specific sizing values.

### Enable Flags And Switches

All cost-bearing resources are disabled by default where possible. Turn on only the resources approved for the target environment.

## Outputs And Hand-Off

| Output | Hand-Off Meaning |
|---|---|
| `blueprint_name` | Hand-off value for Healthcare PCI Compliance. |
| `name_prefix` | Hand-off value for Healthcare PCI Compliance. |
| `resource_ids` | Hand-off value for Healthcare PCI Compliance. |
| `guardrail_policy_id` | Hand-off value for Healthcare PCI Compliance. |
| `budget_id` | Hand-off value for Healthcare PCI Compliance. |
| `budget_alert_rule_id` | Hand-off value for Healthcare PCI Compliance. |
| `data_safe_target_database_id` | Hand-off value for Healthcare PCI Compliance. |

## Terraform And Ansible Workflow

```bash
cd blueprints/compliance/healthcare-pci
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform validate
terraform plan
```

```bash
cd blueprints/compliance/healthcare-pci
ansible-playbook -i localhost, ansible/plan.yml
CONFIRM_APPLY=true ansible-playbook -i localhost, ansible/apply.yml
CONFIRM_DESTROY=true ansible-playbook -i localhost, ansible/destroy.yml
```

## Deployment Order

1. Deploy core and the required network foundation first.
2. Confirm service-specific quotas, cost, and dependencies.
3. Populate `terraform.tfvars` with real values from approved sources.
4. Run plan and review optional resource enable flags.
5. Apply only after the platform or service owner approves the output shape.
6. If Data Safe registration is enabled, hand off the target OCID to the audit
   owner. Manage [audit collection for target database groups](https://docs.oracle.com/en-us/iaas/releasenotes/data-safe/audit-collection.htm)
   and [attestations for custom reports](https://docs.oracle.com/en-us/iaas/releasenotes/data-safe/attestations.htm)
   in Data Safe after registration when those controls are in scope. This
   Terraform root registers the target and exposes its OCID.

## Architecture

The full detailed Architecture is local to this deployment:

```text
architecture/README.md
```

## What Good Looks Like

- Control evidence maps to the intended HIPAA, PCI, or mixed scope.
- Logging, monitoring, and network boundaries are enabled intentionally.
- Sensitive data paths are private and reviewable.
- Exceptions and compensating controls are documented before production use.

## Review Before Apply

- Confirm HIPAA and PCI scope before enabling policies.
- Confirm budget recipients and finance owner.
- Confirm Data Safe credentials are supplied securely.
- Confirm the local `architecture/README.md` still matches `main.tf`, `variables.tf`, and `outputs.tf`.
- Confirm no generated Terraform files, state files, plans, or local tfvars are committed.

## Validation

From the repository root:

```bash
./scripts/validate-all.sh
```

The validator checks Terraform formatting, required deployment README files, required architecture README sections, `terraform init -backend=false`, `terraform validate`, root Ansible syntax, blueprint-local Ansible syntax, optional scanners when installed, and cleanup of generated Terraform artifacts.

## October 2026 Item Review

IAM policies and Budget resources use the home-region provider. Budget ownership is tenancy root; its targets track the selected workload compartment. Budgets are soft limits, not hard spending caps. Data Safe registration references an existing database and does not create one. These optional objects do not establish HIPAA or PCI DSS compliance or replace a control assessment. All administrative/Data Safe actions were mocked in this review.

The OCI provider ignores only Oracle-managed provenance tags. Validation comments remain in English and separate schema/mocked checks from live provisioning.
