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
  default     = []
  description = "A list of security group rules for service discovery security group"
  nullable    = false

  type = list(object({
    type        = string
    protocol    = string
    cidr_blocks = list(string)
    port        = number
  }))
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
    domain_name       = string
    zone_id           = string
    alb_name          = string
    port              = number
    health_check_path = string
    acm_cert_arn      = string
  }))
}

variable "domains" {
  default     = []
  description = "A list of domain name for the implementation. Only applicable when 'arch' is set to 'apigw'"
  nullable    = false

  type = list(object({
    name         = string
    domain_name  = string
    zone_id      = string
    acm_cert_arn = string
  }))
}
