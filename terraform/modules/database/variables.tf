variable "identifier" {
  description = "RDS instance identifier."
  type        = string

  validation {
    condition     = length(var.identifier) <= 57 && can(regex("^[a-zA-Z]([a-zA-Z0-9-]*[a-zA-Z0-9])?$", var.identifier)) && !strcontains(var.identifier, "--")
    error_message = "The identifier must start with a letter, contain only letters, digits and hyphens, end with a letter or digit, and be at most 57 characters."
  }
}

variable "db_subnet_group_name" {
  description = "Name of an existing DB subnet group."
  type        = string
}

variable "vpc_security_group_ids" {
  description = "Security groups controlling access to the database."
  type        = list(string)

  validation {
    condition     = length(var.vpc_security_group_ids) > 0
    error_message = "At least one security group is required."
  }
}

variable "master_username" {
  description = "PostgreSQL master username."
  type        = string
}

variable "instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t4g.micro"
}

variable "allocated_storage" {
  description = "Initial storage in GiB."
  type        = number
  default     = 20
}

variable "kms_key_id" {
  description = "Optional KMS key ARN for storage encryption; null uses the AWS managed key."
  type        = string
  default     = null
}

variable "deletion_protection" {
  description = "Protect the instance from deletion; disable explicitly before destroying."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Resource tags; Name, Environment, and Owner are required."
  type        = map(string)

  validation {
    condition = alltrue([
      for key in ["Name", "Environment", "Owner"] :
      try(length(trimspace(var.tags[key])) > 0, false)
    ])
    error_message = "Tags Name, Environment, and Owner must be present and non-empty."
  }
}
