# GKE and OKE Active Passive - GCP Companion

This is an independent Terraform root using `infrastructure.tf`, with its own deployment state and separately authenticated ADC project credentials. It does not read the OCI root automatically.

Copy the disabled example inputs, enable only approved APIs and review `terraform plan` before applying. OCI profile DEFAULT does not authenticate Google Cloud. Existing project/billing and required Compute, service-specific and IAM APIs are prerequisites, not created resources.

Use `ansible/gcp-plan.yml`, `gcp-apply.yml` and `gcp-destroy.yml` from the parent blueprint. The shared Terraform runner enforces apply/destroy confirmation. Do not point this directory at OCI deployment state.

Set `enabled = true` and `costs_approved = true` for the private network.
Set `enable_workload = true` to add the private GKE Autopilot cluster on the
Regular release channel and the node service account. Keep credentials,
protected inputs, and saved plans out of Git.

## Approved Teardown

The GKE cluster has Terraform deletion protection enabled by default.
Keep the current workload and foundation flags enabled while you review and
apply `enable_deletion_protection = false` in this root. Verify that the change
only clears protection. Review the destroy plan and use the guarded
`gcp-destroy.yml` runner in a separate step. Restore `true` if teardown is canceled.

Local schema/mocked checks are configuration evidence only. No Google API discovery, deployment, workload execution, connectivity, replication or recovery test has been run.
