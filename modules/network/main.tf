resource "aws_vpc" "vpc" {
  count                = var.vpc_id == "" ? 1 : 0
  cidr_block           = var.vpc_cidr_block
  enable_dns_hostnames = true
}

locals {
  vpc_id = var.vpc_id == "" ? aws_vpc.vpc[0].id : var.vpc_id
}

module "subnets" {
  source = "./subnets"
  count  = var.subnets != null ? 1 : 0

  vpc_id            = local.vpc_id
  enable            = var.subnets.enable
  availability_zone = var.subnets.availability_zone
  subnets           = var.subnets.items
}

}
