variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "lms"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod"
  }
}

variable "region" {
  description = "AWS region for resource deployment"
  type        = string
  default     = "us-east-1"
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
}

# Networking Variables
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.20.0/24"]
}

variable "use_nat_gateway" {
  description = "Use NAT Gateway instead of NAT Instance"
  type        = bool
  default     = true
}

# Database Variables
variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.medium"
}

variable "db_engine_version" {
  description = "PostgreSQL engine version"
  type        = string
  default     = "15.4"
}

variable "db_allocated_storage" {
  description = "Initial allocated storage in GB"
  type        = number
  default     = 100
}

variable "db_max_allocated_storage" {
  description = "Maximum auto-scaling storage in GB"
  type        = number
  default     = 1000
}

# Compute Variables
variable "cpu" {
  description = "CPU units for ECS task"
  type        = number
  default     = 1024 # 1 vCPU
}

variable "memory" {
  description = "Memory for ECS task in MB"
  type        = number
  default     = 2048 # 2 GB
}

variable "min_capacity" {
  description = "Minimum number of tasks/instances"
  type        = number
  default     = 1
}

variable "max_capacity" {
  description = "Maximum number of tasks/instances"
  type        = number
  default     = 10
}

variable "desired_capacity" {
  description = "Desired number of tasks/instances"
  type        = number
  default     = 2
}

variable "enable_auto_scaling" {
  description = "Enable auto-scaling"
  type        = bool
  default     = true
}

variable "target_cpu_utilization" {
  description = "Target CPU utilization for auto-scaling"
  type        = number
  default     = 70
}

variable "target_memory_utilization" {
  description = "Target memory utilization for auto-scaling"
  type        = number
  default     = 80
}

# AI Services Variables
variable "bedrock_models" {
  description = "List of Bedrock models to enable"
  type        = list(string)
  default     = ["anthropic.claude-v2", "anthropic.claude-v2:1"]
}

variable "bedrock_model_ids" {
  description = "Bedrock model IDs to use"
  type        = list(string)
  default     = ["anthropic.claude-v2", "anthropic.claude-v2:1"]
}

# Security Variables
variable "enable_waf" {
  description = "Enable AWS WAF"
  type        = bool
  default     = true
}

variable "enable_encryption" {
  description = "Enable encryption at rest"
  type        = bool
  default     = true
}

variable "domain_name" {
  description = "Domain name for the application"
  type        = string
  default     = ""
}

variable "domain_zone_id" {
  description = "Route53 zone ID"
  type        = string
  default     = ""
}

variable "admin_allowed_ips" {
  description = "List of IP addresses allowed for admin access"
  type        = list(string)
  default     = []
}

# Task Configuration
variable "task_environment" {
  description = "Environment variables for ECS tasks"
  type        = list(object({
    name  = string
    value = string
  }))
  default = []
}

variable "task_secrets" {
  description = "Secrets for ECS tasks (from AWS Secrets Manager)"
  type        = list(object({
    name      = string
    valueFrom = string
  }))
  default = []
}

# Monitoring Variables
variable "alert_email_recipients" {
  description = "List of email addresses for CloudWatch alarms"
  type        = list(string)
  default     = []
}

