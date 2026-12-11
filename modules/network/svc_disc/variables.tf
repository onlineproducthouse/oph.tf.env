variable "name" {
  description = "Unique name for this service discovery implementation"
  nullable    = false
  type        = string
}

variable "arch" {
  default     = ""
  description = "The architecture you want to implement, leave empty if you do not need this. Only 'alb' and 'apigw' are accepted"
  nullable    = false
  type        = string
}

variable "vpc_id" {
  description = "The VPC where the subnets are created"
  nullable    = false
  type        = string
}

variable "sg_rules" {
  description = "An object with a list of security group rules for service discovery and container instances"
  nullable    = true

  default = {
    svc_disc  = []
    container = []
  }

  type = object({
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
  })
}

variable "subnet_ids" {
  default     = []
  description = "A list of subnet IDs of where the resources will be provisioned for the architecture used"
  nullable    = false
  type        = list(string)
}

variable "enable" {
  default     = false
  description = "Controls the discoverability of the target, whether or not it is reachable"
  nullable    = false
  type        = bool
}

variable "albs" {
  default     = []
  description = "List of ALBs to provision"
  nullable    = false

  type = list(object({
    name = string
  }))
}

variable "target_groups" {
  default     = []
  description = "A list of ALB target groups. Only applicable when 'arch' is set to 'alb'"
  nullable    = false

  type = list(object({
    name              = string
    alb_name          = string
    port              = number
    health_check_path = string
  }))
}

variable "listeners" {
  default     = []
  description = "A list of ALB listeners. Only applicable when 'arch' is set to 'alb'"
  nullable    = false

  type = list(object({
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
  }))
}

variable "listener_rules" {
  default     = []
  description = "A list of ALB listener rules. Only applicable when 'arch' is set to 'alb'"
  nullable    = false

  type = list(object({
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
  }))
}

variable "domains" {
  default     = []
  description = "A list of domain name for the implementation. Only applicable when 'arch' is set to 'apigw'"
  nullable    = false

  type = list(object({
    name         = optional(string)
    alb_name     = optional(string)
    domain_name  = optional(string)
    zone_id      = optional(string)
    acm_cert_arn = optional(string)
  }))
}
