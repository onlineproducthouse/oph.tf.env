terraform {
  required_version = ">= 1.16.4"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.67.0"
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

module "platforms" {
  source = "./modules/platform"

  for_each = {
    for _, v in var.platforms : v.name => v
  }

  name    = each.value.name
  content = each.value.content
  cw_logs = each.value.cw_logs

  cluster = [for comp in each.value.cluster : {
    name      = comp.name
    instances = comp.instances

    svc_disc_arch      = module.networks[comp.network].svc_disc == null ? "" : module.networks[comp.network].svc_disc.arch
    security_group_ids = module.networks[comp.network].svc_disc == null ? null : [module.networks[comp.network].svc_disc.security_group_id]
    alb_target_groups  = module.networks[comp.network].svc_disc == null || module.networks[comp.network].svc_disc.arch != "alb" ? null : [for _, tg in module.networks[comp.network].svc_disc.entry[comp.svc_disc].target_groups : tg.arn if module.networks[comp.network].svc_disc.arch != "alb"]

    asg = {
      subnet_ids = module.networks[comp.network].subnets[comp.asg.subnet_type].ids
      min        = comp.asg.min
      max        = comp.asg.max
      desired    = comp.asg.desired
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

  task_role_arn = module.platforms[each.value.platform].roles != null ? module.platforms[each.value.platform].roles.task.arn : null
  exec_role_arn = module.platforms[each.value.platform].roles != null ? module.platforms[each.value.platform].roles.execution.arn : null
  svc_role_arn  = module.platforms[each.value.platform].roles != null ? module.platforms[each.value.platform].roles.service.arn : null

  image  = each.value.image
  cpu    = each.value.cpu
  memory = each.value.memory
  port   = each.value.port

  asg_name   = module.platforms[each.value.platform].cluster[each.value.cluster].asg_name
  cluster_id = module.platforms[each.value.platform].cluster[each.value.cluster].ecs_cluster.id

  ecs_svc_desired_tasks_count = each.value.ecs_svc_desired_tasks_count
  ecs_svc_min_health_perc     = each.value.ecs_svc_min_health_perc
  ecs_svc_max_health_perc     = each.value.ecs_svc_max_health_perc

  alb_target_group_arn           = module.networks[each.value.network].svc_disc != null && module.networks[each.value.network].svc_disc.arch == "alb" ? module.networks[each.value.network].svc_disc.entry[each.value.svc_disc_name].target_groups[each.value.alb_target_group_name].arn : ""
  cloud_map_svc_disc_http_ns_arn = module.networks[each.value.network].svc_disc != null && module.networks[each.value.network].svc_disc.arch == "apigw" ? module.networks[each.value.network].svc_disc.entry[each.value.svc_disc_name].cloud_map_svc_disc_http_ns_arn : ""

  cw_logs = {
    name          = module.platforms[each.value.platform].cw_logs.group_name
    stream_prefix = each.value.cw_logs_stream_prefix
  }
}
