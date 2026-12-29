provider "google" {
  project = var.project_id
  region  = var.runtime_region
}

resource "google_compute_network" "edge" {
  name                    = "${var.name_prefix}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "edge" {
  name          = "${var.name_prefix}-subnet"
  region        = var.runtime_region
  network       = google_compute_network.edge.self_link
  ip_cidr_range = var.subnet_cidr
}

resource "google_compute_region_network_endpoint_group" "apigee" {
  name                  = "${var.name_prefix}-psc-neg"
  region                = var.runtime_region
  network_endpoint_type = "PRIVATE_SERVICE_CONNECT"
  psc_target_service    = var.service_attachment
  network               = google_compute_network.edge.self_link
  subnetwork            = google_compute_subnetwork.edge.self_link
}

resource "google_compute_global_address" "edge" {
  name         = "${var.name_prefix}-ipv4"
  address_type = "EXTERNAL"
  ip_version   = "IPV4"
}

resource "google_compute_backend_service" "apigee" {
  name                  = "${var.name_prefix}-backend"
  protocol              = "HTTPS"
  load_balancing_scheme = "EXTERNAL_MANAGED"

  backend {
    # Omit the provider's default UTILIZATION mode for the PSC backend.
    balancing_mode = ""
    group          = google_compute_region_network_endpoint_group.apigee.self_link
  }
}

resource "google_compute_url_map" "edge" {
  name            = "${var.name_prefix}-url-map"
  default_service = google_compute_backend_service.apigee.self_link
}

resource "google_compute_target_https_proxy" "edge" {
  name             = "${var.name_prefix}-https"
  url_map          = google_compute_url_map.edge.self_link
  ssl_certificates = [var.ssl_certificate]
}

resource "google_compute_global_forwarding_rule" "https" {
  name                  = "${var.name_prefix}-forwarding"
  target                = google_compute_target_https_proxy.edge.self_link
  ip_address            = google_compute_global_address.edge.address
  ip_protocol           = "TCP"
  port_range            = "443"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  network_tier          = "PREMIUM"
}
