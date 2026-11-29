variable "name" {
  type        = string
  description = "name"
  validation {
    condition     = length(trimspace(var.name)) > 0
    error_message = "Resource name cannot be empty."
  }
}
