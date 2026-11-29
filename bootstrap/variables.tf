variable "owner" {
  type        = string
  description = "Owner of shared infrastructure."
  default     = "student"
  validation {
    condition     = length(trimspace(var.owner)) > 0
    error_message = "Owner must not be empty."
  }
}

variable "state_admin_role_arns" {
  type        = list(string)
  description = "Additional approved deployment or administrator IAM role ARNs for state access."
  default     = []
}
