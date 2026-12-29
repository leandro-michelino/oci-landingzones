mock_provider "google" {
  override_during = plan

  mock_data "google_oracle_database_autonomous_database" {
    defaults = {
      id = "projects/example-odb-project/locations/us-east4/autonomousDatabases/oracleapp"
    }
  }
}

variables {
  gke_project_id     = "example-gke-project"
  gke_project_number = "123456789012"
  secret_project_id  = "example-secrets-project"
  secret_ids         = ["oracle-app-password", "oracle-app-wallet"]
}

run "no_grants_or_database_lookup_by_default" {
  command = plan

  assert {
    condition     = length(google_secret_manager_secret_iam_member.workload) == 0 && length(data.google_oracle_database_autonomous_database.existing) == 0
    error_message = "Default settings must leave IAM and database discovery disabled."
  }
}

run "only_selected_secret_grants" {
  command = plan

  variables {
    enable_workload_secret_access = true
  }

  assert {
    condition = toset(keys(google_secret_manager_secret_iam_member.workload)) == var.secret_ids && alltrue([
      for grant in google_secret_manager_secret_iam_member.workload :
      grant.project == "example-secrets-project" &&
      grant.role == "roles/secretmanager.secretAccessor" &&
      grant.member == "principal://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/example-gke-project.svc.id.goog/subject/ns/oracle-app/sa/oracle-client"
    ])
    error_message = "Only the selected secrets should grant access to the exact project-pool workload principal."
  }
}

run "reject_grants_without_secret_ids" {
  command = plan

  variables {
    enable_workload_secret_access = true
    secret_ids                    = []
  }

  expect_failures = [var.enable_workload_secret_access]
}

run "reject_grants_without_project_number" {
  command = plan

  variables {
    enable_workload_secret_access = true
    gke_project_number            = null
  }

  expect_failures = [var.enable_workload_secret_access]
}

run "lookup_existing_database_only" {
  command = plan

  variables {
    autonomous_database = {
      project_id = "example-odb-project"
      location   = "us-east4"
      id         = "oracleapp"
    }
  }

  assert {
    condition = (
      output.autonomous_database_resource_id == "projects/example-odb-project/locations/us-east4/autonomousDatabases/oracleapp" &&
      length(google_secret_manager_secret_iam_member.workload) == 0
    )
    error_message = "Database discovery should resolve the existing database without changing secret IAM."
  }
}
