mock_provider "archive" {
  mock_data "archive_file" {
    defaults = {
      output_path = ".terraform/mock-apigee.zip"
    }
  }
}

mock_provider "google" {
  mock_resource "google_apigee_api" {
    defaults = {
      latest_revision_id = "1"
    }
  }
}

run "no_cloud_resources_by_default" {
  command = plan

  assert {
    condition     = length(google_apigee_api.proxy) == 0 && length(google_apigee_api_deployment.proxy) == 0
    error_message = "The default must leave Apigee import and deployment disabled."
  }
}

run "requires_organization_before_import" {
  command = plan

  variables {
    create_proxy = true
  }

  expect_failures = [var.create_proxy]
}

run "deployment_requires_import" {
  command = plan

  variables {
    deploy_proxy = true
    apigee = {
      organization          = "example-apigee-project"
      environment           = "test"
      edge_hostname         = "api.example.com"
      target_hostname       = "oke-api-origin.example.com"
      client_keystore_ref   = "oke-client-keystore"
      client_key_alias      = "oke-client"
      server_truststore_ref = "oke-server-truststore"
      ingress_verified      = true
    }
  }

  expect_failures = [var.deploy_proxy]
}

run "import_with_tls_and_app_key_policies" {
  command = plan

  variables {
    create_proxy = true
    apigee = {
      organization          = "example-apigee-project"
      environment           = "test"
      edge_hostname         = "api.example.com"
      target_hostname       = "oke-api-origin.example.com"
      client_keystore_ref   = "oke-client-keystore"
      client_key_alias      = "oke-client"
      server_truststore_ref = "oke-server-truststore"
    }
  }

  assert {
    condition     = length(google_apigee_api.proxy) == 1 && length(google_apigee_api_deployment.proxy) == 0
    error_message = "Import must remain separate from deployment."
  }

  assert {
    condition = (
      strcontains(local.proxy_files["apiproxy/targets/oke.xml"], "<URL>https://oke-api-origin.example.com</URL>") &&
      strcontains(local.proxy_files["apiproxy/targets/oke.xml"], "<ClientAuthEnabled>true</ClientAuthEnabled>") &&
      strcontains(local.proxy_files["apiproxy/targets/oke.xml"], "<Enforce>true</Enforce>") &&
      strcontains(local.proxy_files["apiproxy/policies/Verify-Client-Key.xml"], "request.header.x-api-key") &&
      strcontains(local.proxy_files["apiproxy/policies/Remove-Client-Key.xml"], "<Header name=\"x-api-key\"/>")
    )
    error_message = "The imported bundles must enforce upstream mTLS and northbound application authentication."
  }
}

run "deploy_verified_ingress" {
  command = plan

  variables {
    create_proxy = true
    deploy_proxy = true
    apigee = {
      organization          = "example-apigee-project"
      environment           = "test"
      edge_hostname         = "api.example.com"
      target_hostname       = "oke-api-origin.example.com"
      target_base_path      = "/oke-lab"
      client_keystore_ref   = "oke-client-keystore"
      client_key_alias      = "oke-client"
      server_truststore_ref = "oke-server-truststore"
      ingress_verified      = true
    }
  }

  assert {
    condition     = length(google_apigee_api_deployment.proxy) == 1 && output.hello_url == "https://api.example.com/oke-api/hello"
    error_message = "An explicitly enabled and reviewed deployment must use the configured Apigee hostname and Hello World path."
  }

  assert {
    condition     = strcontains(local.proxy_files["apiproxy/targets/oke.xml"], "<URL>https://oke-api-origin.example.com/oke-lab</URL>")
    error_message = "The upstream prefix must be part of the origin URL independently of the client-facing route."
  }
}
