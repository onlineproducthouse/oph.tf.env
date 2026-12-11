terraform {
  required_version = ">= 1.16.4"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.67.0"
    }

    time = {
      source  = "hashicorp/time"
      version = "~> 0.13"
    }
  }
}

module "networks" {
  source = "./modules/network"

  for_each = {
    for _, v in var.networks : v.name => v
  }

  vpc_id            = each.value.vpc_id
  vpc_cidr_block    = each.value.vpc_cidr_block
  subnets           = each.value.subnets
  service_discovery = each.value.service_discovery
}

module "spaces" {
  source = "./modules/space"

  for_each = {
    for _, v in var.spaces : v.name => v
  }

  name    = each.value.name
  content = each.value.content
  cw_logs = each.value.cw_logs

  cluster = [for item in each.value.cluster : {
    name     = item.name
    instance = item.instance

    svc_disc_arch      = module.networks[item.network].svc_disc == null ? "" : module.networks[item.network].svc_disc.arch
    security_group_ids = module.networks[item.network].svc_disc == null ? null : [module.networks[item.network].svc_disc.security_group_id.container]
    alb_target_groups  = module.networks[item.network].svc_disc == null || module.networks[item.network].svc_disc.arch != "alb" ? null : [for _, tg in module.networks[item.network].svc_disc.entry[item.svc_disc].target_groups : tg.arn]

    asg = {
      subnet_ids = module.networks[item.network].subnets[item.asg.subnet_type].ids
      min        = item.asg.min
      max        = item.asg.max
      desired    = item.asg.desired
    }
  }]
}

module "websites" {
  source = "./modules/project/website"

  for_each = {
    for _, v in var.websites : v.name => v
  }

  domain_name    = each.value.domain_name
  hosted_zone_id = each.value.hosted_zone_id
  acm_cert_arn   = each.value.acm_cert_arn
  index_page     = each.value.index_page
  error_page     = each.value.error_page
}

module "containers" {
  source = "./modules/project/container"

  for_each = {
    for _, v in var.containers : v.name => v
  }

  name        = each.key
  region      = var.region
  domain_name = each.value.domain_name

  proc_type = each.value.proc_type

  svc_disc_arch = module.networks[each.value.network].svc_disc == null ? null : module.networks[each.value.network].svc_disc.arch

  task_role_arn = module.spaces[each.value.space].roles != null ? module.spaces[each.value.space].roles.task.arn : null
  exec_role_arn = module.spaces[each.value.space].roles != null ? module.spaces[each.value.space].roles.execution.arn : null
  svc_role_arn  = module.spaces[each.value.space].roles != null ? module.spaces[each.value.space].roles.service.arn : null

  image  = each.value.image
  cpu    = each.value.cpu
  memory = each.value.memory
  port   = each.value.port

  asg_name   = module.spaces[each.value.space].cluster[each.value.cluster].asg_name
  cluster_id = module.spaces[each.value.space].cluster[each.value.cluster].ecs_cluster.id

  ecs_svc_desired_tasks_count = each.value.ecs_svc_desired_tasks_count
  ecs_svc_min_health_perc     = each.value.ecs_svc_min_health_perc
  ecs_svc_max_health_perc     = each.value.ecs_svc_max_health_perc

  alb_target_group_arn           = each.value.svc_disc_name != "" && module.networks[each.value.network].svc_disc != null && module.networks[each.value.network].svc_disc.arch == "alb" ? module.networks[each.value.network].svc_disc.entry[each.value.svc_disc_name].target_groups[each.value.alb_target_group_name].arn : ""
  cloud_map_svc_disc_http_ns_arn = each.value.svc_disc_name != "" && module.networks[each.value.network].svc_disc != null && module.networks[each.value.network].svc_disc.arch == "apigw" ? module.networks[each.value.network].svc_disc.entry[each.value.svc_disc_name].cloud_map_svc_disc_http_ns_arn : ""

  cw_logs = {
    name          = module.spaces[each.value.space].cw_logs.group_name
    stream_prefix = each.value.cw_logs_stream_prefix
  }
}

resource "aws_ssm_parameter" "parameters" {
  for_each = {
    for i, v in var.config.variables : "${v.key}_${i}" => v
  }

  type      = "SecureString"
  name      = "${each.value.path}/${each.value.key}"
  value     = each.value.value
  overwrite = true
}
