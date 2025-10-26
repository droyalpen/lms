# Deployment Guide

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Initial Setup](#initial-setup)
3. [Deploying Development Environment](#deploying-development-environment)
4. [Deploying Production Environment](#deploying-production-environment)
5. [Post-Deployment Configuration](#post-deployment-configuration)
6. [Troubleshooting](#troubleshooting)

## Prerequisites

### Required Tools

- AWS CLI (v2.x or later)
- Terraform (v1.0 or later)
- Git

### AWS Account Requirements

- Sufficient IAM permissions to create resources
- Default VPC (will be used for state management)
- Access to create S3 buckets and DynamoDB tables

### IAM Permissions

Your AWS credentials need permissions for:
- EC2 (VPC, Security Groups, Instances)
- ECS (Clusters, Services, Task Definitions)
- RDS (DB Instances, Subnet Groups)
- ElastiCache
- S3 (Buckets, Objects)
- CloudFront (Distributions)
- WAF (Web ACLs)
- IAM (Roles, Policies)
- CloudWatch (Logs, Metrics, Alarms)
- Secrets Manager (Secrets, Versions)
- KMS (Keys, Aliases)
- Bedrock (if using AI features)

You can use the AWS managed policy `PowerUserAccess` or create a custom policy with the necessary permissions.

## Initial Setup

### 1. Clone Repository

```bash
git clone <repository-url>
cd lms
```

### 2. Configure AWS CLI

```bash
aws configure
```

Enter your AWS Access Key ID, Secret Access Key, default region, and output format.

### 3. Create S3 Buckets for Terraform State

#### Development Environment

```bash
aws s3 mb s3://lms-terraform-state-dev --region us-east-1
```

#### Production Environment

```bash
aws s3 mb s3://lms-terraform-state-prod --region us-east-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket lms-terraform-state-prod \
  --versioning-configuration Status=Enabled
```

### 4. Create DynamoDB Tables for State Locking

#### Development Environment

```bash
aws dynamodb create-table \
  --table-name lms-terraform-state-lock-dev \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

#### Production Environment

```bash
aws dynamodb create-table \
  --table-name lms-terraform-state-lock-prod \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

## Deploying Development Environment

### 1. Navigate to Dev Directory

```bash
cd infrastructure/environments/dev
```

### 2. Initialize Terraform

```bash
terraform init
```

This will download providers and configure the backend.

### 3. Review Configuration

Update `main.tf` to configure:
- S3 bucket names (if different)
- DynamoDB table names (if different)
- Email addresses for alerts (optional)
- Domain name (optional, for custom domain)

### 4. Plan Deployment

```bash
terraform plan
```

Review the planned changes to ensure everything is correct.

### 5. Apply Changes

```bash
terraform apply
```

You will be prompted to confirm. Type `yes` to proceed.

This will take approximately 15-20 minutes to complete.

### 6. Store Outputs

After successful deployment, save the outputs:

```bash
terraform output > outputs.txt
```

Important outputs:
- `load_balancer_url`: Access your application
- `database_endpoint`: Database connection details
- `s3_bucket_name`: Storage bucket name

## Deploying Production Environment

### 1. Navigate to Prod Directory

```bash
cd infrastructure/environments/prod
```

### 2. Initialize Terraform

```bash
terraform init
```

### 3. Review Configuration

Update `main.tf` to configure:
- Availability zones (minimum 3 for HA)
- Instance types (larger for prod)
- Capacity settings (higher for prod)
- Email addresses for production alerts
- Domain name for production

### 4. Plan Deployment

```bash
terraform plan
```

### 5. Apply Changes

```bash
terraform apply
```

Production deployment will take approximately 20-30 minutes.

### 6. Store Outputs

```bash
terraform output > outputs.txt
```

## Post-Deployment Configuration

### 1. Update Database Credentials

The database password is automatically generated and stored in AWS Secrets Manager.

To retrieve credentials:

```bash
aws secretsmanager get-secret-value \
  --secret-id lms-prod-db-credentials \
  --region us-east-1
```

### 2. Configure Application Secrets

Store application secrets in AWS Secrets Manager:

```bash
aws secretsmanager put-secret-value \
  --secret-id lms-prod-app-secrets \
  --secret-string '{
    "API_KEY": "your-api-key",
    "JWT_SECRET": "your-jwt-secret"
  }'
```

### 3. Update Container Image

Update the container image in the compute module configuration or use CI/CD to push new images.

### 4. Configure Custom Domain (Optional)

If using a custom domain:

1. Update `certificate_domain_name` and `domain_zone_id` in `main.tf`
2. Run `terraform apply` to create ACM certificates
3. Configure DNS records to point to the load balancer
4. Validate certificates via DNS or email

### 5. Enable Email Notifications

Add email addresses to `alert_email_recipients` in `main.tf` and apply changes.

Each email address will receive an SNS subscription email that must be confirmed.

## Monitoring

### CloudWatch Dashboard

Access the CloudWatch dashboard:
```
https://console.aws.amazon.com/cloudwatch/home?region=us-east-1#dashboards:name=lms-prod-dashboard
```

### Key Metrics to Monitor

- ECS Service CPU and Memory Utilization
- RDS Connection Count and CPU
- Load Balancer Request Count and Response Time
- Target Health Status

### Alarms

The following alarms are configured:
- High CPU (> 80%)
- High Memory (> 85%)
- Database High CPU (> 80%)

## Troubleshooting

### Terraform State Lock

If Terraform state is locked:

```bash
# Release the lock manually (use with caution)
aws dynamodb delete-item \
  --table-name lms-terraform-state-lock-dev \
  --key '{"LockID":{"S":"your-lock-id"}}'
```

### Module Dependencies

If you encounter module dependency issues, ensure you've:
1. Run `terraform init` to download modules
2. Verified network module outputs are available
3. Checked that all required variables are set

### RDS Connection Issues

If unable to connect to RDS:
1. Verify security groups allow traffic from ECS tasks
2. Check if database is in public or private subnet
3. Verify database credentials in Secrets Manager

### ECS Service Won't Start

Check:
1. CloudWatch logs for container errors
2. Task definition execution role has correct permissions
3. Container image URL is accessible
4. Health check path is correct

### Cost Optimization

To reduce costs in development:
- Use single NAT Gateway
- Disable WAF
- Use smaller instance types
- Reduce backup retention
- Limit auto-scaling capacity

## Best Practices

1. **Never commit sensitive data** to version control
2. **Use separate AWS accounts** for dev and prod if possible
3. **Regular backups** - RDS automated backups are enabled
4. **Monitor costs** - Use AWS Cost Explorer
5. **Tag resources** - All resources are tagged for cost allocation
6. **Review Terraform plans** carefully before applying
7. **Test in dev** before deploying to production

## Cleanup

To destroy the infrastructure:

```bash
terraform destroy
```

⚠️ **Warning**: This will delete all resources. Ensure you have backups.

## Next Steps

1. Configure CI/CD pipeline for automated deployments
2. Set up domain and SSL certificates
3. Configure application-level settings
4. Set up user access and authentication
5. Configure AI services and API keys
6. Review and adjust auto-scaling policies
7. Set up additional monitoring and alerting

