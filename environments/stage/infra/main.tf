# Instantiate the Network module
module "network" {
  source = "../../../modules/network"

  project_id   = "redis-monitoring-service"
  region       = "europe-west3"
  network_name = "main-vpc-stage"

  # Ensure APIs are enabled before creating network resources
  depends_on = [google_project_service.api]
}

# Instantiate the GKE module
module "gke" {
  source = "../../../modules/gke"

  project_id = "redis-monitoring-service"

  # Use a specific zone for stage to save costs on the control plane
  location = "europe-west3-a"

  cluster_name = "gcp-devops-project-stage"
  machine_type = "e2-standard-2"

  # Enable spot instances for significant cost savings in the stage environment
  spot_nodes          = true
  deletion_protection = false

  # Pass the network outputs from the network module to the GKE module
  vpc_self_link    = module.network.vpc_self_link
  subnet_self_link = module.network.private_subnet_self_link
}