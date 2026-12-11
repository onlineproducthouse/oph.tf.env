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

    domains = optional(list(object({
      name         = optional(string)
      alb_name     = optional(string)
      domain_name  = optional(string)
      zone_id      = optional(string)
      acm_cert_arn = optional(string)
    })), [])

    sg_rules = optional(object({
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
      }), {
      svc_disc  = []
      container = []
    })

    albs = optional(list(object({
      name = string
    })), [])

    target_groups = optional(list(object({
      name              = string
      alb_name          = string
      port              = number
      health_check_path = string
    })), [])

    listeners = optional(list(object({
      name         = string
      alb_name     = string
      protocol     = optional(string, "HTTP")
      port         = optional(number, "80")
      acm_cert_arn = optional(string, "")

      redirect = optional(object({
        port        = optional(number, 443)
        protocol    = optional(string, "HTTPS")
        status_code = optional(string, "HTTP_301")
      }))
    })), [])

    listener_rules = optional(list(object({
      name          = string
      type          = string // supported type: forward, redirect
      alb_name      = string
      listener_name = string
      domain_name   = string
      zone_id       = string

      forward = optional(object({
        target_group_name = string
      }))

      redirect = optional(object({
        port        = optional(number, 443)
        protocol    = optional(string, "HTTPS")
        status_code = optional(string, "HTTP_301")
      }))
    })), [])
  })
}
