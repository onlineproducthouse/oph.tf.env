locals {
  create_alb = var.arch == "alb" && var.enable
  albs       = { for _, v in var.albs : v.name => _ if local.create_alb }

  create_apigw = var.arch == "apigw" && var.enable
  domains      = { for _, v in var.domains : v.name => { acm_cert_arn = v.acm_cert_arn, domain_name = v.domain_name } if local.create_apigw }

  dns_domains = flatten(values({ for _, v in var.domains : v.name => {
    name                  = v.name
    root_domain           = v.domain_name
    root_domain_zone_id   = v.zone_id
    target_domain         = var.arch == "alb" ? aws_lb.alb[v.alb_name].dns_name : aws_apigatewayv2_domain_name.apigw[v.name].domain_name_configuration[0].target_domain_name
    target_domain_zone_id = var.arch == "alb" ? aws_lb.alb[v.alb_name].zone_id : aws_apigatewayv2_domain_name.apigw[v.name].domain_name_configuration[0].hosted_zone_id
  } if local.create_apigw || local.create_alb }))
}

resource "aws_security_group" "svc_disc" {
  name   = "${var.name}-svc-disc"
  vpc_id = var.vpc_id

  lifecycle {
    create_before_destroy = false
  }
}

resource "aws_security_group" "container" {
  name   = "${var.name}-container"
  vpc_id = var.vpc_id

  lifecycle {
    create_before_destroy = false
  }
}

resource "aws_security_group_rule" "svc_disc" {
  count = length(var.sg_rules.svc_disc)

  security_group_id        = aws_security_group.svc_disc.id
  type                     = var.sg_rules.svc_disc[count.index].type
  protocol                 = var.sg_rules.svc_disc[count.index].protocol
  cidr_blocks              = try(var.sg_rules.svc_disc[count.index].type, "") == "ingress" ? var.sg_rules.svc_disc[count.index].cidr_blocks : null
  from_port                = var.sg_rules.svc_disc[count.index].port
  to_port                  = var.sg_rules.svc_disc[count.index].port
  source_security_group_id = try(var.sg_rules.svc_disc[count.index].type, "") == "egress" ? aws_security_group.container.id : null
}

resource "aws_security_group_rule" "container" {
  count = length(var.sg_rules.container)

  security_group_id        = aws_security_group.container.id
  type                     = var.sg_rules.container[count.index].type
  protocol                 = var.sg_rules.container[count.index].protocol
  cidr_blocks              = try(var.sg_rules.container[count.index].type, "") == "egress" ? var.sg_rules.container[count.index].cidr_blocks : null
  from_port                = var.sg_rules.container[count.index].port
  to_port                  = var.sg_rules.container[count.index].port
  source_security_group_id = try(var.sg_rules.container[count.index].type, "") == "ingress" ? aws_security_group.svc_disc.id : null
}

# resource "aws_vpc_security_group_ingress_rule" "self" {
#   count = length(var.sg_rules.container)

#   security_group_id            = aws_security_group.container.id
#   referenced_security_group_id = aws_security_group.container.id

#   ip_protocol = var.sg_rules.container[count.index].protocol
#   from_port   = var.sg_rules.container[count.index].port
#   to_port     = var.sg_rules.container[count.index].port
# }

#region ALB
resource "aws_lb" "alb" {
  for_each           = local.albs
  name               = each.key
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.svc_disc.id]
  subnets            = var.subnet_ids
}

resource "aws_lb_target_group" "tg" {
  for_each = {
    for v in var.target_groups : v.name => {
      name              = v.name
      port              = v.port
      health_check_path = v.health_check_path
    } if local.create_alb
  }

  name        = each.key
  vpc_id      = var.vpc_id
  protocol    = "HTTP"
  target_type = "instance"
  port        = each.value.port

  health_check {
    enabled = true

    interval            = 60
    timeout             = 5
    matcher             = 200
    healthy_threshold   = 3
    unhealthy_threshold = 5

    protocol = "HTTP"
    path     = each.value.health_check_path
  }
}

