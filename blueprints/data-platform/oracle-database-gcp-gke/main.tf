locals {
  secret_project_id = coalesce(var.secret_project_id, var.gke_project_id)
  workload_principal = var.gke_project_number == null ? null : format(
    "principal://iam.googleapis.com/projects/%s/locations/global/workloadIdentityPools/%s.svc.id.goog/subject/ns/%s/sa/%s",
    var.gke_project_number,
    var.gke_project_id,
    var.namespace,
    var.service_account_name,
  )
}

data "google_oracle_database_autonomous_database" "existing" {
  count = var.autonomous_database == null ? 0 : 1

  project                = var.autonomous_database.project_id
  location               = var.autonomous_database.location
  autonomous_database_id = var.autonomous_database.id
}

resource "google_secret_manager_secret_iam_member" "workload" {
  for_each = var.enable_workload_secret_access ? var.secret_ids : toset([])

  project   = local.secret_project_id
  secret_id = each.key
  role      = "roles/secretmanager.secretAccessor"
  member    = local.workload_principal
}
