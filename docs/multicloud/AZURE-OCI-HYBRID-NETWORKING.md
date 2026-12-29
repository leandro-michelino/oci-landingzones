# Azure + OCI Hybrid Networking Design Record

This design record maps to the available networking blueprints:
- `blueprints/networking/azure-oci-dual-connectivity/`
- `blueprints/networking/azure-vwan-oci-drg-transit/`

## Deployment Purpose

Provide deterministic and auditable network connectivity between Azure and OCI
with OCI as primary routing hub, Interconnect as the preferred transport when
available, and a separately configured IPSec path. The vWAN transit blueprint
uses a classic VPN topology as an alternative to its direct virtual hub
attachment. See the [transit design record](AZURE-VWAN-OCI-DRG-TRANSIT.md).

## Primary Outcomes

- Private cloud-to-cloud connectivity for critical workloads.
- Explicit fallback path with route-policy and runbook contracts.
- Route segmentation by environment and workload class.
- DNS forwarding and health-probe assumptions captured as output contracts.
- Repeatable hand-off for platform and network operations teams.

## Architecture At A Glance

| Item | Details |
| --- | --- |
| Blueprint paths | `blueprints/networking/azure-oci-dual-connectivity/` and `blueprints/networking/azure-vwan-oci-drg-transit/` |
| Azure side | Azure VNet connectivity edge + optional VPN Gateway resources; vWAN and vHub transit route-domain option in the transit blueprint |
| OCI side | OCI primary VCN + DRG + optional CPE/IPSec fallback resources |
| Primary path when present | ExpressRoute + FastConnect via approved partner |
| IPSec path | Optional separate VPN resources in the dual-connectivity design; classic VPN alternative in the vWAN transit design. |
| Routing model | BGP-oriented route exchange with explicit CIDR contracts |
| DNS model | Private DNS forwarding and health-probe contract metadata |

## Service Region Availability

Check the [connection location matrix](INTERCONNECT-REGIONS.md#azure-12-oci-locations-and-expressroute-peering-locations)
and the provider sources linked there before production placement.

## Architecture

```text
+--------------------------------------------------------------------------------------------------+
| Azure + OCI Hybrid Networking                                                                    |
+--------------------------------------------------------------------------------------------------+
| {Azure}                                                                                          |
| [Connectivity VNet + route table + NSG] -> [ExpressRoute path] -> (Partner Edge)               |
|                            |                                                                     |
|                            `-> [Azure VPN fallback edge]                                         |
|                                                                                                  |
|                               private primary + encrypted fallback                               |
|                                                                                                  |
| {OCI primary}                                                                                    |
| [DRG primary] <-> [Primary VCN subnet route/security controls]                                  |
|      |                                                                                           |
|      `-> [Optional CPE + IPSec fallback tunnel resources]                                       |
|                                                                                                  |
| Contract outputs: connectivity mode, path preference, CIDR exchange, DNS/probe, runbook steps  |
+--------------------------------------------------------------------------------------------------+
```

## Traffic And Segmentation Model

- Segment route domains by production, nonproduction, and shared services.
- Advertise only approved CIDRs between clouds.
- Keep management and workload subnets separated.
- Use NSGs and route tables to enforce east-west and north-south intent.

## Security Controls

- Encrypt fallback-path traffic using IPSec.
- Use Interconnect as default path when it is available.
- Use `without-interconnect` mode for low-cost rollout tests.
- Log route and tunnel state and forward to central observability.
- Prevent route leak by filtering broad supernets where not required.

## Inputs To Settle Before Build

- Interconnect circuit ownership and lifecycle model.
- Azure VPN edge endpoint ownership for fallback.
- BGP ASN and timer ownership.
- Approved CIDR ranges and overlap remediation plan.
- DNS resolution ownership and forwarding zones.
- Expected failover and failback objective timing.

## Outputs And Hand-Off

Both Terraform roots publish `resource_ids`, `ipsec_fallback_contract`,
`dns_contract`, and `runbook_contract`. The dual-connectivity root also
publishes `connectivity_contract` and `routing_contract`. The transit root
publishes `interconnect_contract` and `transit_contract`. Read the Azure-side
gateway and VNet IDs from the corresponding Bicep deployment outputs.

## Validation Checklist

- End-to-end route assumptions match approved CIDRs.
- Non-approved CIDRs are denied by route and security controls.
- Primary and fallback path behavior matches contract outputs.
- DNS forwarding and probe assumptions are deterministic.
- Telemetry is available for route-state and tunnel-state monitoring.

## Deployment Steps

1. Set OCI profile:
```bash
export OCI_PROFILE=DEFAULT
export OCI_CLI_PROFILE=DEFAULT
```
2. Keep `connectivity_mode="without-interconnect"` during test runs.
3. Run Azure side apply using the blueprint-local playbooks.
4. Keep Azure VNet and vHub prefixes non-overlapping.
5. Use alphanumeric-only VPN shared key when pairing Azure with OCI IPSec fallback.
6. If zone mutation errors happen on reused Public IP resources, destroy the test resource group and rerun apply.
7. Run IPSec verification playbooks with OCI IPSec OCID and optional test VM ping inputs.
8. Azure VPN gateway creation can take around 45 to 60 minutes.
9. Destroy test resource groups right after validation.
