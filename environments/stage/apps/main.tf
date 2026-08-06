module "k8s_addons" {
  source = "../../../modules/k8s-addons"

  project_id             = "redis-monitoring-service"
  region                 = "europe-west3"
  env                    = "stage"
  acme_email             = var.acme_email
  grafana_admin_password = var.grafana_admin_password
  vpc_id                 = data.terraform_remote_state.infra.outputs.vpc_id

  providers = {
    kubectl = kubectl
  }
}

variable "acme_email" {
  description = "Email address used for Let's Encrypt notifications"
  type        = string
}

variable "grafana_admin_password" {
  description = "Admin password for Grafana"
  type        = string
  sensitive   = true
}