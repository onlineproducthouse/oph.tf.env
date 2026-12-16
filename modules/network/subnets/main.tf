locals {
  subnet_cidr_blocks = {
    private = flatten([for v in var.subnets : v.cidr_blocks if v.is_private])
    public  = flatten([for v in var.subnets : v.cidr_blocks if !v.is_private])
  }
}

#region fixed
resource "aws_internet_gateway" "igw" {
  vpc_id = var.vpc_id
}

resource "aws_subnet" "private" {
  count = length(local.subnet_cidr_blocks.private)

  vpc_id            = var.vpc_id
  availability_zone = element(var.availability_zone, count.index)
  cidr_block        = element(local.subnet_cidr_blocks.private, count.index)
}

resource "aws_subnet" "public" {
  count = length(local.subnet_cidr_blocks.public)

  vpc_id            = var.vpc_id
  availability_zone = element(var.availability_zone, count.index)
  cidr_block        = element(local.subnet_cidr_blocks.public, count.index)
}

resource "aws_route_table" "private" {
  count  = length(aws_subnet.private)
  vpc_id = var.vpc_id
}

resource "aws_route_table" "public" {
  count  = length(aws_subnet.public)
  vpc_id = var.vpc_id
}

resource "aws_route_table_association" "private" {
  count = length(aws_subnet.private)

  subnet_id      = element(aws_subnet.private.*.id, count.index)
  route_table_id = element(aws_route_table.private.*.id, count.index)
}

resource "aws_route_table_association" "public" {
  count = length(aws_subnet.public)

  subnet_id      = element(aws_subnet.public.*.id, count.index)
  route_table_id = element(aws_route_table.public.*.id, count.index)
}

resource "aws_route" "private" {
  count = length(aws_nat_gateway.nat)

  route_table_id         = element(aws_route_table.private.*.id, count.index)
  nat_gateway_id         = element(aws_nat_gateway.nat.*.id, count.index)
  destination_cidr_block = "0.0.0.0/0"
}

resource "aws_route" "public" {
  count = length(aws_route_table.public)

  route_table_id         = element(aws_route_table.public.*.id, count.index)
  gateway_id             = aws_internet_gateway.igw.id
  destination_cidr_block = "0.0.0.0/0"
}
#endregion

#region enabled
resource "aws_eip" "eip" {
  count  = var.enable && length(aws_subnet.private) > 0 ? length(local.subnet_cidr_blocks.public) : 0
  domain = "vpc"
}

resource "aws_nat_gateway" "nat" {
  count = var.enable && length(aws_subnet.private) > 0 ? length(aws_subnet.public.*.id) : 0

  allocation_id = element(aws_eip.eip.*.id, count.index)
  subnet_id     = element(aws_subnet.public.*.id, count.index)
}
#endregion
