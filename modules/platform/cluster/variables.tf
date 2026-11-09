variable "name" {
  description = "A name for the platform"
  type        = string
  nullable    = false
}

variable "iam_instance_profile_arn" {
  description = "An IAM Instance Profile ARN for the launch template"
  type        = string
  nullable    = false
}

variable "svc_disc_arch" {
  default     = ""
  description = "The architecture implemented for service discovery. Only 'alb' and 'apigw' are accepted"
  type        = string
}

variable "security_group_ids" {
  default     = []
  description = "The security group ID list for compute resources"
  nullable    = false
  type        = list(string)
}

variable "compute" {
  description = "Provisions a launch template for EC2 instances"
  nullable    = false

  type = object({
    enable        = optional(bool, false)
    image_id      = string
    instance_type = string
  })
}

variable "asg" {
  description = "The autoscaling groups to provision"
  nullable    = false

  type = object({
    subnet_ids = optional(list(string), [])
    min        = optional(number, 1)
    max        = optional(number, 1)
    desired    = optional(number, 1)
  })
}

variable "alb_target_groups" {
  default     = []
  description = "AWS ALB target group ARNs. Only applicable if svc_disc_arch is alb"
  nullable    = false
  type        = list(string)
}
