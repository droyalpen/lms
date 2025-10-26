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

variable "bedrock_models" {
  description = "List of Bedrock models to enable"
  type        = list(string)
  default     = []
}

variable "bedrock_model_ids" {
  description = "Bedrock model IDs to use"
  type        = list(string)
  default     = []
}

variable "logging_bucket_name" {
  description = "S3 bucket name for Bedrock logging"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

