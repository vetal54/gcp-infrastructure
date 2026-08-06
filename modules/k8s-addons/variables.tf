variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "region" {
  description = "The GCP region"
  type        = string
}

variable "env" {
  description = "Environment name (stage, prod, etc.)"
  type        = string
}

variable "acme_email" {
  description = "Email address used for Let's Encrypt notifications (certificate expiry, etc.)"
  type        = string
}

variable "grafana_admin_password" {
  description = "Admin password for Grafana"
  type        = string
  sensitive   = true
}

variable "enable_ingress_nginx" {
  description = "Whether to deploy NGINX Ingress Controller"
  type        = bool
  default     = true
}

variable "enable_cert_manager" {
  description = "Whether to deploy cert-manager"
  type        = bool
  default     = true
}

variable "enable_argocd" {
  description = "Whether to deploy ArgoCD"
  type        = bool
  default     = true
}

variable "enable_monitoring" {
  description = "Whether to deploy kube-prometheus-stack (Prometheus + Grafana)"
  type        = bool
  default     = true
}

variable "enable_otel_collector" {
  description = "Whether to deploy OpenTelemetry Collector"
  type        = bool
  default     = true
}

variable "enable_redis" {
  description = "Whether to provision managed Redis (Memorystore)"
  type        = bool
  default     = true
}

variable "redis_memory_size_gb" {
  description = "Memory size for the Memorystore Redis instance, in GB"
  type        = number
  default     = 1
}

variable "redis_tier" {
  description = "Memorystore tier: BASIC (no HA, cheaper) or STANDARD_HA (with failover)"
  type        = string
  default     = "BASIC"
}

variable "enable_argo_rollouts" {
  description = "Whether to deploy Argo Rollouts controller"
  type        = bool
  default     = true
}

variable "vpc_id" {
  description = "VPC network ID where Redis should be attached (must have Private Services Access configured)"
  type        = string
}