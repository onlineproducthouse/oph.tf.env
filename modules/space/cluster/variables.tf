variable "name" {
  description = "A name for the cluster"
  nullable    = false
  type        = string
}

variable "iam_instance_profile_arn" {
  description = "An IAM Instance Profile ARN for the launch template"
  nullable    = false
  type        = string
}

variable "svc_disc_arch" {
  description = "The architecture implemented for service discovery. Only 'alb' and 'apigw' are accepted"
  default     = ""
  nullable    = false
  type        = string
}

variable "security_group_ids" {
  default     = []
  description = "The security group ID list for compute resources"
  nullable    = false
  type        = list(string)
}

variable "alb_target_groups" {
  description = "AWS ALB target group ARNs. Only applicable if svc_disc_arch is alb"
  default     = []
  nullable    = false
  type        = list(string)
}

variable "instance" {
  description = "Provisions a launch template for EC2 instances"
  nullable    = false

  type = object({
    enable   = optional(bool, false)
    image_id = string
    type     = string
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
