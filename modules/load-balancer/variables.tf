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
variable "vpc_id" {
  type        = string
  description = "vpc id"
}

variable "enable_https" {
  type        = bool
  description = "Require HTTPS; disable only for a demo with fictitious data."
  default     = true
}
variable "certificate_arn" {
  type        = string
  description = "Issued ACM certificate ARN in us-east-1."
  default     = ""
  validation {
    condition     = var.certificate_arn == "" || can(regex("^arn:aws:acm:us-east-1:[0-9]{12}:certificate/", var.certificate_arn))
    error_message = "Use an ACM certificate ARN in us-east-1."
  }
}
variable "domain_name" {
  type        = string
  description = "DNS hostname matching the certificate."
  default     = ""
  validation {
    condition     = var.domain_name == "" || can(regex("^[A-Za-z0-9][A-Za-z0-9.-]+[A-Za-z0-9]$", var.domain_name))
    error_message = "Enter a hostname without scheme or path."
  }
}
