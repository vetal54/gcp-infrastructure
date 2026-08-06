output "redis_host" {
  description = "Private IP address of the Memorystore Redis instance"
  value       = module.k8s_addons.redis_host
}

output "redis_port" {
  description = "Port of the Memorystore Redis instance"
  value       = module.k8s_addons.redis_port
}