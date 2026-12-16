output "svc_disc" {
  value = {
    enabled = var.enable
    arch    = var.arch
    entry   = try(local.svc_disc[var.arch], null)

    security_group_id = {
      svc_disc  = aws_security_group.svc_disc.id
      container = aws_security_group.container.id
    }
  }
}

locals {
  svc_disc = {
    apigw = local.create_apigw ? {
      for _, v in var.domains : v.name => {
        dns_name = aws_apigatewayv2_domain_name.apigw[v.name].domain_name_configuration[0].target_domain_name
        zone_id  = aws_apigatewayv2_domain_name.apigw[v.name].domain_name_configuration[0].hosted_zone_id

        cloud_map_svc_disc_http_ns_arn = aws_service_discovery_http_namespace.svc_disc_http_ns[v.name].arn
      } if local.create_apigw
    } : null

    alb = local.create_alb ? {
      for _, v in var.albs : v.name => {
        arn      = aws_lb.alb[v.name].arn
        dns_name = aws_lb.alb[v.name].dns_name
        zone_id  = aws_lb.alb[v.name].zone_id

        target_groups = {
          for v in var.target_groups : v.name => {
            arn  = aws_lb_target_group.tg[v.name].arn
            name = aws_lb_target_group.tg[v.name].name
          }
        }
      } if local.create_alb
    } : null
  }
}
