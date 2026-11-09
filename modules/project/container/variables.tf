variable "name" {
  description = "The name of the project"
  nullable    = false
  type        = string
}

variable "proc_type" {
  default     = "batch"
  description = "Describe the kind or purpose for the container. Only 'web' and 'batch' are accepted"
  nullable    = false
  type        = string
}

variable "svc_disc_arch" {
  default     = ""
  description = "The architecture implemented for service discovery. Only 'alb' and 'apigw' are accepted"
  nullable    = false
  type        = string
}

variable "region" {
  description = "AWS region for resources"
  nullable    = false
  type        = string
}

variable "domain_name" {
  description = "The project's domain name"
  nullable    = false
  type        = string
}

variable "task_role_arn" {
  description = "IAM role arn for ECS task definition"
  nullable    = false
  type        = string
}

variable "exec_role_arn" {
  description = "IAM role arn for ECS task execution"
  nullable    = false
  type        = string
}

variable "svc_role_arn" {
  description = "IAM role arn for ECS service"
  nullable    = false
  type        = string
}

variable "image" {
  description = "Docker image to run in container"
  nullable    = false
  type        = string
}

variable "cpu" {
  description = "The cpu resources allocated to the container"
  nullable    = false
  type        = number
}

variable "memory" {
  description = "The memory resources allocated to the container"
  nullable    = false
  type        = number
}

variable "port" {
  description = "The port to open on the container (and host)"
  nullable    = false
  type        = number
}

variable "asg_name" {
  description = "The name of the autoscaling group"
  nullable    = false
  type        = string
}

variable "cluster_id" {
  description = "The ECS cluster ID where this container will be hosted"
  nullable    = false
  type        = string
}

variable "ecs_svc_desired_tasks_count" {
  description = "Desired number of tasks (containers) to run"
  nullable    = false
  type        = number
}

variable "ecs_svc_min_health_perc" {
  description = "The minimum percentage of containers that must be provisioned"
  nullable    = false
  type        = number
}

variable "ecs_svc_max_health_perc" {
  description = "The maximum percentage of containers that can be provisioned"
  nullable    = false
  type        = number
}

variable "alb_target_group_arn" {
  description = "The ARN for the ALB target group for the container"
  nullable    = false
  type        = string
}

variable "cloud_map_svc_disc_http_ns_arn" {
  description = "The ARN for the CloudMap HTTP namespace for the service discovery of the container"
  nullable    = false
  type        = string
}

variable "cw_logs" {
  description = "CloudWatch logging configuration for the container"
  nullable    = false

  type = object({
    name          = string
    stream_prefix = string
  })
}
