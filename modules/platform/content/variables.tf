variable "name" {
  description = "A name for the platform"
  type        = string
  nullable    = false
}

variable "cors_rules" {
  default     = []
  description = "CORS rules for File Service AWS S3 Bucket"
  nullable    = false

  type = list(object({
    id              = string
    allowed_headers = list(string)
    allowed_methods = list(string)
    allowed_origins = list(string)
    expose_headers  = list(string)
    max_age_seconds = number
  }))
}
