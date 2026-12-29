# GCP and OCI Hybrid Network Backbone - GCP Companion

This is an independent Terraform root using `infrastructure.tf`, with its own deployment state and separately authenticated ADC project credentials. It does not read the OCI root automatically.

Copy the disabled example inputs, enable only approved APIs and review `terraform plan` before applying. OCI profile DEFAULT does not authenticate Google Cloud. Existing project/billing and required Compute, service-specific and IAM APIs are prerequisites, not created resources.

Use `ansible/gcp-plan.yml`, `gcp-apply.yml` and `gcp-destroy.yml` from the parent blueprint. The shared Terraform runner enforces apply/destroy confirmation. Do not point this directory at OCI deployment state.

Set `enabled = true` and `costs_approved = true` for the private network and
both Partner Interconnect VLAN attachments. Pair the attachments through the
provider workflow before enabling `enable_bgp` with the assigned peer addresses.
Use `enable_vpn` to create the separate HA VPN gateway and router, then request
the tunnels with `enable_vpn_tunnels` after obtaining the OCI endpoints. Keep
pairing keys, tunnel secrets, credentials, and saved plans out of Git.

Local schema/mocked checks are configuration evidence only. No Google API discovery, deployment, workload execution, connectivity, replication or recovery test has been run.

BGP peer addresses preserve the host portion of the assigned Oracle interface CIDR. For example, `169.254.10.1/30` configures peer `169.254.10.1`, not subnet `169.254.10.0`. This applies to both Partner Interconnect and HA VPN peers. See [the networking review](../../../../docs/NETWORKING-REVIEW-20261103.md).
