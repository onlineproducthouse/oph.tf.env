variable "vpc_id" {
  default     = ""
  description = "The VPC where the network will be provisioned. Leave empty if you want a VPC created"
  nullable    = false
  type        = string
}

variable "vpc_cidr_block" {
  default     = ""
  description = "If you want a VPC created, this is the CIDR block to set for the VPC"
  nullable    = false
  type        = string
}

variable "subnets" {
  default     = null
  description = "Arguments for the subnets module"
  nullable    = true

  type = object({
    enable            = optional(bool, false)
    availability_zone = list(string)

    items = list(object({
      is_private  = optional(bool, false)
      cidr_blocks = list(string)
    }))
  })
}

variable "alb_sg_rule" {
  description = "A list of AWS security group rules to create for the security group created"
  nullable    = false

  type = list(object({
    name        = string
    type        = string
    protocol    = string
    cidr_blocks = list(string)
    port        = number
  }))
}

variable "alb_target_groups" {
  type = list(object({
    id                    = string
    name                  = string
    domain_name           = string
    port                  = number
    acm_certificate_arn   = string
    alb_health_check_path = string
  }))
}
