resource "aws_ecs_service" "service" {
  count = var.asg_name == "" ? 0 : 1

  name                    = var.name
  cluster                 = var.cluster_id
  scheduling_strategy     = "REPLICA"
  enable_ecs_managed_tags = true
  force_new_deployment    = true

  task_definition                    = aws_ecs_task_definition.task.arn
  desired_count                      = var.ecs_svc_desired_tasks_count
  deployment_minimum_healthy_percent = var.ecs_svc_min_health_perc
  deployment_maximum_percent         = var.ecs_svc_max_health_perc

  lifecycle {
    ignore_changes = [task_definition]
  }

  ordered_placement_strategy {
    type  = "binpack"
    field = "cpu"
  }

  capacity_provider_strategy {
    capacity_provider = var.asg_name
    weight            = 1
    base              = 1
  }

  dynamic "load_balancer" {
    for_each = local.is_web && var.svc_disc_arch == "alb" ? ["This is a hack"] : []

    content {
      target_group_arn = var.alb_target_group_arn
      container_name   = var.name
      container_port   = var.port
    }
  }

  dynamic "service_connect_configuration" {
    for_each = local.is_web && var.svc_disc_arch == "apigw" ? ["Is there a better way to conditionally create these?"] : []

    content {
      enabled   = true
      namespace = var.cloud_map_svc_disc_http_ns_arn

      service {
        port_name      = "http"
        discovery_name = var.domain_name

        client_alias {
          dns_name = var.domain_name
          port     = var.port
        }
      }

      log_configuration {
        log_driver = "awslogs"

        options = {
          "awslogs-group"         = var.cw_logs.name
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "service-connect"
        }
      }
    }
  }
}

resource "aws_ecs_task_definition" "task" {
  family                   = var.name
  task_role_arn            = var.task_role_arn
  execution_role_arn       = var.exec_role_arn
  network_mode             = "host"
  requires_compatibilities = ["EC2"]
  cpu                      = var.cpu
  memory                   = var.memory
  container_definitions    = jsonencode(local.container_definitions)
}

resource "aws_cloudwatch_log_stream" "logging" {
  name           = var.cw_logs.stream_prefix
  log_group_name = var.cw_logs.name
}

locals {
  is_web = var.proc_type == "web"

  container_definitions = [
    {
      "name" : "${var.name}",
      "image" : "${var.image}",
      "cpu" : var.cpu,
      "memory" : var.memory,
      "essential" : true,
      "portMappings" : local.port_mappings,
      "logConfiguration" : local.log_cfg,
      "environment" : local.env
    }
  ]

  port_mappings = !local.is_web ? [] : [
    {
      "name" : "${var.name}-port",
      "protocol" : "tcp",
      "containerPort" : "${var.port}",
      "hostPort" : "${var.port}"
    }
  ]

  log_cfg = {
    "logDriver" : "awslogs",
    "options" : {
      "awslogs-group" : "${var.cw_logs.name}",
      "awslogs-region" : "${var.region}",
      "awslogs-stream-prefix" : "${var.cw_logs.stream_prefix}"
    }
  }

  env = [
    {
      "name" : "COMINGSOON_FOR_PROJECT",
      "value" : "${var.name}"
    },
    {
      "name" : "COMINGSOON_PROTOCOL",
      "value" : "https"
    },
    {
      "name" : "COMINGSOON_HOST",
      "value" : local.is_web ? "${var.domain_name}" : "localhost"
    },
    {
      "name" : "COMINGSOON_PORT",
      "value" : local.is_web ? "${tostring(var.port)}" : "8000"
    },
  ]
}
