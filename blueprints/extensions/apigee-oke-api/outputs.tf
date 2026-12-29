output "resource_ids" {
  description = "Apigee proxy and deployment IDs when managed by this root."
  value = {
    proxy      = one(google_apigee_api.proxy[*].id)
    deployment = one(google_apigee_api_deployment.proxy[*].id)
  }
}

output "proxy_revision" {
  description = "Most recent revision reported for the proxy managed by this root."
  value       = one(google_apigee_api.proxy[*].latest_revision_id)
}

output "hello_url" {
  description = "Configured HTTPS Hello World URL when deployment is enabled. This is an endpoint contract."
  value       = local.deployment_enabled ? "https://${var.apigee.edge_hostname}${var.base_path}/hello" : null
}
