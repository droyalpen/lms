# Infrastructure Documentation

## Overview

This directory contains the Terraform configuration for provisioning AWS infrastructure for the AI-powered LMS platform.

## Architecture

### AWS Services Used

- **Compute**: 
  - AWS ECS/Fargate for containerized applications
  - AWS Lambda for serverless components (optional)
  - EC2 instances for specialized workloads (optional)

- **Storage**:
  - Amazon S3 for files and media
  - Amazon RDS (PostgreSQL) for relational data
  - Amazon ElastiCache (Redis) for caching and sessions

- **AI/ML Services**:
  - Amazon Bedrock for AI capabilities
  - Amazon SageMaker (optional) for custom ML models

- **Networking**:
  - VPC with public and private subnets across multiple AZs
  - Application Load Balancer
  - NAT Gateways for outbound traffic

- **Security**:
  - AWS Secrets Manager for sensitive data
  - IAM roles and policies
  - Security Groups
  - AWS WAF for web protection

- **Monitoring & Logging**:
  - Amazon CloudWatch for metrics and logs
  - CloudWatch Logs for application logs
  - CloudWatch Alarms for alerting

- **CDN & Content Delivery**:
  - Amazon CloudFront for global content delivery

## Directory Structure

```
infrastructure/
├── environments/
│   ├── dev/
│   │   ├── main.tf
│   │   └── README.md
│   └── prod/
│       ├── main.tf
│       └── README.md
├── modules/
│   ├── networking/
│   ├── security/
│   ├── database/
│   ├── storage/
│   ├── compute/
│   ├── ai_services/
│   └── monitoring/
├── main.tf
├── variables.tf
└── outputs.tf
```

## Quick Start

See the [deployment guide](deployment-guide.md) for detailed instructions.

### Quick Commands

```bash
# Development
cd infrastructure/environments/dev
terraform init
terraform plan
terraform apply

# Production
cd infrastructure/environments/prod
terraform init
terraform plan
terraform apply
```

## Documentation

- [Architecture Overview](architecture.md) - Detailed architecture diagrams and design decisions
- [Deployment Guide](deployment-guide.md) - Step-by-step deployment instructions
- [Troubleshooting Guide](TROUBLESHOOTING.md) - Common issues and solutions
- [Variables Reference](variables.md) - All available configuration variables

## Features

### Environment Awareness

All resources are prefixed with environment name:
- Development: `lms-dev-*`
- Production: `lms-prod-*`

This allows dev and prod to coexist in the same AWS account safely.

### Security

- Encryption at rest and in transit
- Private subnets for sensitive resources
- Security groups with least privilege
- AWS WAF for web protection
- Secrets Manager for credentials

### High Availability

- Multi-AZ deployment (production)
- Auto-scaling based on demand
- Load balancing for traffic distribution
- Automated backups

### Monitoring

- CloudWatch dashboards
- Automated alarms
- Email notifications
- VPC Flow Logs
- Application and database logs

### Cost Optimization

- Environment-specific resource sizing
- Auto-scaling to match demand
- Single NAT Gateway in dev
- S3 lifecycle policies
- Reserved instance recommendations

## Module Details

### Networking Module

Creates VPC, subnets, internet gateway, NAT gateways, route tables, and VPC Flow Logs.

**Outputs:**
- VPC ID and CIDR
- Public and private subnet IDs
- NAT gateway IDs

### Security Module

Creates security groups for ALB, ECS tasks, RDS, and Redis. Configures WAF, ACM certificates, and Secrets Manager secrets.

**Outputs:**
- Security group IDs
- WAF Web ACL ARN
- ACM certificate ARNs
- Secret ARNs

### Database Module

Creates RDS PostgreSQL instance and ElastiCache Redis cluster with encryption, backups, and monitoring.

**Outputs:**
- Database endpoint and credentials
- Redis endpoint

### Storage Module

Creates S3 bucket with versioning and encryption, CloudFront distribution for content delivery.

**Outputs:**
- S3 bucket name
- CloudFront distribution ID and domain

### Compute Module

Creates ECS cluster, task definitions, services, Application Load Balancer, and auto-scaling policies.

**Outputs:**
- ECS cluster and service details
- Load balancer DNS and ARN
- Target group ARN

### AI Services Module

Configures AWS Bedrock access with appropriate IAM roles and policies.

**Outputs:**
- Bedrock IAM role ARN

### Monitoring Module

Creates CloudWatch dashboard, alarms, SNS topic for notifications, and IAM roles for log delivery.

**Outputs:**
- Dashboard URL
- SNS topic ARN

## Resource Naming Convention

All resources follow the pattern: `{project_name}-{environment}-{resource_type}-{identifier}`

Examples:
- `lms-dev-vpc-main`
- `lms-prod-rds-primary`
- `lms-dev-alb-main`

## Cost Considerations

### Development Environment

Estimated monthly cost: $50-100
- Single AZ deployment
- Smaller instances
- Disabled WAF
- Reduced backup retention

### Production Environment

Estimated monthly cost: $500-1000
- Multi-AZ deployment
- Larger instances
- WAF enabled
- Extended backup retention
- CloudFront CDN

*Costs vary based on usage and data transfer*

## Best Practices

1. Always run `terraform plan` before applying
2. Use separate state files for each environment
3. Enable versioning on state S3 buckets
4. Review costs regularly
5. Monitor CloudWatch alarms
6. Keep Terraform and providers updated
7. Document all manual changes
8. Use Git for version control
9. Test in dev before production
10. Regular security reviews

## Support

For issues and questions:
1. Check [Troubleshooting Guide](TROUBLESHOOTING.md)
2. Review Terraform documentation
3. Check AWS service documentation
4. Consult AWS Support if needed
