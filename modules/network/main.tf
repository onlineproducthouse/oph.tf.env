locals {
  vpc_id                = try(var.vpc_cidr_block, null) != null ? aws_vpc.vpc[0].id : var.vpc_id
  has_subnets           = try(var.subnets, null) != null
  has_service_discovery = try(var.service_discovery, null) != null
}

resource "aws_vpc" "vpc" {
  count                = try(var.vpc_cidr_block, null) != null ? 1 : 0
  cidr_block           = var.vpc_cidr_block
  enable_dns_hostnames = true
}

module "subnets" {
  source = "./subnets"
  count  = local.has_subnets ? 1 : 0

  vpc_id            = local.vpc_id
  enable            = var.subnets.enable
  availability_zone = var.subnets.availability_zone
  subnets           = var.subnets.items
}

module "svc_disc" {
  source     = "./svc_disc"
  count      = local.has_subnets && local.has_service_discovery ? 1 : 0
  depends_on = [module.subnets]

  vpc_id         = local.vpc_id
  subnet_ids     = local.has_subnets ? module.subnets[0].subnets.public.ids : null
  name           = var.service_discovery.name
  enable         = var.service_discovery.enable
  arch           = var.service_discovery.arch
  sg_rules       = var.service_discovery.sg_rules
  albs           = var.service_discovery.albs
  target_groups  = var.service_discovery.target_groups
  listeners      = var.service_discovery.listeners
  listener_rules = var.service_discovery.listener_rules
  domains        = var.service_discovery.domains
}
