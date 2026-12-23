variable "project" {
  description = "Short name of the product or company, used in names and the Project tag (lowercase, digits, hyphens)."
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}$", var.project))
    error_message = "Use 2-31 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "environment" {
  description = "Which environment this is: production, staging or development."
  type        = string
  validation {
    condition     = contains(["production", "staging", "development"], var.environment)
    error_message = "Use production, staging or development."
  }
}

variable "owner" {
  description = "Who answers for spend on what this kit manages: a team or a person's email. Goes in the Owner tag."
  type        = string
}

variable "cost_centre" {
  description = "Cost centre or budget line for the CostCentre tag, e.g. engineering."
  type        = string
  default     = "engineering"
}

variable "vpc_id" {
  description = "The VPC whose private subnets reach S3 or DynamoDB through a NAT gateway today."
  type        = string
  validation {
    condition     = can(regex("^vpc-[0-9a-f]{8,17}$", var.vpc_id))
    error_message = "Give a VPC id, e.g. vpc-0a1b2c3d4e5f67890."
  }
}

variable "route_table_ids" {
  description = "Route tables of the subnets that should use the endpoints (usually the private ones behind the NAT gateway). Subnet ids do not work here."
  type        = list(string)
  validation {
    condition     = length(var.route_table_ids) > 0
    error_message = "Give at least one route table."
  }
  validation {
    condition     = alltrue([for r in var.route_table_ids : can(regex("^rtb-[0-9a-f]{8,17}$", r))])
    error_message = "Each entry must be a route table id (rtb-...), not a subnet id (subnet-...)."
  }
}

variable "services" {
  description = "Gateway endpoints to add. S3 and DynamoDB are the only gateway endpoints AWS offers, and both are free."
  type        = list(string)
  default     = ["s3", "dynamodb"]
  validation {
    condition     = length(var.services) > 0 && alltrue([for s in var.services : contains(["s3", "dynamodb"], s)])
    error_message = "Use s3, dynamodb or both."
  }
}

variable "extra_tags" {
  description = "More tags to add to everything this kit creates."
  type        = map(string)
  default     = {}
}
