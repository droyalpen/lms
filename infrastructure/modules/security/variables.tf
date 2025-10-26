variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "enable_waf" {
  description = "Enable AWS WAF"
  type        = bool
  default     = true
}

variable "certificate_domain_name" {
  description = "Domain name for ACM certificate"
  type        = string
  default     = ""
}

variable "certificate_domain_zone" {
  description = "Route53 zone ID for certificate validation"
  type        = string
  default     = ""
}

variable "admin_allowed_ips" {
  description = "List of IP addresses allowed for admin access"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

