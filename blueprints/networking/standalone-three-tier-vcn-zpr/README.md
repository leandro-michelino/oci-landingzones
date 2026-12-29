# Standalone Three-Tier VCN With ZPR

Start here for `blueprints/networking/standalone-three-tier-vcn-zpr`: what it builds, which inputs deserve a careful look, how to run Terraform or the local Ansible wrappers, and where the detailed architecture notes live.

## At A Glance

| Item | Details |
| --- | --- |
| Folder | `blueprints/networking/standalone-three-tier-vcn-zpr` |
| Best fit | Creates a standalone three-tier VCN with optional ZPR administration for the workload network. |
| Terraform shape | `workload_vcn`, `zpr` |
| Inputs to settle first | `compartment_ocid`, `vcn_label`, `vcn_dns_label`, `vcn_cidr_block`, `subnets`, `zpr_policies` |
| Outputs to hand off | `blueprint_name`, `name_prefix`, `resource_ids`, `vcn_id`, `subnet_ids`, `zpr_configuration_id`, `zpr_policy_ids` |
| Local runner | `terraform plan` for quick iteration; `ansible/plan.yml` and guarded `ansible/apply.yml` for the repo-standard flow. |

## Deployment Purpose

Creates a standalone three-tier VCN with optional ZPR administration for
the workload network.

## When To Use This Deployment

- A single workload VCN needs ZPR segmentation.
- Security teams want ZPR policy review before apply.
- The topology is smaller than hub-spoke but still needs strong boundaries.

## Practical Use Cases

- **Single VCN with micro-segmentation:** Build a three-tier workload network where ZPR controls are present from day one.
- **Sensitive application baseline:** Use policy-backed segmentation for workloads that need stricter east-west control.
- **ZPR learning path:** Show how network tiers and ZPR attributes work together without the complexity of hub-spoke.
- **Pre-production policy review:** Validate segmentation behavior before promoting the application network pattern.

## What This Deploys

Everything needed for this deployment starts in this folder: Terraform composes the OCI resource
graph, while the local Ansible files provide the same plan/apply/destroy rhythm everywhere
in the repo.

| Kind | Name | Source Or Role |
| --- | --- | --- |
| Module | `workload_vcn` | `modules/networking/spoke-vcn @ v0.2.0` |
| Module | `zpr` | `modules/networking/zpr @ d7938f4baef1aa512fc8dcee99a545ec17e0dab2` |

Use `variables.tf` as the input contract, then keep real OCIDs, CIDRs, names, and enable flags in an ignored local `terraform.tfvars`.

## Folder Contract

```text
blueprints/networking/standalone-three-tier-vcn-zpr/
|-- README.md                  Operator guide for this deployment
|-- architecture/README.md     Detailed Architecture for this deployment
|-- main.tf                    Terraform modules, resources, and data sources
|-- variables.tf               Input contract
|-- outputs.tf                 Deployment hand-off values
|-- providers.tf               OCI provider configuration
|-- versions.tf                Terraform and provider constraints
|-- terraform.tfvars.example   Example input shape
`-- ansible/
    |-- plan.yml               Local init, validate, and plan
    |-- apply.yml              Guarded init, validate, plan, and apply
    `-- destroy.yml            Guarded destroy
```

## Inputs To Decide

Start with `terraform.tfvars.example`, then create a local ignored `terraform.tfvars` with
real OCIDs, CIDRs, names, recipients, and enable flags.

### Base Tenancy And Naming

| Input | What To Decide |
| --- | --- |
| `tenancy_ocid` | OCI tenancy OCID. |
| `current_user_ocid` | OCI user OCID used for local execution or bootstrap. |
| `region` | OCI region name. |
| `home_region` | OCI tenancy home region. |
| `oci_config_profile` | Optional OCI CLI config profile for local execution. |
| `org` | Short organization prefix used in names. |
| `environment` | Deployment environment name. |
| `region_key` | Short OCI region key used in resource names. |
| `defined_tags` | Defined tags applied to resources. |
| `freeform_tags` | Freeform tags applied to resources. |

### Deployment-Specific Decisions

| Input | What To Decide |
| --- | --- |
| `compartment_ocid` | Compartment OCID where the standalone VCN is available. Defaults to tenancy_ocid for simple tests. |
| `vcn_label` | Short label for the workload VCN. |
| `vcn_dns_label` | DNS label for the workload VCN. |
| `vcn_cidr_block` | CIDR block for the workload VCN. |
| `subnets` | Three-tier subnet map. |
| `zpr_policies` | ZPR policies keyed by logical name. |

### Enable Flags And Switches

