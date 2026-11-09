variable "enable" {
  default     = false
  description = "Controls paid features, decides whether or not they are provisioned"
  nullable    = false
  type        = bool
}

variable "vpc_id" {
  description = "The VPC where the subnets are created"
  nullable    = false
  type        = string
}

variable "availability_zone" {
  description = "The locations within a given region where resources are created"
  nullable    = false
  type        = list(string)
}

variable "subnets" {
  description = "A list of subnets with their CIDR blocks as well as a flag for private subnets"
  default     = []

  type = list(object({
    is_private  = bool
    cidr_blocks = list(string)
  }))
}
