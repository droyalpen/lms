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

variable "region" {
  description = "AWS region"
  type        = string
}

variable "logs_retention_days" {
  description = "CloudWatch logs retention in days"
  type        = number
  default     = 7
}

variable "enable_alarm_notifications" {
  description = "Enable CloudWatch alarm notifications"
  type        = bool
  default     = false
}

variable "sns_topic_emails" {
  description = "List of email addresses for SNS topic subscriptions"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

variable "aws_lb_main" {
  description = "AWS Load Balancer resource (for dashboard)"
  type        = any
  default     = null
}

