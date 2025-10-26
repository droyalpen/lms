# Production Environment

## Overview

This directory contains the Terraform configuration for the production environment.

## Prerequisites

1. AWS CLI installed and configured
2. Terraform >= 1.0
3. S3 bucket for Terraform state (update in `main.tf`)
4. DynamoDB table for state locking (update in `main.tf`)

## Setup

1. Create S3 bucket for Terraform state:
```bash
aws s3 mb s3://lms-terraform-state-prod --region us-east-1
```

2. Create DynamoDB table for state locking:
```bash
aws dynamodb create-table \
  --table-name lms-terraform-state-lock-prod \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

3. Enable S3 versioning:
```bash
aws s3api put-bucket-versioning \
  --bucket lms-terraform-state-prod \
  --versioning-configuration Status=Enabled
```

4. Update backend configuration in `main.tf` with your S3 bucket and DynamoDB table names

## Usage

### Initialize

```bash
cd infrastructure/environments/prod
terraform init
```

### Plan

```bash
terraform plan
```

### Apply

```bash
terraform apply
```

### Destroy

⚠️ **WARNING**: Be very careful with destroy in production!

```bash
terraform destroy
```

## Environment-Specific Features

- Multi-AZ deployment
- Multiple NAT Gateways for high availability
- WAF enabled
- Larger instance sizes
- Higher storage allocation
- 35-day backup retention
- Deletion protection enabled
- Performance Insights enabled

## Security Considerations

- All resources encrypted at rest
- Private subnets for compute and database
- VPC Flow Logs enabled
- CloudWatch logs with 90-day retention
- Email notifications for alarms

