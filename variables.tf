variable "region" {
  type = string
}

variable "networks" {
  description = "Arguments for the network module"
  default     = []

  type = list(object({
    name           = string
    vpc_id         = optional(string, null)
    vpc_cidr_block = optional(string, null)

    subnets = optional(object({
      enable            = optional(bool, false)
      availability_zone = list(string)

      items = list(object({
        is_private  = optional(bool, false)
        cidr_blocks = list(string)
      }))
    }), null)

    service_discovery = optional(object({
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
          svc_disc = optional(list(object({
            type        = string
            protocol    = string
            cidr_blocks = list(string)
            port        = number
          })), [])

          container = optional(list(object({
            type        = string
            protocol    = string
            cidr_blocks = list(string)
            port        = number
          })), [])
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
        protocol     = optional(string, "HTTP")
        port         = optional(number, "80")
        acm_cert_arn = optional(string, "")

        redirect = optional(object({
          port        = optional(number, 443)
          protocol    = optional(string, "HTTPS")
          status_code = optional(string, "HTTP_301")
          }), {
          port        = 443
          protocol    = "HTTPS"
          status_code = "HTTP_301"
        })
      })), [])

      listener_rules = optional(list(object({
        name          = string
        type          = string // supported type: forward, redirect
        alb_name      = string
        listener_name = string
        domain_name   = string
        zone_id       = string

        forward = optional(
          object({
            target_group_name = string
          }),
          {
            target_group_name = ""
          }
        )

        redirect = optional(object({
          port        = optional(number, 443)
          protocol    = optional(string, "HTTPS")
          status_code = optional(string, "HTTP_301")
          }), {
          port        = 443
          protocol    = "HTTPS"
          status_code = "HTTP_301"
        })
      })), [])
    }), null)
  }))
}

variable "spaces" {
  description = "Arguments for the space module"
  default     = []

  type = list(object({
    name = string

    cw_logs = optional(object({
      name              = string
      retention_in_days = optional(number, 1)
    }), null)

    content = optional(object({
      cors_rules = list(object({
        id              = string
        allowed_headers = list(string)
        allowed_methods = list(string)
        allowed_origins = list(string)
        expose_headers  = list(string)
        max_age_seconds = number
      }))
    }), null)

    cluster = optional(list(object({
      name     = string
      network  = string
      svc_disc = optional(string, "")

      instance = object({
        enable   = optional(bool, false)
        image_id = string
        type     = string
      })

      asg = optional(object({
        subnet_type = string
        min         = optional(number, 1)
        max         = optional(number, 1)
        desired     = optional(number, 1)
        }), {
        subnet_type = "public"
        min         = 1
        max         = 1
        desired     = 1
      })
    })), [])
  }))
}

variable "websites" {
  default     = []
  description = "Arguments for the web module"
  nullable    = false

  type = list(object({
    name           = string
    domain_name    = string
    hosted_zone_id = string
    acm_cert_arn   = string
    index_page     = optional(string, "index.html")
    error_page     = optional(string, "error.html")
  }))
}

variable "containers" {
  default     = []
  description = "Arguments for the container module"
  nullable    = false

  type = list(object({
    network               = string
    space                 = string
    cluster               = string
    svc_disc_name         = optional(string, "")
    alb_target_group_name = optional(string, "")
    domain_name           = optional(string, "")

    name = string

    cw_logs_stream_prefix = string

    proc_type = optional(string, "batch")
    image     = string
    cpu       = number
    memory    = number
    port      = optional(number, 0)

    ecs_svc_desired_tasks_count = optional(number, 1)
    ecs_svc_min_health_perc     = optional(number, 100)
    ecs_svc_max_health_perc     = optional(number, 200)
  }))
}

variable "config" {
  description = "List of configuration variables to add to AWS SSM Parameter Store"
  nullable    = true

  default = {
    variables = []
  }

  type = object({
    variables = list(object({
      path  = string
      key   = string
      value = string
    }))
  })
}
