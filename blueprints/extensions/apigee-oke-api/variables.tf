variable "create_proxy" {
  description = "Import a dedicated API proxy bundle into the existing Apigee organization."
  type        = bool
  default     = false

  validation {
    condition     = !var.create_proxy || var.apigee != null
    error_message = "Set apigee before enabling create_proxy."
  }
}

variable "deploy_proxy" {
  description = "Deploy the imported proxy revision into the approved existing Apigee environment."
  type        = bool
  default     = false

  validation {
    condition     = !var.deploy_proxy || var.create_proxy
    error_message = "deploy_proxy requires create_proxy."
  }

  validation {
    condition     = !var.deploy_proxy || try(var.apigee.ingress_verified, false)
    error_message = "Verify Apigee runtime reachability, upstream mTLS and ingress authorization before enabling deploy_proxy."
  }
}

variable "proxy_name" {
  description = "Dedicated Apigee proxy name. Do not reuse the name of a proxy managed outside this blueprint."
  type        = string
  default     = "oci-oke-hello"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,38}[a-z0-9]$", var.proxy_name))
    error_message = "Use 3 to 40 lowercase letters, digits and hyphens, with a leading letter and an alphanumeric end."
  }
}

variable "base_path" {
  description = "Apigee route prefix attached to the environment-group hostname."
  type        = string
  default     = "/oke-api"

  validation {
    condition     = can(regex("^/[a-z0-9-]+(/[a-z0-9-]+)*$", var.base_path))
    error_message = "Use a non-root path with slash-separated lowercase letters, digits or hyphens."
  }
}

variable "apigee" {
  description = "Existing Apigee X environment, HTTPS hostnames and southbound TLS references."
  type = object({
    organization          = string
    environment           = string
    edge_hostname         = string
    target_hostname       = string
    target_base_path      = optional(string, "")
    client_keystore_ref   = string
    client_key_alias      = string
    server_truststore_ref = string
    ingress_verified      = optional(bool, false)
  })
  default = null

  validation {
    condition = var.apigee == null ? true : (
      can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.apigee.organization)) &&
      can(regex("^[a-z][a-z0-9-]*$", var.apigee.environment))
    )
    error_message = "Set an existing Apigee X organization project ID and a lowercase environment name."
  }

  validation {
    condition = var.apigee == null ? true : (
      alltrue([
        for hostname in [var.apigee.edge_hostname, var.apigee.target_hostname] :
        can(regex("^([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\\.)+[a-z]([a-z0-9-]{0,61}[a-z0-9])?$", hostname)) &&
        try(length(hostname) <= 253, false)
      ]) && var.apigee.edge_hostname != var.apigee.target_hostname
    )
    error_message = "Supply distinct lowercase DNS hostnames for the Apigee edge and upstream. Omit schemes, ports and paths."
  }

  validation {
    condition = var.apigee == null ? true : (
      var.apigee.target_base_path == "" || can(regex("^/[a-z0-9-]+(/[a-z0-9-]+)*$", var.apigee.target_base_path))
    )
    error_message = "Leave the target base path empty or use slash-separated lowercase letters, digits and hyphens, such as /oke-lab."
  }

  validation {
    condition = var.apigee == null ? true : alltrue([
      for name in [var.apigee.client_keystore_ref, var.apigee.client_key_alias, var.apigee.server_truststore_ref] :
      can(regex("^[A-Za-z0-9][A-Za-z0-9_.-]*$", name))
    ])
    error_message = "Supply existing Apigee keystore and truststore reference names and a client key alias using only letters, digits, dots, underscores or hyphens."
  }
}
