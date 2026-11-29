variable "image" {
  type        = string
  description = "Immutable ECR image URI"
  validation {
    condition     = can(regex("^[0-9]{12}\\.dkr\\.ecr\\.us-east-1\\.amazonaws\\.com/[a-z0-9/_-]+(:[A-Za-z0-9_.-]+|@sha256:[a-f0-9]{64})$", var.image))
    error_message = "Provide an ECR image URI with a version tag or digest."
  }
}
variable "app_secret" {
  type        = string
  description = "Secrets Manager secret ARN containing Django key"
  validation {
    condition     = can(regex("^arn:aws:secretsmanager:us-east-1:[0-9]{12}:secret:[A-Za-z0-9/_+=.@-]+$", var.app_secret))
    error_message = "Provide a Secrets Manager ARN, not the key itself."
  }
}
variable "owner" {
  type        = string
  default     = "student"
  description = "Project owner"
}
variable "instance_type" {
  type        = string
  default     = "t3.micro"
  description = "EC2 instance type"
}
variable "db_instance_class" {
  type        = string
  default     = "db.t3.micro"
  description = "RDS instance type"
}
variable "min_size" {
  type        = number
  default     = 2
  description = "Minimum and initial instance count"
  validation {
    condition     = var.min_size >= 2 && var.min_size <= 4
    error_message = "Use 2 to 4 instances."
  }
}

variable "enable_https" {
  type        = bool
  description = "HTTPS is mandatory in production."
  default     = true
  validation {
    condition     = var.enable_https
    error_message = "Production requires HTTPS."
  }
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

variable "aws_region" {
  type        = string
  description = "Academy deployment region."
  default     = "us-east-1"
  validation {
    condition     = var.aws_region == "us-east-1"
    error_message = "This project uses us-east-1."
  }
}
variable "project_name" {
  type        = string
  description = "Resource naming prefix."
  default     = "cvbuilder"
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,15}$", var.project_name))
    error_message = "Use a short lowercase project prefix."
  }
}
variable "instance_profile_name" {
  type        = string
  description = "Existing EC2 profile approved by AWS Academy or administrator."
  default     = "LabInstanceProfile"
}
variable "max_size" {
  description = "Maximum number of EC2 instances in PROD."
  type        = number
  default     = 4

  validation {
    condition     = var.max_size >= 2 && var.max_size <= 4
    error_message = "PROD capacity must be between 2 and 4."
  }
}

variable "vpc_cidr" {
  type        = string
  description = "IPv4 /16 network for this environment."
  default     = "10.22.0.0/16"
  validation {
    condition     = can(cidrnetmask(var.vpc_cidr)) && endswith(var.vpc_cidr, "/16")
    error_message = "Use a valid IPv4 /16 CIDR."
  }
}
