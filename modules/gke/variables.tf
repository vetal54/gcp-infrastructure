variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "location" {
  description = "Zone (for stage) or Region (for prod) of the cluster"
  type        = string
}

variable "cluster_name" {
  description = "The name of the GKE cluster"
  type        = string
}

variable "vpc_self_link" {
  description = "The VPC network self-link"
  type        = string
}

variable "subnet_self_link" {
  description = "The Subnetwork self-link"
  type        = string
}

variable "machine_type" {
  description = "The machine type for the nodes"
  type        = string
  default     = "e2-standard-2"
}

variable "spot_nodes" {
  description = "Enable Spot instances for cost savings"
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Whether or not to allow Terraform to destroy the cluster"
  type        = bool
  default     = false
}