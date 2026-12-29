# Azure vWAN + OCI DRG Transit (Design Record)

This document keeps design rationale for the available
`blueprints/networking/azure-vwan-oci-drg-transit/` blueprint.
Use the blueprint folder as the source of truth for operator workflow,
inputs, contracts, and day-2 runbooks.

## Purpose

Capture an OCI-primary transit pattern where OCI DRG remains the main
cross-cloud routing control plane while Azure Virtual WAN and Virtual Hub
organize Azure-side route domains.

## Scope Summary

| Area | Notes |
| --- | --- |
| Primary control plane | OCI DRG and OCI route policy remain primary. |
| Azure transit domain | Azure Virtual WAN plus Virtual Hub route domain. |
| Preferred dedicated path | Interconnect (ExpressRoute + FastConnect), with activated circuits and an externally managed Azure hub ExpressRoute gateway and connection. |
| VPN alternative | Classic VNet VPN Gateway plus site-to-site IPSec. Its mode excludes the direct workload VNet connection to the virtual hub. |
| Route governance | Segment metadata for prod, nonprod, and management lanes. |
| DNS and probes | DNS contract plus probe FQDN for health validation and cutover checks. |

## Architecture Snapshot

```text
OCI DRG (primary transit control)
  |-- OCI VCN route tables and security controls
  |-- Interconnect metadata contract
  |-- IPSec fallback contract
  `-- Runbook + DNS contracts
           |
           v
Azure vWAN + vHub
  |-- direct workload VNet connection (deployVpnGateway=false)
  `-- alternative: workload VNet with classic VPN Gateway (deployVpnGateway=true)
```

## Operational Notes

- Keep OCI as primary (`oci_is_primary=true`) for this variant.
- For a VPN-only rollout, set `connectivity_mode="without-interconnect"`,
  `enable_ipsec_fallback=true` on OCI and `deployVpnGateway=true` in Bicep.
- For dedicated mode, set `connectivity_mode="interconnect"`, pass the
  FastConnect, ExpressRoute, virtual WAN, and virtual hub IDs, and keep
  `deployVpnGateway=false`. Confirm the externally managed ExpressRoute
  gateway and circuit connection before routing workload traffic.
- Review topology and ownership before switching modes. Inspect the deployment
  plan for removal of the direct hub connection. A concurrent native vWAN
  VPN backup requires a separately managed gateway and site connection.
- Keep vWAN and vHub IDs in local ignored tfvars or secure pipeline variables.
- Use blueprint outputs as the contract source for NOC and SRE handoff.
- Use Brazil regions as baseline for multicloud validation in this repository:
  OCI `sa-saopaulo-1` and Azure `brazilsouth`.
- Treat route and security wiring as mandatory before packet tests:
  - Azure workload route table must include OCI CIDRs through `VirtualNetworkGateway`.
  - Azure NSG must allow ICMP/SSH from OCI test CIDRs.
  - OCI subnet route table must include Azure CIDRs through DRG.
  - OCI security list must allow ICMP/SSH from Azure test CIDRs.

## Linux VM Connectivity Test Recipe

Use this for real packet-path verification in `without-interconnect` mode:

1. Apply OCI side and Azure side resources from the blueprint runbooks.
2. Create one Linux VM in OCI transit workload subnet.
3. Create one Linux VM in the Azure workload subnet behind the classic VPN
   gateway. In this mode, `azureVirtualHubConnectionId` is empty.
4. Verify control-plane health:
   - Azure VPN connection state is `Connected`.
   - At least one OCI IPSec tunnel is `UP`.
5. Run in-guest ping from Azure VM to OCI VM private IP.
6. Run reverse ping/TCP probes from OCI VM to Azure VM private IP.
7. Keep resources until packet tests are complete, then destroy according to approved cleanup order.
8. When running `ansible/azure-ipsec-verify.yml`, set `OCI_CLI_REGION=sa-saopaulo-1`.
9. During cleanup, wait for Azure resource-group deletion to finish because
   VPN Gateway and vWAN dependencies can keep resources in `Deleting` for a while.

## Interconnect Validation Notes

For public examples, keep validation guidance generic and avoid committing
real lab compartments, run dates, provider-key values, peer IPs, VLANs, or
quota details. Operators should capture those values in the deployment runbook
or pipeline logs for the specific environment.

- Pair the Azure ExpressRoute peering location with the OCI FastConnect region.
- Create Azure Private Peering first, then pass the Azure service key to OCI.
- Read the provider-key values returned by OCI and apply them to Azure Private
  Peering.
- Treat control-plane success and packet-flow validation as separate gates.
- Keep IPSec fallback quotas and limits in environment-specific notes.

## Blueprint Source

- `blueprints/networking/azure-vwan-oci-drg-transit/`
