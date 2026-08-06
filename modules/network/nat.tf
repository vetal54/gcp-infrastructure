# Cloud NAT IP Address
resource "google_compute_address" "nat" {
  name         = "${var.network_name}-nat-ip"
  address_type = "EXTERNAL"
  network_tier = "PREMIUM"
  region       = var.region
}

# Cloud Router
resource "google_compute_router" "router" {
  name    = "${var.network_name}-router"
  region  = var.region
  network = google_compute_network.vpc.id
}

# Cloud NAT Gateway
resource "google_compute_router_nat" "nat" {
  name   = "${var.network_name}-nat"
  region = var.region
  router = google_compute_router.router.name

  nat_ip_allocate_option             = "MANUAL_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"
  nat_ips                            = [google_compute_address.nat.self_link]

  subnetwork {
    name                    = google_compute_subnetwork.private.self_link
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }
}