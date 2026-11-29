variable "name" {
  type        = string
  description = "name"
  validation {
    condition     = length(trimspace(var.name)) > 0
    error_message = "Resource name cannot be empty."
  }
}
variable "cidr" {
  type        = string
  description = "IPv4 /16 VPC CIDR."
  validation {
    condition     = can(cidrnetmask(var.cidr)) && endswith(var.cidr, "/16")
    error_message = "Use a valid IPv4 /16 CIDR."
  }
}
variable "azs" {
  type        = list(string)
  description = "Two distinct availability zones."
  validation {
    condition     = length(var.azs) == 2 && length(distinct(var.azs)) == 2
    error_message = "Exactly two distinct zones are required."
  }
}


