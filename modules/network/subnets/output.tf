output "subnets" {
  description = "Public and private AWS Subnets"

  value = {
    public = {
      ids        = length(local.subnet_cidr_blocks.public) == 0 ? [] : aws_subnet.public.*.id
      cidr_block = length(local.subnet_cidr_blocks.public) == 0 ? [] : aws_subnet.public.*.cidr_block
    }

    private = {
      ids        = length(local.subnet_cidr_blocks.private) == 0 ? [] : aws_subnet.private.*.id
      cidr_block = length(local.subnet_cidr_blocks.private) == 0 ? [] : aws_subnet.private.*.cidr_block
    }
  }
}
