variable "name" {
  type        = string
  description = "name"
  validation {
    condition     = length(trimspace(var.name)) > 0
    error_message = "Resource name cannot be empty."
  }
}
variable "subnets" {
  type        = list(string)
  description = "subnets"
}
variable "sg" {
  type        = string
  description = "sg"
}
variable "profile" {
  type        = string
  description = "profile"
}
variable "target_arn" {
  type        = string
  description = "target arn"
}
variable "instance_type" {
  type        = string
  description = "instance type"
}
variable "min_size" {
  type        = number
  description = "Minimum instance count."
  validation {
    condition     = var.min_size >= 2 && var.min_size == floor(var.min_size)
    error_message = "At least two instances are required."
  }
}
variable "max_size" {
  type        = number
  description = "max size"
}
variable "image" {
  type        = string
  description = "image"
}
variable "region" {
  type        = string
  description = "region"
}
variable "db_host" {
  type        = string
  description = "db host"
}
variable "db_secret" {
  type        = string
  description = "db secret"
}
variable "app_secret" {
  type        = string
  description = "app secret"
}
variable "bucket" {
  type        = string
  description = "bucket"
}
variable "alb_dns" {
  type        = string
  description = "alb dns"
}

variable "common_tags" {
  type        = map(string)
  description = "Mandatory project, environment, owner and management tags."
  validation {
    condition     = alltrue([for k in ["Project", "Environment", "Owner", "ManagedBy"] : contains(keys(var.common_tags), k)])
    error_message = "All four mandatory tags are required."
  }
}
variable "enable_https" {
  type        = bool
  description = "Enable secure application settings behind the ALB."
}
variable "domain_name" {
  type        = string
  description = "Public application hostname."
}
