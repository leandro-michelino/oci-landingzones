locals {
  import_enabled     = var.create_proxy && var.apigee != null
  deployment_enabled = local.import_enabled && var.deploy_proxy && try(var.apigee.ingress_verified, false)

  proxy_files = local.import_enabled ? {
    "apiproxy/${var.proxy_name}.xml" = templatefile("${path.module}/proxy/api-proxy.xml.tftpl", {
      name = var.proxy_name
    })
    "apiproxy/proxies/default.xml" = templatefile("${path.module}/proxy/proxy-endpoint.xml.tftpl", {
      base_path = var.base_path
    })
    "apiproxy/targets/oke.xml" = templatefile("${path.module}/proxy/target-endpoint.xml.tftpl", {
      target_hostname       = "${var.apigee.target_hostname}${var.apigee.target_base_path}"
      client_keystore_ref   = var.apigee.client_keystore_ref
      client_key_alias      = var.apigee.client_key_alias
      server_truststore_ref = var.apigee.server_truststore_ref
    })
    "apiproxy/policies/Verify-Client-Key.xml" = file("${path.module}/proxy/verify-client-key.xml")
    "apiproxy/policies/Remove-Client-Key.xml" = file("${path.module}/proxy/remove-client-key.xml")
  } : {}
}

data "archive_file" "proxy" {
  count = local.import_enabled ? 1 : 0

  type             = "zip"
  output_file_mode = "0644"
  output_path      = "${path.module}/.terraform/apigee-${sha256(jsonencode(local.proxy_files))}.zip"

  dynamic "source" {
    for_each = local.proxy_files

    content {
      filename = source.key
      content  = source.value
    }
  }
}

resource "google_apigee_api" "proxy" {
  count = local.import_enabled ? 1 : 0

  name          = var.proxy_name
  org_id        = var.apigee.organization
  config_bundle = data.archive_file.proxy[0].output_path
}

resource "google_apigee_api_deployment" "proxy" {
  count = local.deployment_enabled ? 1 : 0

  org_id      = google_apigee_api.proxy[0].org_id
  environment = var.apigee.environment
  proxy_id    = google_apigee_api.proxy[0].name
  revision    = google_apigee_api.proxy[0].latest_revision_id
}
