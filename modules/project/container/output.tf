output "service_name" {
  value = length(aws_ecs_service.service) > 0 ? aws_ecs_service.service[0].name : ""
}

output "port" {
  value = local.is_web ? var.port : 8000
}

output "task_family" {
  value = var.name
}

output "cpu" {
  value = var.cpu
}

output "memory" {
  value = var.memory
}
