variable "name" {
  description = "A name for the space content storage"
  nullable    = false
  type        = string
}

variable "cors_rules" {
  description = "CORS rules for File Service AWS S3 Bucket"
  default     = []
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
