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

variable "service_discovery" {
  default     = null
  description = "Arguments for the service discovery module"
  nullable    = true

  type = object({
    name   = string
    enable = optional(bool, false)
    arch   = optional(string, "")

    albs = optional(list(object({
      name = string
    })), [])

    sg_rules = optional(list(object({
      type        = string
      protocol    = string
      cidr_blocks = list(string)
      port        = number
    })), [])

    target_groups = optional(list(object({
      name              = string
      domain_name       = string
      zone_id           = string
      alb_name          = string
      port              = number
      health_check_path = string
      acm_cert_arn      = string
    })), [])

    domains = optional(list(object({
      name         = string
      domain_name  = string
      zone_id      = string
      acm_cert_arn = string
    })), [])
  })
}
