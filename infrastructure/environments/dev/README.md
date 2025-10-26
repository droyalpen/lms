# Development Environment

## Overview

This directory contains the Terraform configuration for the development environment.

## Prerequisites

1. AWS CLI installed and configured
2. Terraform >= 1.0
3. S3 bucket for Terraform state (update in `main.tf`)
4. DynamoDB table for state locking (update in `main.tf`)

## Setup

1. Create S3 bucket for Terraform state:
```bash
aws s3 mb s3://lms-terraform-state-dev --region us-east-1
```

2. Create DynamoDB table for state locking:
```bash
aws dynamodb create-table \
  --table-name lms-terraform-state-lock-dev \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

3. Update backend configuration in `main.tf` with your S3 bucket and DynamoDB table names

## Usage

### Initialize

```bash
cd infrastructure/environments/dev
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

```bash
terraform destroy
```

## Environment-Specific Features

- Single NAT Gateway for cost optimization
- Disabled WAF
- Smaller instance sizes
- Reduced storage allocation
- 7-day backup retention

