# VPC Network
resource "google_compute_network" "vpc" {
  name                            = var.network_name
  routing_mode                    = "REGIONAL"
  auto_create_subnetworks         = false
  delete_default_routes_on_create = true
}

# Default route for internet access
resource "google_compute_route" "default_route" {
  name             = "${var.network_name}-default-route"
  dest_range       = "0.0.0.0/0"
  network          = google_compute_network.vpc.name
  next_hop_gateway = "default-internet-gateway"
}

# API required for VPC peering to Google-managed services
resource "google_project_service" "service_networking_api" {
  project = var.project_id
  service = "servicenetworking.googleapis.com"

  disable_on_destroy = false
}

# Reserved IP range for Google-managed services (Memorystore, Cloud SQL, etc.)
resource "google_compute_global_address" "private_service_access" {
  name          = "${var.network_name}-private-service-access"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = google_compute_network.vpc.id
}

# VPC Peering connection to Google's service producer network —
# required for Memorystore, Cloud SQL, and other managed services
# that need a private IP inside your VPC
resource "google_service_networking_connection" "private_vpc_connection" {
  network                 = google_compute_network.vpc.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_service_access.name]

  depends_on = [google_project_service.service_networking_api]
}