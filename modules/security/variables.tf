variable "name" {
  type        = string
  description = "name"
  validation {
    condition     = length(trimspace(var.name)) > 0
    error_message = "Resource name cannot be empty."
  }
}
variable "vpc_id" {
  type        = string
  description = "vpc id"
}

variable "enable_https" {
  type        = bool
  description = "Enable public TLS listener ingress."
  default     = true
}
variable "instance_profile_name" {
  type        = string
  description = "Existing approved EC2 instance profile; Academy supplies LabInstanceProfile."
  default     = "LabInstanceProfile"
}
