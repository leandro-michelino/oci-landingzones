# OCI HeatWave and GCP MySQL DR - GCP Companion

This is an independent Terraform root using `infrastructure.tf`, with its own deployment state and separately authenticated ADC project credentials. It does not read the OCI root automatically.

Copy the disabled example inputs, enable only approved APIs and review `terraform plan` before applying. OCI profile DEFAULT does not authenticate Google Cloud. Existing project/billing and required Compute, service-specific and IAM APIs are prerequisites, not created resources.

Use `ansible/gcp-plan.yml`, `gcp-apply.yml` and `gcp-destroy.yml` from the parent blueprint. The shared Terraform runner enforces apply/destroy confirmation. Do not point this directory at OCI deployment state.

All creation flags default false. Protected inputs, credentials and saved plans must remain out of Git. Deletion protection and non-empty versioned buckets require explicit reviewed removal and data handling before teardown; do not force-destroy backups.

`cloud_sql_database_version` accepts `MYSQL_8_0` (default) and `MYSQL_8_4`.
The 8.4 example explicitly selects Cloud SQL Enterprise so the existing custom
machine tier is supported. Google ordinarily defaults MySQL 8.4 to Enterprise
Plus. Confirm source and destination compatibility and inspect the saved plan
before a major-version upgrade of an existing instance.
[Cloud SQL edition and machine series](https://docs.cloud.google.com/sql/docs/mysql/choose-edition)

## Approved Teardown

The Cloud SQL instance has Terraform deletion protection enabled by default. Verify that database backups are recoverable and approved for retention.
Keep the current workload and foundation flags enabled while you review and
apply `enable_deletion_protection = false` in this root. Verify that the change
only clears protection. Review the destroy plan and use the guarded
`gcp-destroy.yml` runner in a separate step. Restore `true` if teardown is canceled.

Local schema/mocked checks are configuration evidence only. No Google API discovery, deployment, workload execution, connectivity, replication or recovery test has been run.
