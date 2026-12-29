variable "gke_project_id" {
  description = "Project ID of the existing GKE cluster and its Workload Identity Federation pool."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.gke_project_id))
    error_message = "Specify a Google Cloud project ID."
  }
}

variable "gke_project_number" {
  description = "Numeric Google Cloud project number for the GKE workload identity pool."
  type        = string
  default     = null

  validation {
    condition     = var.gke_project_number == null || can(regex("^[0-9]+$", var.gke_project_number))
    error_message = "Specify the project number as a string of digits."
  }
}

variable "namespace" {
  description = "Kubernetes namespace for the application's dedicated service account."
  type        = string
  default     = "oracle-app"

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$", var.namespace))
    error_message = "The namespace must be a lowercase Kubernetes DNS label."
  }
}

variable "service_account_name" {
  description = "Name of the application's dedicated Kubernetes service account."
  type        = string
  default     = "oracle-client"

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$", var.service_account_name)) && var.service_account_name != "default"
    error_message = "Use a dedicated, non-default Kubernetes service account with a lowercase DNS label."
  }
}

variable "secret_project_id" {
  description = "Project ID containing the existing global Secret Manager secrets. Defaults to the GKE project."
  type        = string
  default     = null

  validation {
    condition     = var.secret_project_id == null || can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.secret_project_id))
    error_message = "Specify a Google Cloud project ID or leave it unset."
  }
}

variable "secret_ids" {
  description = "Short IDs of the existing global secrets dedicated to this application. Supply identifiers only."
  type        = set(string)
  default     = []
  nullable    = false

  validation {
    condition     = alltrue([for secret_id in var.secret_ids : can(regex("^[A-Za-z0-9_-]{1,255}$", secret_id))])
    error_message = "Use short Secret Manager IDs with letters, numbers, underscores, or hyphens."
  }
}

variable "enable_workload_secret_access" {
  description = "Grant the exact GKE principal read access to the listed secrets."
  type        = bool
  default     = false
  nullable    = false

  validation {
    condition     = !var.enable_workload_secret_access || (var.gke_project_number != null && length(var.secret_ids) > 0)
    error_message = "Set the GKE project number and at least one secret ID before enabling workload access."
  }
}

variable "autonomous_database" {
  description = "Optional Oracle Database@Google Cloud Autonomous AI Database reference for a read-only metadata lookup."
  type = object({
    project_id = string
    location   = string
    id         = string
  })
  default = null

  validation {
    condition = var.autonomous_database == null || try(
      can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.autonomous_database.project_id)) &&
      can(regex("^[a-z0-9-]+$", var.autonomous_database.location)) &&
      can(regex("^[a-zA-Z0-9_-]+$", var.autonomous_database.id)),
      false
    )
    error_message = "Supply the database project ID, region, and short Autonomous AI Database ID."
  }
}
