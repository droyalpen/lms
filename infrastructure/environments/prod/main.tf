terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "lms-terraform-state-prod"  # Update with your S3 bucket name
    key            = "prod/terraform.tfstate"
    region         = "us-east-1"                # Update with your region
    dynamodb_table = "lms-terraform-state-lock-prod"
    encrypt        = true
  }
}

module "infrastructure" {
  source = "../../"

  # Project Configuration
  project_name = "lms"
  environment  = "prod"
  region       = "us-east-1"

  # Networking
  availability_zones     = ["us-east-1a", "us-east-1b", "us-east-1c"]
  vpc_cidr               = "10.1.0.0/16"
  public_subnet_cidrs    = ["10.1.1.0/24", "10.1.2.0/24", "10.1.3.0/24"]
  private_subnet_cidrs   = ["10.1.10.0/24", "10.1.20.0/24", "10.1.30.0/24"]
  use_nat_gateway        = true

  # Database
  db_instance_class         = "db.t3.large"
  db_engine_version         = "15.4"
  db_allocated_storage      = 500
  db_max_allocated_storage  = 5000

  # Compute
  cpu               = 2048
  memory            = 4096
  min_capacity      = 2
  max_capacity      = 20
  desired_capacity  = 4
  enable_auto_scaling = true

  target_cpu_utilization    = 70
  target_memory_utilization = 80

  # Security
  enable_waf        = true
  enable_encryption = true

  # Domain
  # domain_name     = "lms.example.com"
  # domain_zone_id  = "Z1234567890ABC"

  # Monitoring
  alert_email_recipients = [] # Add production alert email addresses here
}

output "load_balancer_url" {
  description = "URL of the load balancer"
  value       = "https://${module.infrastructure.load_balancer_url}"
}

output "database_endpoint" {
  description = "RDS instance endpoint"
  value       = module.infrastructure.database_endpoint
  sensitive   = true
}

output "s3_bucket_name" {
  description = "S3 bucket name"
  value       = module.infrastructure.s3_bucket_name
}

output "cloudfront_url" {
  description = "CloudFront distribution URL"
  value       = module.infrastructure.cloudfront_domain_name
}

