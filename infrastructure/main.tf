terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Backend configuration
  backend "s3" {
    bucket         = null # Set in environment-specific config
    key            = null # Set in environment-specific config
    region         = null # Set in environment-specific config
    dynamodb_table = null # Set in environment-specific config
    encrypt        = true
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    CreatedAt   = timestamp()
  }

  name_prefix = "${var.project_name}-${var.environment}"
}

# Networking Module
module "networking" {
  source = "./modules/networking"

  project_name = var.project_name
  environment  = var.environment
  name_prefix  = local.name_prefix

  vpc_cidr                  = var.vpc_cidr
  availability_zones         = var.availability_zones
  public_subnet_cidrs        = var.public_subnet_cidrs
  private_subnet_cidrs       = var.private_subnet_cidrs
  enable_nat_gateway         = var.use_nat_gateway
  single_nat_gateway         = var.environment == "dev" # Cost optimization for dev
  enable_dns_hostnames       = true
  enable_dns_support         = true
  enable_flow_logs           = true
  flow_log_retention_days    = var.environment == "prod" ? 30 : 7

  tags = local.common_tags
}

# Security Module
module "security" {
  source = "./modules/security"

  project_name = var.project_name
  environment  = var.environment
  name_prefix  = local.name_prefix

  vpc_id                    = module.networking.vpc_id
  enable_waf                = var.enable_waf
  certificate_domain_name    = var.domain_name
  certificate_domain_zone   = var.domain_zone_id
  
  # Allowed IPs for admin access (optional)
  admin_allowed_ips = var.admin_allowed_ips

  tags = local.common_tags
}

# Database Module
module "database" {
  source = "./modules/database"

  project_name = var.project_name
  environment  = var.environment
  name_prefix  = local.name_prefix

  vpc_id                 = module.networking.vpc_id
  private_subnet_ids     = module.networking.private_subnet_ids
  security_group_id      = module.security.rds_security_group_id
  redis_security_group_id = module.security.redis_security_group_id
  db_credentials_secret_arn = module.security.secrets_arns.db_credentials
  db_instance_class      = var.db_instance_class
  db_engine_version      = var.db_engine_version
  db_allocated_storage   = var.db_allocated_storage
  db_max_allocated_storage = var.db_max_allocated_storage
  db_backup_retention    = var.environment == "prod" ? 35 : 7
  enable_multi_az        = var.environment == "prod"
  enable_deletion_protection = var.environment == "prod"
  enable_encryption      = var.enable_encryption

  tags = local.common_tags
}

# Storage Module (S3 and CloudFront)
module "storage" {
  source = "./modules/storage"

  project_name = var.project_name
  environment  = var.environment
  name_prefix  = local.name_prefix

  enable_encryption        = var.enable_encryption
  enable_versioning        = var.environment == "prod"
  enable_cloudfront        = true
  domain_name              = var.domain_name
  acm_certificate_arn      = module.security.cloudfront_certificate_arn
  
  cloudwatch_logs_role_arn = module.monitoring.log_delivery_role_arn

  tags = local.common_tags
}

# Compute Module (ECS/Fargate)
module "compute" {
  source = "./modules/compute"

  project_name = var.project_name
  environment  = var.environment
  name_prefix  = local.name_prefix

  vpc_id                    = module.networking.vpc_id
  private_subnet_ids        = module.networking.private_subnet_ids
  public_subnet_ids         = module.networking.public_subnet_ids
  security_group_ids        = [module.security.app_security_group_id]
  load_balancer_security_group_id = module.security.alb_security_group_id

  # Container configuration
  cpu                        = var.cpu
  memory                     = var.memory
  min_capacity               = var.min_capacity
  max_capacity               = var.max_capacity
  desired_capacity           = var.desired_capacity
  enable_auto_scaling        = var.enable_auto_scaling
  region                     = var.region

  # Target tracking for auto-scaling
  target_cpu_utilization    = var.target_cpu_utilization
  target_memory_utilization = var.target_memory_utilization

  # Environment variables from Secrets Manager
  task_environment            = var.task_environment
  task_secrets                = var.task_secrets

  tags = local.common_tags
}

# AI Services Module (Bedrock)
module "ai_services" {
  source = "./modules/ai_services"

  project_name = var.project_name
  environment  = var.environment
  name_prefix  = local.name_prefix

  bedrock_models         = var.bedrock_models
  bedrock_model_ids      = var.bedrock_model_ids
  logging_bucket_name    = module.storage.s3_bucket_name

  tags = local.common_tags
}

# Monitoring and Logging Module
module "monitoring" {
  source = "./modules/monitoring"

  project_name = var.project_name
  environment  = var.environment
  name_prefix  = local.name_prefix
  region       = var.region

  logs_retention_days        = var.environment == "prod" ? 90 : 30
  enable_alarm_notifications = true
  sns_topic_emails           = var.alert_email_recipients
  aws_lb_main               = module.compute.load_balancer_arn

  tags = local.common_tags
}

