# GCP and OCI Cross-Cloud DR - GCP Companion

This is an independent Terraform root using `infrastructure.tf`, with its own deployment state and separately authenticated ADC project credentials. It does not read the OCI root automatically.

Copy the disabled example inputs, enable only approved APIs and review `terraform plan` before applying. OCI profile DEFAULT does not authenticate Google Cloud. Existing project/billing and required Compute, service-specific and IAM APIs are prerequisites, not created resources.

Use `ansible/gcp-plan.yml`, `gcp-apply.yml` and `gcp-destroy.yml` from the parent blueprint. The shared Terraform runner enforces apply/destroy confirmation. Do not point this directory at OCI deployment state.

Set `enabled = true` and `costs_approved = true` for the private network and
versioned backup bucket. Set `enable_workload = true` and supply
`standby_image` to add the standby VM and its service account.

The standby VM has deletion protection by default. For a reviewed teardown or
replacement, keep the workload enabled, set `standby_vm_deletion_protection`
to `false`, and apply the deletion-protection change first. Once that update
succeeds, plan the removal or replacement separately. Restore deletion
protection after replacing the VM. Preserve required backups and remove
remaining object versions under the applicable retention policy before
destroying the bucket.
[Google provider deletion protection](https://registry.terraform.io/providers/hashicorp/google/7.46.2/docs/resources/compute_instance)

Keep protected inputs, credentials and saved plans out of Git.

Local schema/mocked checks are configuration evidence only. No Google API discovery, deployment, workload execution, connectivity, replication or recovery test has been run.
