variable "project_id" {
  description = "Approved Google Cloud project that owns the Evaluation organization and edge certificate."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Use a Google Cloud project ID with 6 to 30 lowercase characters."
  }
}

variable "name_prefix" {
  description = "Unique lab resource prefix. Names append a resource suffix within the Compute Engine 63-character limit."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]([a-z0-9-]{0,50}[a-z0-9])?$", var.name_prefix))
    error_message = "Use a prefix of up to 52 characters starting with a lowercase letter, ending with a lowercase letter or digit, and containing only lowercase letters, digits, or hyphens."
  }
}

variable "runtime_region" {
  description = "Google Cloud region reported by the ACTIVE Apigee Evaluation instance."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]+-[a-z]+[0-9]+$", var.runtime_region))
    error_message = "Use a Google Cloud region name such as us-central1."
  }
}

variable "subnet_cidr" {
  description = "IPv4 CIDR for the dedicated PSC consumer subnet."
  type        = string
  default     = "10.120.0.0/28"
  nullable    = false

  validation {
    condition     = can(cidrnetmask(var.subnet_cidr))
    error_message = "Use an IPv4 CIDR for the PSC consumer subnet."
  }
}

variable "service_attachment" {
  description = "serviceAttachment returned by the ACTIVE Evaluation instance in runtime_region."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^(https://www[.]googleapis[.]com/compute/v1/)?projects/[a-z0-9-]+/regions/${var.runtime_region}/serviceAttachments/[a-z]([a-z0-9-]{0,61}[a-z0-9])?$", var.service_attachment))
    error_message = "Use the Compute Engine service attachment URI returned by the Apigee instance in runtime_region."
  }
}

variable "ssl_certificate" {
  description = "Self-link of an existing global Compute Engine SSL certificate in project_id covering the Apigee environment group hostname."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^https://www[.]googleapis[.]com/compute/v1/projects/${var.project_id}/global/sslCertificates/[a-z]([a-z0-9-]{0,61}[a-z0-9])?$", var.ssl_certificate))
    error_message = "Use a global Compute Engine SSL certificate self-link in project_id."
  }
}
