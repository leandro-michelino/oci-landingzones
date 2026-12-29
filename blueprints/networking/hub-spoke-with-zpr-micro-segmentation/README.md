# Hub-Spoke With ZPR Micro Segmentation

Start here for `blueprints/networking/hub-spoke-with-zpr-micro-segmentation`: what it builds, which inputs deserve a careful look, how to run Terraform or the local Ansible wrappers, and where the detailed architecture notes live.

## At A Glance

| Item | Details |
| --- | --- |
| Folder | `blueprints/networking/hub-spoke-with-zpr-micro-segmentation` |
| Best fit | Adds ZPR configuration and policies to a hub-spoke network so micro-segmentation is part of the topology. |
| Terraform shape | `network`, `zpr` |
| Inputs to settle first | `compartment_ocid`, `zpr_policies` |
| Outputs to hand off | `blueprint_name`, `name_prefix`, `resource_ids`, `hub_vcn_id`, `spoke_vcn_ids`, `zpr_configuration_id`, `zpr_policy_ids` |
| Local runner | `terraform plan` for quick iteration; `ansible/plan.yml` and guarded `ansible/apply.yml` for the repo-standard flow. |

## Deployment Purpose

Adds ZPR configuration and policies to a hub-spoke network so micro-segmentation is part of
the topology.

## When To Use This Deployment

- Zero Trust Packet Routing is a selected control.
- Spokes need identity-aware segmentation.
- Network and IAM teams need shared review of policy boundaries.

## Practical Use Cases

- **Micro-segmented hub-spoke:** Apply ZPR controls to a routed landing zone so network reachability and identity-aware policy move together.
- **Regulated workload zones:** Keep sensitive application tiers isolated even inside the same regional network design.
- **Policy-first onboarding:** Give teams a blueprint where segmentation is part of day one, not a cleanup later.
- **Security validation:** Review ZPR policies alongside subnets, routes, and DRG attachments.

## What This Deploys

ZPR onboarding is tenancy-wide and only supported in the tenancy home region.
ZPR policies must be created at tenancy root, not in the workload compartment.
Keep both ZPR flags disabled for compartment-only network tests. The pinned ZPR
module creates configuration and policies in the tenancy root.

This blueprint does not assign security attributes to VCNs or workload resources.
Creating a policy alone does not protect unlabeled resources. Assign approved
attributes and test permitted and denied flows separately. See
[Oracle ZPR onboarding](https://docs.oracle.com/en-us/iaas/Content/zero-trust-packet-routing/enable-zpr.htm)
and [policy scope](https://docs.oracle.com/en-us/iaas/Content/zero-trust-packet-routing/create-zpr-policy.htm).

OCI ZPR supports explicit `deny` statements as of December 10, 2026. Pass
reviewed statements through `zpr_policies[*].statements` with
`enable_zpr_policies=true`. A matching `deny` takes precedence over `allow`
and is bidirectional by default. Specify `bidirection=false` for a one-way
denial where the policy syntax permits it. Test the intended and reverse
flows for tagged endpoints before production rollout.
[Oracle ZPR policy syntax](https://docs.oracle.com/en-us/iaas/Content/zero-trust-packet-routing/zpr-policy-syntax.htm)

Everything needed for this deployment starts in this folder: Terraform composes the OCI resource
graph, while the local Ansible files provide the same plan/apply/destroy rhythm everywhere
in the repo.

| Kind | Name | Source Or Role |
| --- | --- | --- |
| Module | `network` | `blueprints/networking/hub-spoke-with-drg-and-three-tier-vcns @ d7938f4baef1aa512fc8dcee99a545ec17e0dab2` |
| Module | `zpr` | `modules/networking/zpr @ d7938f4baef1aa512fc8dcee99a545ec17e0dab2` |

Use `variables.tf` as the input contract, then keep real OCIDs, CIDRs, names, and enable flags in an ignored local `terraform.tfvars`.

## Folder Contract

```text
blueprints/networking/hub-spoke-with-zpr-micro-segmentation/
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
| `compartment_ocid` | Compartment OCID where networking resources are available. Defaults to tenancy_ocid for simple tests. |
| `zpr_policies` | ZPR policies keyed by logical name. |

### Enable Flags And Switches

| Input | What To Decide |
| --- | --- |
| `enable_zpr_configuration` | Enable ZPR configuration for this landing zone. Optional and intentionally off by default. |
| `enable_zpr_policies` | Create ZPR policy statements for micro-segmentation. |

## Outputs And Hand-Off

These outputs are the deployment contract for downstream blueprints, runbooks, customer
notes, or manual hand-off. If an output name changes, update dependent docs and consumers in
the same change.

| Output | Hand-Off Meaning |
| --- | --- |
| `blueprint_name` | Blueprint identifier. |
| `name_prefix` | Standard OCI naming prefix for resources created by this blueprint. |
| `resource_ids` | Map of resource identifiers created by this blueprint. |
| `hub_vcn_id` | Hub VCN OCID. |
| `spoke_vcn_ids` | Spoke VCN OCIDs keyed by spoke name. |
| `zpr_configuration_id` | ZPR configuration OCID. |
| `zpr_policy_ids` | ZPR policy OCIDs keyed by logical name. |

## Terraform And Ansible Workflow

Use direct Terraform when you are iterating locally:

```bash
cd blueprints/networking/hub-spoke-with-zpr-micro-segmentation
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform validate
terraform plan
```

Use the local Ansible wrapper when you want the same runner shape used across the repo:

```bash
cd blueprints/networking/hub-spoke-with-zpr-micro-segmentation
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

- ZPR namespace, attributes, and policies are created intentionally.
- Allowed flows match application requirements and denied flows are tested.
- Route reachability does not bypass segmentation expectations.
- Security owners can map policies back to workload tiers.

## Review Before Apply

- Confirm ZPR policy model and subjects.
- Review impact before enforcing policies.
- Keep rollback and exception handling documented.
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

## Networking review — 2026-11-03

See the [networking review and validation matrix](../../../docs/NETWORKING-REVIEW-20261103.md) for the source scope, local checks, corrections and remaining external prerequisites. Historical cloud lifecycle evidence is not extended by this local review.
