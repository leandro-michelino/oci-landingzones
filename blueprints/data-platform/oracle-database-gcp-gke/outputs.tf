output "blueprint_name" {
  description = "Stable deployment identifier for runbooks and reporting."
  value       = "oracle-database-gcp-gke"
}

output "workload_identity_principal" {
  description = "Exact project-pool principal used for the application's secret grants."
  value       = local.workload_principal
}

output "kubernetes_service_account" {
  description = "Kubernetes namespace and service account to use in the application manifests."
  value = {
    namespace = var.namespace
    name      = var.service_account_name
  }
}

output "secret_resource_names" {
  description = "Resource names of secrets granted to the application, keyed by short secret ID."
  value = {
    for secret_id, grant in google_secret_manager_secret_iam_member.workload :
    secret_id => "projects/${grant.project}/secrets/${secret_id}"
  }
}

output "autonomous_database_resource_id" {
  description = "Provider resource ID returned by the optional read-only Autonomous AI Database lookup."
  value       = one(data.google_oracle_database_autonomous_database.existing[*].id)
}
