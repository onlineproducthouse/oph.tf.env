variable "name" {
  description = "A name for the space"
  nullable    = false
  type        = string
}

variable "cw_logs" {
  description = "Cloud watch logging configuration"
  default     = null

  type = object({
    name              = string
    retention_in_days = optional(number, 1)
  })
}

variable "content" {
  default     = null
  description = "Arguments for the content module"

  type = object({
    cors_rules = optional(list(object({
      id              = string
      allowed_headers = list(string)
      allowed_methods = list(string)
      allowed_origins = list(string)
      expose_headers  = list(string)
      max_age_seconds = number
    })), [])
  })
}

variable "cluster" {
  description = "Arguments for the cluster module"
  default     = []

  type = list(object({
    name               = string
    svc_disc_arch      = optional(string, "")
    security_group_ids = optional(list(string), [])
    alb_target_groups  = optional(list(string), [])

    instance = object({
      enable   = optional(bool, false)
      image_id = string
      type     = string
    })

    asg = object({
      subnet_ids = optional(list(string), [])
      min        = optional(number, 1)
      max        = optional(number, 1)
      desired    = optional(number, 1)
    })
  }))
}
