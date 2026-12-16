variable "name" {
  description = "The name for the cloud watch log group"
  nullable    = false
  type        = string
}

variable "retention_in_days" {
  description = "The number of days to retain cloud watch logs"
  default     = 1
  nullable    = false
  type        = number
}
