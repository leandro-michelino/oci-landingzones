# OCI + AWS Managed Interconnect

## Preferred primary path and available regions

Use native Interconnect as the primary path for sustained production traffic in supported locations; retain VPN as an optional, independently engineered alternative or backup. See the [current region matrix and cutover procedure](../../../docs/multicloud/INTERCONNECT-REGIONS.md), reviewed 2026-11-03. Availability, redundancy and activation differ by provider. No on-premises transit through the native cloud-to-cloud service is assumed.


| Item | Details |
| --- | --- |
| Best fit | Dedicated private OCI/AWS workload networking with both cloud foundations declared and explicit partner activation. |
| Default behavior | Cloud creation disabled. Only a local Terraform validation contract is planned. |
| Cloud ownership | One explicit OCI compartment and a separately authenticated AWS account/project. |
| Evidence | Local schema validation and mocked plans only; see [validation record](../../../docs/multicloud/INTERCONNECT-COVERAGE.md). |
| Diagram | [Architecture and resource coverage](architecture/README.md). |

## Deployment Purpose

OCI + AWS Managed Interconnect provides a private-network deployment pattern. It does not
deploy applications, databases or a working cross-cloud connection by default.
All cloud resources are declared directly in this folder; the guarded Ansible
runners use this same Terraform root and the shared apply/destroy confirmations.

## Prerequisites

- A current supported interconnect region pair, offering access and quota, confirmed with both providers. Region names in examples do not establish eligibility.
- Explicit OCI tenancy/compartment, profile `DEFAULT` unless intentionally changed, and sufficient scoped network permissions. No tenancy policy is created.
- Existing remote account/project with billing and credentials configured through the provider's normal credential chain. No credentials are embedded.
- Valid IPv4 prefixes with non-overlapping cloud address spaces, approved application ports and owners for routes, DNS, security and operations.
- Approval of all billed dependencies before foundation creation (`costs_approved=true`). Circuit creation also requires `region_pair_verified=true` and a verified provider service.

## Configuration

Copy `terraform.tfvars.example` to ignored `terraform.tfvars` and replace every
placeholder. Keep `enable_foundation`, `enable_interconnect` and cost approval
false for documentation/default checks. An empty application-port set permits
no application ingress. Routes alone do not authorize traffic.

- `enable_foundation`: both cloud private network foundations; approval of cost is mandatory.
- `enable_interconnect`: OCI circuit request(s), requiring foundations and verified eligibility.
- `provider_service_id`: regional FastConnect service specifically matching this offering.
- `bandwidth_shape_name`: shape supported by that service; confirm current availability.
- `allowed_tcp_ports`: reviewed ports only, scoped to the opposite workload subnet.
- `aws_account_id`: expected AWS provider account and managed-service remote owner.
- `aws_region` / `aws_az`: matching regional gateway and private subnet placement.
- `aws_dx_asn` / `aws_vgw_asn`: distinct DXGW and VGW ASNs; this does not configure managed-service BGP manually.

## Deployment Workflow

1. Verify current OCI/AWS offering access, supported local region pair, account ownership, quota, bandwidth and charges. The disabled example's regions are placeholders, not an approved pair.
2. Set `costs_approved=true` and `enable_foundation=true`; inspect the plan before any apply. This creates both cloud networks and the VGW/DXGW association.
3. Confirm provider service selection specifically identifies the managed AWS Interconnect offering; do not substitute a generic partner connection.
4. Set `region_pair_verified=true`, the verified `provider_service_id` and `enable_interconnect=true`. Review the OCI-first private circuit request targeting the selected AWS account and region. Oracle currently lists Ashburn (`us-ashburn-1`) and AWS Northern Virginia (`us-east-1`) as the supported pair for this service.
5. Copy the activation key securely from OCI and accept the managed multicloud Interconnect in AWS against the created Direct Connect gateway. This acceptance and the AWS managed object are operator/provider managed, outside this Terraform root.
6. Wait for provider provisioning and BGP UP. Verify the DRG and DXGW/VGW route scope and bidirectional application traffic with separately approved workloads.
7. Test provider-path resilience and capture runtime evidence before any production acceptance. No customer VIF or manually configured managed-service BGP peer is required by this blueprint.
8. Coordinate teardown with both owners. Terminate the managed circuit from either OCI or AWS; the managed service removes the peer circuit automatically. Reconcile the OCI circuit with Terraform and verify termination in both inventories before removing the gateway association and remaining foundations.

## Local Validation

```bash
terraform init -backend=false
terraform validate
terraform test
```

Tests replace both providers with mocks; they make no cloud API calls. They test
disabled defaults, private foundations, scoped access, circuit parameters and
negative cost/address/region inputs. This is not provider API acceptance,
partner provisioning, BGP, routing, latency, encryption or failover evidence.

## Outputs And Operations

`resource_ids` identifies key created networking resources. `blueprint_name` and
`name_prefix` support runbooks. Read identifiers and service activation tokens
only through approved local workflows. Keep all local inputs, saved plans and
state files outside Git. Enable a reviewed encrypted remote backend before use.

Use `ansible/plan.yml`, `ansible/apply.yml`, and `ansible/destroy.yml` for the
shared runner. Apply/destroy require its existing confirmation environment
variables. This request authorizes code and diagrams, not cloud deployment.

## Limits

No VPN fallback, workloads, DNS resolver/records, customer IAM policies or
traffic probes are created. The cloud backbones remain provider-owned.
Oracle documents MACsec between its FastConnect devices and AWS network
devices. Validate application-layer encryption and service acceptance
separately. [Oracle Interconnect for AWS](https://docs.oracle.com/en-us/iaas/Content/multicloud/interconnect-aws.htm)

## Official References

- [Oracle Interconnect for AWS](https://docs.oracle.com/en-us/iaas/Content/multicloud/interconnect-aws.htm)
- [AWS managed create/accept workflow](https://docs.aws.amazon.com/interconnect/latest/userguide/getting-started-multicloud.html)
- [AWS Direct Connect gateway association](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/dx_gateway_association)
- [OCI virtual circuit provider schema](https://docs.oracle.com/en-us/iaas/tools/terraform-provider-oci/latest/docs/r/core_virtual_circuit.html)

## Networking review — 2026-11-03

See the [networking review and validation matrix](../../../docs/NETWORKING-REVIEW-20261103.md) for the source scope, local checks, corrections and remaining external prerequisites. Historical cloud lifecycle evidence is not extended by this local review.

For cross-cloud traffic, prefer a supported native Interconnect or an explicitly reviewed private partner circuit as the primary transport. Use VPN as an independently configured backup, or as the alternative when Interconnect is unavailable or unsuitable. Confirm [current connection locations](../../../docs/multicloud/INTERCONNECT-REGIONS.md), account eligibility, route preference, both return paths and actual failover behavior; an identifier contract alone establishes none of these.

## Repository-wide transport review — 2026-11-04

Prefer a supported native Interconnect or reviewed private partner circuit for private cross-cloud workload traffic. VPN is a separately configured backup or alternative when dedicated connectivity cannot be used. FastConnect/Interconnect and VPN must use separate connectors and transport segments; application replication/API arrows describe a different relationship. This design preference does not create missing gateways, circuits, VPN peers, route policy or automatic failover; prerequisites shown as external remain operator-owned.

See the [repository review](../../../docs/REPOSITORY-REVIEW-20261104.md) and [dated commercial region matrix](../../../docs/multicloud/INTERCONNECT-REGIONS.md). Availability, activation, permissions and traffic need separate acceptance.
