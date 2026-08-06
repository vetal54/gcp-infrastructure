output "redis_host" {
  description = "Private IP address of the Memorystore Redis instance"
  value       = var.enable_redis ? google_redis_instance.cache[0].host : null
}

output "redis_port" {
  description = "Port of the Memorystore Redis instance"
  value       = var.enable_redis ? google_redis_instance.cache[0].port : null
}