output "vpc_self_link" {
  description = "The self-link of the VPC"
  value       = google_compute_network.vpc.self_link
}

output "private_subnet_self_link" {
  description = "The self-link of the private subnet"
  value       = google_compute_subnetwork.private.self_link
}
output "vpc_id" {
  description = "The ID of the VPC network"
  value       = google_compute_network.vpc.id
}