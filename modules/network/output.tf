output "vpc_id" {
  description = "VPC ID"
  value       = local.vpc_id
}

output "subnets" {
  description = "Public and private AWS Subnets"
  value       = length(module.subnets) > 0 ? module.subnets[0].subnets : null
}

output "alb_hosted_zone_id" {
  description = "Canonical hosted zone ID of the load balancer"
  value       = local.switchboard.alb ? aws_lb.alb[0].zone_id : ""
}

output "alb_security_group_id" {
  description = "Network, ALB based, security group"
  value       = aws_security_group.alb.id
}

output "alb_target_groups" {
  value = {
    for v in var.alb_target_groups : v.id => {
      arn  = aws_lb_target_group.alb_tg[v.id].arn
      name = aws_lb_target_group.alb_tg[v.id].name
    }
  }
}

# output "eip_id" {
#   description = "List of AWS Elastic IP IDs"
#   value       = aws_eip.eip.*.id
# }

# output "subnet_public_id" {
#   description = "List of public AWS Subnet IDs"
#   value       = aws_subnet.subnet_public.*.id
# }
