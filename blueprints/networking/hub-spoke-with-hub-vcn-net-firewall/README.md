# Hub-Spoke With Network Firewall

Start here for `blueprints/networking/hub-spoke-with-hub-vcn-net-firewall`: what it builds, which inputs deserve a careful look, how to run Terraform or the local Ansible wrappers, and where the detailed architecture notes live.

## At A Glance

| Item | Details |
| --- | --- |
| Folder | `blueprints/networking/hub-spoke-with-hub-vcn-net-firewall` |
| Best fit | Creates a hub-spoke foundation and an optional OCI Network Firewall; inspection routes and policy rules require separate configuration. |
| Terraform shape | `network`, `network_firewall` |
| Inputs to settle first | `compartment_ocid`, `firewall_label`, `firewall_subnet_key`, `network_firewall_policy_id` |
| Outputs to hand off | `blueprint_name`, `name_prefix`, `resource_ids`, `hub_vcn_id`, `drg_id`, `hub_subnet_ids`, `network_firewall_id`, plus 1 more |
| Local runner | `terraform plan` for quick iteration; `ansible/plan.yml` and guarded `ansible/apply.yml` for the repo-standard flow. |

## Deployment Purpose

Creates a hub-spoke foundation and an optional OCI Network Firewall; inspection routes and policy rules require separate configuration.

## When To Use This Deployment

- Central traffic inspection uses OCI Network Firewall.
- Hub routes and firewall subnet placement need review.
- Security teams need firewall IDs and private IP hand-off.

## Practical Use Cases

This blueprint is the OCI-native firewall option for a hub/spoke landing zone.
It is a clean fit when you want managed inspection in the hub without operating
third-party firewall instances, patch cycles, or HA node mechanics yourself.

Examples:

- **Managed inspection hub:** put OCI Network Firewall in the hub VCN and route
  spoke ingress or egress through the firewall subnet for centralized policy.
- **Cloud-native security baseline:** use an OCI-managed firewall policy for
  teams that want network inspection but do not need a FortiGate, Palo Alto, or
  other appliance operating model.
- **Simpler operations:** avoid firewall VM sizing, image upgrades, bootstrap
  scripts, and floating-IP failover while still giving security teams a
  firewall endpoint and private IP to hand off.
- **Regulated workload landing zone:** prove that application subnets can be
  isolated behind a managed inspection point before workloads are admitted.
- **Fast smoke-to-production path:** run topology-only tests with
  `enable_network_firewall=false`, then switch to `true` for a full paid
  firewall deployment once policy, route tables, and cost are approved.

## What This Deploys

Everything needed for this deployment starts in this folder: Terraform composes the OCI resource
graph, while the local Ansible files provide the same plan/apply/destroy rhythm everywhere
in the repo.

| Kind | Name | Source Or Role |
| --- | --- | --- |
| Module | `network` | `blueprints/networking/hub-spoke-with-drg-and-three-tier-vcns @ d7938f4baef1aa512fc8dcee99a545ec17e0dab2` |
| Module | `network_firewall` | `modules/networking/net-firewall @ 2369fef3285b79670b842a5072a6bebf38c4796d` |

Use `variables.tf` as the input contract, then keep real OCIDs, CIDRs, names, and enable flags in an ignored local `terraform.tfvars`.

## Folder Contract

```text
blueprints/networking/hub-spoke-with-hub-vcn-net-firewall/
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
| `firewall_label` | Short semantic label for OCI Network Firewall. |
| `firewall_subnet_key` | Hub subnet key where OCI Network Firewall should be placed. |
| `network_firewall_policy_id` | Optional existing OCI Network Firewall policy OCID. |

### Enable Flags And Switches

| Input | What To Decide |
| --- | --- |
| `enable_network_firewall` | Create OCI Network Firewall resources. Keep false for cheap topology-only smoke tests. |

### Advanced URL Filtering

OCI introduced URL filtering profiles on December 22, 2026, initially in
Toronto, Chicago, and Frankfurt. To use one here, create the profile in an
externally managed policy, attach it to a security rule in that policy, and
provide its **policy OCID** as `network_firewall_policy_id`. Verify regional
availability before deploying. Configure logging separately. For HTTPS path
matching, configure decryption in the external policy. Without decryption,
OCI uses the TLS SNI hostname on a best-effort basis.
[Oracle release note](https://docs.oracle.com/en-us/iaas/releasenotes/network-firewall/advanced-url-filtering.htm) ·
[Oracle URL filtering configuration](https://docs.oracle.com/en-us/iaas/Content/network-firewall/creating-lists.htm)

## Outputs And Hand-Off

These outputs are the deployment contract for downstream blueprints, runbooks, customer
notes, or manual hand-off. If an output name changes, update dependent docs and consumers in
the same change.

| Output | Hand-Off Meaning |
| --- | --- |
| `blueprint_name` | Blueprint identifier. |
| `name_prefix` | Standard OCI naming prefix for resources created by this blueprint. |
| `resource_ids` | Map of primary resource identifiers created by this blueprint. |
| `hub_vcn_id` | Hub VCN OCID. |
| `drg_id` | DRG OCID. |
| `hub_subnet_ids` | Hub subnet OCIDs keyed by role. |
| `network_firewall_id` | OCI Network Firewall OCID. |
| `network_firewall_private_ip` | OCI Network Firewall private IPv4 address. |

## Terraform And Ansible Workflow

Use direct Terraform when you are iterating locally:

```bash
cd blueprints/networking/hub-spoke-with-hub-vcn-net-firewall
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform validate
terraform plan
```

Use the local Ansible wrapper when you want the same runner shape used across the repo:

```bash
cd blueprints/networking/hub-spoke-with-hub-vcn-net-firewall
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

- Firewall policy exists and is attached to the firewall.
- Routes point inspected traffic at the firewall endpoint.
- Allowed and denied flows are tested with representative workloads.
- The operations team knows how to update policy without breaking routing.

## Review Before Apply

- Confirm firewall policy readiness.
- Review routing before applying production traffic.
- Check service limits, cost, and subnet sizing.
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

## Implementation boundary

The source creates the firewall/policy resources when enabled, but does not create inspection steering routes, policy security rules or workload probes. A provisioned firewall is not evidence that transit is inspected.
