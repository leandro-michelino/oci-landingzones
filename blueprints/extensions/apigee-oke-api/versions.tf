terraform {
  required_version = ">= 1.12.0"

  required_providers {
    archive = {
      source  = "hashicorp/archive"
      version = "= 2.7.1"
    }
    google = {
      source  = "hashicorp/google"
      version = "= 7.46.2"
    }
  }
}