resource "aws_lb_listener" "listener" {
  for_each = {
    for v in var.listeners : v.name => {
      alb_name     = v.alb_name
      protocol     = v.protocol
      port         = v.port
      acm_cert_arn = v.acm_cert_arn
      redirect     = v.redirect
    } if local.create_alb
  }

  load_balancer_arn = aws_lb.alb[each.value.alb_name].arn
  protocol          = upper(each.value.protocol)
  port              = each.value.port

  ssl_policy      = upper(each.value.protocol) == "HTTPS" ? "ELBSecurityPolicy-2016-08" : null
  certificate_arn = each.value.acm_cert_arn

  default_action {
    type = upper(each.value.protocol) == "HTTPS" ? "fixed-response" : "redirect"

    dynamic "fixed_response" {
      for_each = upper(each.value.protocol) == "HTTPS" ? ["This is a hack"] : []

      content {
        content_type = "text/plain"
        message_body = "Not found"
        status_code  = "404"
      }
    }

    dynamic "redirect" {
      for_each = upper(each.value.protocol) != "HTTPS" ? ["This is a hack"] : []

      content {
        port        = each.value.redirect.port
        protocol    = each.value.redirect.protocol
        status_code = each.value.redirect.status_code
      }
    }
  }
}

resource "aws_lb_listener_rule" "rule" {
  for_each = {
    for v in var.listener_rules : v.name => {
      type              = v.type
      listener_name     = v.listener_name
      domain_name       = v.domain_name
      target_group_name = v.forward.target_group_name
      redirect          = v.redirect
    } if local.create_alb
  }

  listener_arn = aws_lb_listener.listener[each.value.listener_name].arn

  dynamic "action" {
    for_each = each.value.type == "forward" ? ["This is a hack"] : []

    content {
      type             = each.value.type
      target_group_arn = each.value.type == "forward" && each.value.target_group_name != "" ? aws_lb_target_group.tg[each.value.target_group_name].arn : null
    }
  }

  dynamic "action" {
    for_each = each.value.type == "redirect" ? ["This is a hack"] : []

    content {
      type = each.value.type

      redirect {
        port        = each.value.redirect.port
        protocol    = each.value.redirect.protocol
        status_code = each.value.redirect.status_code
      }
    }
  }

  condition {
    host_header {
      values = [each.value.domain_name]
    }
  }
}
#endregion

#region APIGW
resource "aws_apigatewayv2_api" "apigw" {
  for_each      = local.domains
  name          = each.value.domain_name
  protocol_type = "HTTP"
}

resource "aws_apigatewayv2_stage" "apigw" {
  for_each = local.domains
  name     = each.value.domain_name
  api_id   = aws_apigatewayv2_api.apigw[each.key].id
}

resource "aws_apigatewayv2_vpc_link" "apigw" {
  count = local.create_apigw ? 1 : 0

  name               = "${var.name}-apigw-vpc-link"
  subnet_ids         = var.subnet_ids
  security_group_ids = [aws_security_group.svc_disc.id]
}

resource "aws_apigatewayv2_domain_name" "apigw" {
  for_each    = local.domains
  domain_name = each.value.domain_name

  domain_name_configuration {
    certificate_arn = each.value.acm_cert_arn
    endpoint_type   = "REGIONAL"
    security_policy = "TLS_1_2"
  }
}

resource "aws_apigatewayv2_api_mapping" "apigw" {
  for_each    = local.domains
  api_id      = aws_apigatewayv2_api.apigw[each.key].id
  stage       = aws_apigatewayv2_stage.apigw[each.key].id
  domain_name = aws_apigatewayv2_domain_name.apigw[each.key].id
}

resource "aws_apigatewayv2_route" "apigw" {
  for_each  = local.domains
  api_id    = aws_apigatewayv2_api.apigw[each.key].id
  route_key = "$default"
}

resource "aws_service_discovery_http_namespace" "svc_disc_http_ns" {
  for_each = local.domains
  name     = aws_apigatewayv2_api.apigw[each.key].id
}

resource "aws_apigatewayv2_integration" "apigw" {
  for_each = local.domains
  api_id   = aws_apigatewayv2_api.apigw[each.key].id

  integration_type   = "HTTP_PROXY"
  integration_uri    = aws_service_discovery_http_namespace.svc_disc_http_ns[each.key].arn
  integration_method = "ANY"

  connection_type = "VPC_LINK"
  connection_id   = aws_apigatewayv2_vpc_link.apigw[0].id
}
#endregion

resource "aws_route53_record" "alias" {
  for_each = { for _, v in tolist(local.dns_domains) : v.name => v }

  name    = each.value.root_domain
  zone_id = each.value.root_domain_zone_id
  type    = "A"

  alias {
    name                   = each.value.target_domain
    zone_id                = each.value.target_domain_zone_id
    evaluate_target_health = var.arch == "alb"
  }
}
