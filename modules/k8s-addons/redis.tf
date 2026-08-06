resource "google_project_service" "redis_api" {
  project = var.project_id
  service = "redis.googleapis.com"

  disable_on_destroy = false
}

# Managed Redis instance via Google Cloud Memorystore.
# NOTE: this is a plain GCP resource, not a Kubernetes/Helm resource —
# architecturally it would fit more naturally next to the network module
# (infra layer), it's kept here for now for simplicity.
resource "google_redis_instance" "cache" {
  count = var.enable_redis ? 1 : 0

  name           = "${var.env}-redis-cache"
  tier           = var.redis_tier
  memory_size_gb = var.redis_memory_size_gb
  region         = var.region
  project        = var.project_id

  redis_version       = "REDIS_7_0"
  authorized_network  = var.vpc_id
  connect_mode        = "PRIVATE_SERVICE_ACCESS"

  labels = {
    env = var.env
  }

  depends_on = [google_project_service.redis_api]
}