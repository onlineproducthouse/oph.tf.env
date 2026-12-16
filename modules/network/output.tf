output "vpc_id" {
  description = "VPC ID"
  value       = local.vpc_id
}

output "subnets" {
  description = "Public and private AWS Subnets"
  value       = local.has_subnets ? module.subnets[0].subnets : null
}

output "svc_disc" {
  description = "Public and private AWS Subnets"
  value       = local.has_service_discovery ? module.svc_disc[0].svc_disc : null
}
