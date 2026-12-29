# Terraform Module Catalog

These modules are called by deployment roots. For an existing deployment,
read the inputs and outputs at the Git ref in its `module` block. The links
below describe this checkout.

All 25 modules require Terraform 1.12.0 or later. OCI modules declare
`oracle/oci >= 6.0.0` as their dependency floor. The Google Cloud network
module pins [`hashicorp/google` to 7.46.2](networking/gcp-private-network/versions.tf).
The calling root selects the provider and credentials, and its provider
constraints and dependency lock file determine the installed version.

## Governance

| Module | Terraform manages | Interface |
| --- | --- | --- |
| [Budgets](governance/budgets/README.md) | Tenancy-owned budgets, spending targets, and alert rules. | [Inputs](governance/budgets/variables.tf) / [Outputs](governance/budgets/outputs.tf) |
| [Events](governance/events/) | Notifications topics, subscriptions, and Event rules. | [Inputs](governance/events/variables.tf) / [Outputs](governance/events/outputs.tf) |
| [Logging](governance/logging/) | Log groups, service logs, saved searches, and optional tenancy audit retention. | [Inputs](governance/logging/variables.tf) / [Outputs](governance/logging/outputs.tf) |
| [Tagging](governance/tagging/) | Tag namespaces, tag definitions, and compartment tag defaults. | [Inputs](governance/tagging/variables.tf) / [Outputs](governance/tagging/outputs.tf) |

## Identity And Access

| Module | Terraform manages | Interface |
| --- | --- | --- |
| [Compartments](iam/compartments/) | An optional root compartment and a map of child compartments. | [Inputs](iam/compartments/variables.tf) / [Outputs](iam/compartments/outputs.tf) |
| [Dynamic groups](iam/dynamic-groups/) | Dynamic groups with caller-supplied matching rules. | [Inputs](iam/dynamic-groups/variables.tf) / [Outputs](iam/dynamic-groups/outputs.tf) |
| [Groups](iam/groups/) | OCI IAM groups. | [Inputs](iam/groups/variables.tf) / [Outputs](iam/groups/outputs.tf) |
| [Policies](iam/policies/) | IAM policies with caller-supplied statements. | [Inputs](iam/policies/variables.tf) / [Outputs](iam/policies/outputs.tf) |

## Networking

| Module | Terraform manages | Interface |
| --- | --- | --- |
| [Private DNS](networking/dns/README.md) | Private views and zones, selected VCN resolver settings, and optional endpoints. | [Inputs](networking/dns/variables.tf) / [Outputs](networking/dns/outputs.tf) |
| [DRG](networking/drg/) | A DRG and VCN attachments. | [Inputs](networking/drg/variables.tf) / [Outputs](networking/drg/outputs.tf) |
| [FastConnect](networking/fastconnect/) | An optional virtual circuit with caller-supplied provider and cross-connect details. | [Inputs](networking/fastconnect/variables.tf) / [Outputs](networking/fastconnect/outputs.tf) |
| [Google Cloud private network](networking/gcp-private-network/README.md) | A private VPC, subnet, Cloud Router, and optional NAT and scoped ingress. | [Inputs](networking/gcp-private-network/variables.tf) / [Outputs](networking/gcp-private-network/outputs.tf) |
| [Hub VCN](networking/hub-vcn/) | A hub VCN with optional gateways, security lists, route tables, and subnets. | [Inputs](networking/hub-vcn/variables.tf) / [Outputs](networking/hub-vcn/outputs.tf) |
| [IPSec VPN](networking/ipsec-vpn/) | Optional CPE and IPSec connection for the supplied DRG. | [Inputs](networking/ipsec-vpn/variables.tf) / [Outputs](networking/ipsec-vpn/outputs.tf) |
| [Network appliance](networking/net-appliance/) | Optional Compute appliances and reserved route-target IPs. | [Inputs](networking/net-appliance/variables.tf) / [Outputs](networking/net-appliance/outputs.tf) |
| [Network Firewall](networking/net-firewall/) | An optional firewall attached to a supplied policy or a policy created by the module. | [Inputs](networking/net-firewall/variables.tf) / [Outputs](networking/net-firewall/outputs.tf) |
| [Spoke VCN](networking/spoke-vcn/) | A spoke VCN with optional gateways, security lists, route tables, and subnets. | [Inputs](networking/spoke-vcn/variables.tf) / [Outputs](networking/spoke-vcn/outputs.tf) |
| [Zero Trust Packet Routing](networking/zpr/) | Optional tenancy-level ZPR configuration and policies. | [Inputs](networking/zpr/variables.tf) / [Outputs](networking/zpr/outputs.tf) |

## Operations And Security

| Module | Terraform manages | Interface |
| --- | --- | --- |
| [Monitoring](operations/monitoring/) | Alarms, Notifications topics, and topic subscriptions. | [Inputs](operations/monitoring/variables.tf) / [Outputs](operations/monitoring/outputs.tf) |
| [OS Management Hub](operations/os-management/) | Managed instance groups and scheduled jobs. | [Inputs](operations/os-management/variables.tf) / [Outputs](operations/os-management/outputs.tf) |
| [Bastion](security/bastion/) | An optional bastion in the supplied subnet. | [Inputs](security/bastion/variables.tf) / [Outputs](security/bastion/outputs.tf) |
| [Cloud Guard](security/cloud-guard/) | Optional tenancy configuration and Cloud Guard targets. | [Inputs](security/cloud-guard/variables.tf) / [Outputs](security/cloud-guard/outputs.tf) |
| [Security Zones](security/security-zones/) | Security Zones with caller-supplied or looked-up recipe IDs. | [Inputs](security/security-zones/variables.tf) / [Outputs](security/security-zones/outputs.tf) |
| [Vault](security/vault/) | Vaults and KMS keys, including keys in an existing vault. | [Inputs](security/vault/variables.tf) / [Outputs](security/vault/outputs.tf) |
| [Vulnerability Scanning](security/vss/) | Host and container scan recipes and targets. | [Inputs](security/vss/variables.tf) / [Outputs](security/vss/outputs.tf) |

## Validation

Run `terraform init -backend=false` and `terraform validate` from a module's
directory for local configuration validation. Review the declarations and
provider version selected by the calling deployment before planning changes.
See the [December 29 repository review](../docs/REPOSITORY-REVIEW-20261229.md)
for the module initialization results and boundaries of that validation.
