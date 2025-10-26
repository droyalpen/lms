terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "lms-terraform-state-dev"  # Update with your S3 bucket name
    key            = "dev/terraform.tfstate"
    region         = "us-east-1"               # Update with your region
    dynamodb_table = "lms-terraform-state-lock-dev"
    encrypt        = true
  }
}

module "infrastructure" {
  source = "../../"

  # Project Configuration
  project_name = "lms"
  environment  = "dev"
  region       = "us-east-1"

  # Networking
  availability_zones     = ["us-east-1a", "us-east-1b"]
  vpc_cidr               = "10.0.0.0/16"
  public_subnet_cidrs    = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs   = ["10.0.10.0/24", "10.0.20.0/24"]
  use_nat_gateway        = true

  # Database
  db_instance_class      = "db.t3.medium"
  db_engine_version      = "15.4"
  db_allocated_storage   = 100
  db_max_allocated_storage = 500

  # Compute
  cpu                = 1024
  memory             = 2048
  min_capacity       = 1
  max_capacity       = 5
  desired_capacity   = 2
  enable_auto_scaling = true

  target_cpu_utilization    = 70
  target_memory_utilization = 80

  # Security
  enable_waf      = false # Disable WAF in dev for cost savings
  enable_encryption = true

  # Domain (optional)
  # domain_name     = "dev.lms.example.com"
  # domain_zone_id  = "Z1234567890ABC"

  # Monitoring
  alert_email_recipients = [] # Add your email addresses here
}

output "load_balancer_url" {
  description = "URL of the load balancer"
  value       = "http://${module.infrastructure.load_balancer_url}"
}

output "database_endpoint" {
  description = "RDS instance endpoint"
  value       = module.infrastructure.database_endpoint
}

output "s3_bucket_name" {
  description = "S3 bucket name"
  value       = module.infrastructure.s3_bucket_name
}

