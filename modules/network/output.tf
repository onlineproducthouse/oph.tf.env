output "vpc_id" {
  description = "VPC ID"
  value       = local.vpc_id
}

output "subnets" {
  description = "Public and private AWS Subnets"
  value       = length(module.subnets) > 0 ? module.subnets[0].subnets : null
}

output "svc_disc" {
  description = "Public and private AWS Subnets"
  value       = length(module.svc_disc) > 0 ? module.svc_disc[0].svc_disc : null
}
