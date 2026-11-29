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
variable "db_instance_class" {
  type        = string
  description = "db instance class"
}
