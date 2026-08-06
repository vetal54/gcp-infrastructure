output "cluster_name" {
  value       = "gcp-devops-project-stage"
  description = "The name of the GKE cluster for the apps layer."
}

output "cluster_location" {
  value       = "europe-west3-a"
  description = "The Google Cloud zone where the GKE cluster is deployed."
}

output "vpc_id" {
  description = "The ID of the VPC network"
  value       = module.network.vpc_id
}