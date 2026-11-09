module "roles" {
  source = "./roles"
  count  = length(var.cluster) > 0 ? 1 : 0
  name   = var.name
}

module "logging" {
  source            = "./logging"
  count             = var.cw_logs != null ? 1 : 0
  name              = var.cw_logs.name
  retention_in_days = var.cw_logs.retention_in_days
}

module "content" {
  source     = "./content"
  count      = var.content != null ? 1 : 0
  name       = var.name
  cors_rules = var.content.cors_rules
}

module "cluster" {
  source = "./cluster"

  for_each = {
    for _, v in var.cluster : v.name => v
  }

  name                     = each.key
  iam_instance_profile_arn = module.roles[0].roles.instance.profile_arn
  svc_disc_arch            = each.value.svc_disc_arch
  security_group_ids       = each.value.security_group_ids
  compute                  = each.value.instances
  asg                      = each.value.asg
  alb_target_groups        = each.value.alb_target_groups
}
