provider "google" {
  project = try(var.apigee.organization, null)
}
