variable "hosted_zone_id" {
  description = "The Route53 DNS for web project"
  nullable    = false
  type        = string
}

variable "domain_name" {
  description = "The web project domain name"
  nullable    = false
  type        = string
}

variable "acm_cert_arn" {
  description = "The web project domain name ACM certificate ARN"
  nullable    = false
  type        = string
}

variable "index_page" {
  description = "e.g. index.html"
  default     = "index.html"
  type        = string
  nullable    = false
}

variable "error_page" {
  description = "e.g. error.html"
  default     = "error.html"
  type        = string
  nullable    = false
}
