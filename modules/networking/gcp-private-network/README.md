# GCP Private Network Foundation

Reusable private VPC, subnet with flow logs, Cloud Router and conditional scoped ingress for GCP counterparts. All cloud resources are disabled by default. Existing project, billing, Compute API and scoped ADC credentials are prerequisites; this module does not manage those resources.

Network creation requires `enabled=true` and `costs_approved=true`. Public default routes are deleted. An explicitly enabled Cloud NAT and default Internet route provide optional egress; otherwise API/artifact reachability and routes remain operator prerequisites. Private Google Access alone is not proof of service reachability. Firewall ingress requires both peer CIDRs and ports, and applies only to workload VMs with the output network tag. It does not automatically authorize GKE Pods, Cloud Run or private service networking.

Pass `secondary_ranges` for optional GKE subnet ranges. The module configures
Cloud Router with a fixed BGP ASN of 16550 for Partner Interconnect. The
[hybrid backbone companion](../../../blueprints/networking/gcp-oci-hybrid-network-backbone/gcp/README.md)
defines a separate router and ASN for HA VPN. Cloud Router provides the BGP
control plane. Routing and actual reachability depend on the surrounding
network and transport configuration.

No cross-cloud circuit, VPN, workload, DNS, organization policy, KMS key or service IAM grant is implied. Companion blueprint roots add those resources or label external dependencies explicitly. The schema and mocked tests are local configuration evidence only.

See [inputs](variables.tf), [outputs](outputs.tf), and the
[four mocked plan cases](tests/safety.tftest.hcl). The module exports the network,
subnet, and router identifiers for companion resources, along with the
`network_tag` used by the optional ingress rule.
