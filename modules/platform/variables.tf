variable "name" {
  description = "A name for the platform"
  type        = string
  nullable    = false
}

variable "content" {
  default     = null
  description = "Arguments for the content module"
  nullable    = true

  type = object({
    cors_rules = optional(list(object({
      id              = string
      allowed_headers = list(string)
      allowed_methods = list(string)
      allowed_origins = list(string)
      expose_headers  = list(string)
      max_age_seconds = number
    })), null)
  })
}

variable "cw_logs" {
  default     = null
  description = "Cloud watch logging configuration"
  nullable    = true

  type = object({
    name              = string
    retention_in_days = optional(number, 1)
  })
}

variable "cluster" {
  default     = []
  description = "Arguments for the cluster module"
  nullable    = true

  type = list(object({
    name               = string
    svc_disc_arch      = optional(string, "")
    security_group_ids = optional(list(string), [])
    alb_target_groups  = optional(list(string), [])

    instances = object({
      enable        = bool
      image_id      = string
      instance_type = string
    })

    asg = object({
      subnet_ids = optional(list(string), [])
      min        = optional(number, 1)
      max        = optional(number, 1)
      desired    = optional(number, 1)
    })
  }))
}
