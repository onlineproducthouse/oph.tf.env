output "roles" {
  value = length(var.cluster) > 0 ? module.roles[0].roles : null
}

output "cluster" {
  value = length(var.cluster) > 0 ? module.cluster : null
}

output "content" {
  value = var.content != null ? module.content[0] : null
}

output "cw_logs" {
  value = var.cw_logs != null ? module.logging[0] : null
}
