# AI-Powered LMS Infrastructure

Terraform configuration for provisioning AWS infrastructure for the AI-powered Learning Management System (LMS) platform.

## Quick Start

### 1. Prerequisites

- AWS CLI installed and configured
- Terraform >= 1.0
- AWS account with appropriate permissions

### 2. Deploy Development Environment

```bash
cd environments/dev
terraform init
terraform plan
terraform apply
```

### 3. Deploy Production Environment

```bash
cd environments/prod
terraform init
terraform plan
terraform apply
```

## Architecture

The infrastructure consists of modular Terraform modules that provision:

- **Networking**: VPC, subnets, internet/NAT gateways, VPC Flow Logs
- **Security**: Security groups, WAF, ACM certificates, Secrets Manager
- **Compute**: ECS Fargate cluster, auto-scaling, Application Load Balancer
- **Database**: RDS PostgreSQL, ElastiCache Redis
- **Storage**: S3 bucket, CloudFront distribution
- **AI Services**: AWS Bedrock integration
- **Monitoring**: CloudWatch dashboards, alarms, logs

See the [architecture documentation](../docs/infrastructure/architecture.md) for detailed diagrams and design decisions.

## Features

- **Environment Aware**: Supports dev and prod in the same AWS account
- **Security**: Encryption, WAF, private subnets, IAM with least privilege
- **Scalability**: Auto-scaling, load balancing, multi-AZ deployment
- **Monitoring**: CloudWatch dashboards, alarms, VPC Flow Logs
- **Cost Optimization**: Environment-specific configurations

## Documentation

- [Architecture](docs/infrastructure/architecture.md)
- [Deployment Guide](docs/infrastructure/deployment-guide.md)
- [Variables Reference](docs/infrastructure/variables.md)
- [Troubleshooting](docs/infrastructure/TROUBLESHOOTING.md)

## Project Structure

```
infrastructure/
├── environments/          # Environment-specific configurations
│   ├── dev/
│   └── prod/
├── modules/              # Reusable Terraform modules
│   ├── networking/
│   ├── security/
│   ├── database/
│   ├── storage/
│   ├── compute/
│   ├── ai_services/
│   └── monitoring/
├── main.tf               # Root module
├── variables.tf          # Variable definitions
└── outputs.tf            # Outputs
```

## Resource Naming

All resources follow the pattern: `{project_name}-{environment}-{resource_type}-{identifier}`

Example: `lms-dev-vpc-main`, `lms-prod-rds-primary`

## Getting Help

- Check the [Troubleshooting Guide](docs/infrastructure/TROUBLESHOOTING.md)
- Review [AWS documentation](https://docs.aws.amazon.com/)
- Consult [Terraform documentation](https://www.terraform.io/docs)

