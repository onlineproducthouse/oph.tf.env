variable "vpc_cidr_block" {
  description = "If you want a VPC created, this is the CIDR block to set for the VPC"
  default     = null
  type        = string
}

variable "vpc_id" {
  description = "The VPC where the network will be provisioned. Leave empty if you want a VPC created"
  default     = null
  type        = string
}

variable "subnets" {
  description = "Arguments for the subnets module"
  default     = null

  type = object({
    enable            = optional(bool, false)
    availability_zone = optional(list(string), [])

    items = optional(list(object({
      is_private  = optional(bool, false)
      cidr_blocks = list(string)
    })), [])
  })
}

variable "service_discovery" {
  description = "Arguments for the service discovery module"
  default     = null

  type = object({
    name   = string
    enable = optional(bool, false)
    arch   = optional(string, "")

    albs = optional(list(object({ name = string })), [])

    domains = optional(list(object({
      name         = optional(string)
      alb_name     = optional(string)
      domain_name  = optional(string)
      zone_id      = optional(string)
      acm_cert_arn = optional(string)
    })), [])

    sg_rules = optional(
      object({
        svc_disc = list(object({
          type        = string
          protocol    = string
          cidr_blocks = list(string)
          port        = number
        }))

        container = list(object({
          type        = string
          protocol    = string
          cidr_blocks = list(string)
          port        = number
        }))
      }),
      {
        svc_disc  = []
        container = []
      }
    )

    target_groups = optional(list(object({
      name              = string
      alb_name          = string
      port              = number
      health_check_path = string
    })), [])

    listeners = optional(list(object({
      name         = string
      alb_name     = string
      protocol     = optional(string)
      port         = optional(number)
      acm_cert_arn = optional(string)

      redirect = optional(object({
        port        = optional(number)
        protocol    = optional(string)
        status_code = optional(string)
      }))
    })), [])

    listener_rules = optional(list(object({
      name          = string
      type          = string // supported type: forward, redirect
      alb_name      = string
      listener_name = string
      domain_name   = string
      zone_id       = string

      forward = optional(object({ target_group_name = string }))

      redirect = optional(object({
        port        = optional(number)
        protocol    = optional(string)
        status_code = optional(string)
      }))
    })), [])
  })
}