| Input | What To Decide |
| --- | --- |
| `enable_zpr_configuration` | Enable ZPR configuration. Optional because ZPR is a stronger guardrail and should be an intentional choice. |
| `enable_zpr_policies` | Create ZPR policy statements for this VCN. |

## Outputs And Hand-Off

These outputs are the deployment contract for downstream blueprints, runbooks, customer
notes, or manual hand-off. If an output name changes, update dependent docs and consumers in
the same change.

| Output | Hand-Off Meaning |
| --- | --- |
| `blueprint_name` | Blueprint identifier. |
| `name_prefix` | Standard OCI naming prefix for resources created by this blueprint. |
| `resource_ids` | Map of resource identifiers created by this blueprint. |
| `vcn_id` | Workload VCN OCID. |
| `subnet_ids` | Subnet OCIDs keyed by tier. |
| `zpr_configuration_id` | ZPR configuration OCID. |
| `zpr_policy_ids` | ZPR policy OCIDs keyed by logical name. |

## Terraform And Ansible Workflow

Use direct Terraform when you are iterating locally:

```bash
cd blueprints/networking/standalone-three-tier-vcn-zpr
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform validate
terraform plan
```

Use the local Ansible wrapper when you want the same runner shape used across the repo:

```bash
cd blueprints/networking/standalone-three-tier-vcn-zpr
ansible-playbook -i localhost, ansible/plan.yml
CONFIRM_APPLY=true ansible-playbook -i localhost, ansible/apply.yml
CONFIRM_DESTROY=true ansible-playbook -i localhost, ansible/destroy.yml
```

`apply.yml` and `destroy.yml` are intentionally guarded. Keep that behavior for
customer or shared environments.

## Deployment Order

1. Deploy or identify the target compartment.
2. Review CIDRs, subnets, gateways, route tables, DNS, and inspection choices.
3. Populate `terraform.tfvars` with customer-specific network values.
4. Run plan and review traffic path changes.
5. Apply, then hand VCN, subnet, DRG, DNS, or inspection outputs to workloads and extensions.

## Architecture

The full detailed Architecture is local to this deployment:

```text
architecture/README.md
```

That file documents the ownership boundary, Terraform components, request flow, state and
output contract, operational boundaries, review checklist, and the expected Terraform +
Ansible output at the end of the deployment.

## What Good Looks Like

- ZPR policies map cleanly to web, app, and database tiers.
- Expected flows work and unexpected flows are denied.
- Subnets, routes, and security lists do not contradict the ZPR intent.
- Application and security teams understand how to request policy changes.

## Review Before Apply

- Confirm ZPR policies and enforcement approach.
- Review subnet and application tiers together.
- Keep rollback and policy exceptions documented.
- Confirm the local `architecture/README.md` still matches `main.tf`, `variables.tf`, and `outputs.tf`.
- Confirm no generated Terraform files, state files, plans, or local tfvars are committed.

## Validation

From the repository root:

```bash
./scripts/validate-all.sh
```

The validator checks Terraform formatting, required deployment README files, required
architecture README sections, `terraform init -backend=false`, `terraform validate`, root
Ansible syntax, blueprint-local Ansible syntax, optional scanners when installed, and
cleanup of generated Terraform artifacts.

## October 2026 Review Boundaries

Provider configuration ignores only OCI-managed `Oracle-Tags.CreatedBy` and `Oracle-Tags.CreatedOn`; customer-defined tags remain managed. Live validation covers network provisioning and cleanup, without workload packet-flow tests.

ZPR is disabled by default. The pinned module creates configuration and policies in the tenancy root. Onboarding requires the tenancy home region. Apply approved security attributes to workloads separately to enforce the policies. Public HTTP/HTTPS ingress belongs only to the web subnet; app and database use an ingress-empty baseline.

## Explicit ZPR Deny Statements

OCI ZPR supports explicit `deny` statements as of December 10, 2026. Pass
reviewed statements through `zpr_policies[*].statements` with
`enable_zpr_policies=true`. A matching `deny` takes precedence over `allow`
and is bidirectional by default. Specify `bidirection=false` for a one-way
denial where the policy syntax permits it. Test allowed and denied traffic
between tagged tiers in both directions before production rollout.
[Oracle ZPR policy syntax](https://docs.oracle.com/en-us/iaas/Content/zero-trust-packet-routing/zpr-policy-syntax.htm)

## Networking review — 2026-11-03

See the [networking review and validation matrix](../../../docs/NETWORKING-REVIEW-20261103.md) for the source scope, local checks, corrections and remaining external prerequisites. Historical cloud lifecycle evidence is not extended by this local review.
