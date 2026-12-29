output "edge_ipv4_address" {
  description = "Reserved external IPv4 address for HTTPS tests using the environment group hostname."
  value       = google_compute_global_address.edge.address
}

output "psc_neg_name" {
  description = "Name of the regional Private Service Connect consumer network endpoint group."
  value       = google_compute_region_network_endpoint_group.apigee.name
}
