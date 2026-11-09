variable "name" {
  description = "The name for the cloud watch log group"
  type        = string
}

variable "retention_in_days" {
  default     = 1
  description = "The number of days to retain cloud watch logs"
  type        = number
  nullable    = false
}
