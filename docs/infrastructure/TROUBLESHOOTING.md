# Troubleshooting Guide

## Common Issues and Solutions

### 1. Terraform State Issues

#### Issue: State Lock Error
```
Error: Error acquiring the state lock
```

**Solution:**
```bash
# Find the lock ID
aws dynamodb scan \
  --table-name lms-terraform-state-lock-dev \
  --filter-expression "attribute_exists(LockID)"

# Force unlock (use with caution!)
terraform force-unlock <lock-id>
```

#### Issue: Backend Configuration Error
```
Error: Error loading backend
```

**Solution:**
1. Check backend configuration in `terraform.tf`
2. Verify S3 bucket and DynamoDB table exist
3. Ensure credentials have appropriate permissions
4. Run `terraform init -reconfigure`

### 2. Module Not Found

#### Issue: Module Not Found
```
Error: Module not found
Error: Could not load module
```

**Solution:**
```bash
# Reinitialize Terraform
terraform init

# If issue persists, check module paths
# Ensure module source paths are relative to the executing directory
```

### 3. Resource Already Exists

#### Issue: Resource Already Exists
```
Error: error creating resource: AlreadyExistsException
```

**Solution:**
1. Check if resource exists in AWS Console
2. If you own the resource, import it:
   ```bash
   terraform import aws_resource_type.resource_name resource_id
   ```
3. If it's from a previous failed deployment, manually delete and retry

### 4. IAM Permission Issues

#### Issue: Access Denied
```
Error: AccessDeniedException
Error: User is not authorized to perform: action
```

**Solution:**
1. Verify IAM user/role has necessary permissions
2. Check resource-specific policies
3. Ensure you're using the correct AWS profile

### 5. VPC/Networking Issues

#### Issue: Subnet CIDR Conflict
```
Error: Subnet conflicts with existing subnet
```

**Solution:**
1. Choose different CIDR blocks
2. Check existing VPCs and subnets in AWS Console
3. Consider using CIDR ranges that don't conflict:
   - Dev: 10.0.0.0/16
   - Prod: 10.1.0.0/16 or 172.16.0.0/16

#### Issue: Insufficient IP Addresses
```
Error: Insufficient address space in subnet
```

**Solution:**
1. Increase subnet CIDR size
2. Use /23 or /22 subnets for more addresses
3. Ensure proper CIDR allocation

### 6. RDS Database Issues

#### Issue: RDS Creation Fails
```
Error: Error creating DB Instance
```

**Solution:**
1. Check subnet group has private subnets
2. Verify security group allows inbound on port 5432
3. Ensure KMS key exists and is accessible
4. Check AWS service limits for RDS

#### Issue: Can't Connect to Database
```
Error: Connection refused
```

**Solution:**
1. Verify security groups allow traffic from ECS tasks
2. Check database is in private subnets
3. Verify database credentials in Secrets Manager
4. Test connection from ECS task using AWS console

### 7. ECS Service Issues

#### Issue: Service Won't Start
```
Error: Service deployment failed
```

**Solution:**
1. Check CloudWatch logs for container errors
2. Verify task definition execution role has permissions
3. Check container image URI is valid
4. Review health check configuration
5. Ensure security groups allow necessary traffic

#### Issue: Tasks Keep Stopping
```
Error: Task stopped unexpectedly
```

**Solution:**
1. Check CloudWatch logs: `/ecs/lms-dev-app`
2. Verify memory/CPU allocation is sufficient
3. Check application health endpoint
4. Review task definition and environment variables

### 8. Load Balancer Issues

#### Issue: 502 Bad Gateway
```
Error: 502 Bad Gateway from load balancer
```

**Solution:**
1. Check target group health
2. Verify targets are registered
3. Check security group rules
4. Review application logs
5. Verify health check path returns 200

#### Issue: Target Not Healthy
```
Error: Target health check failed
```

**Solution:**
1. Update health check path in target group
2. Increase health check interval/timeout
3. Verify security groups allow health check traffic
4. Check application is listening on correct port

### 9. Security Group Issues

#### Issue: Cannot Reach Service
```
Error: Connection timeout
```

**Solution:**
1. Check security group rules
2. Verify NACLs allow traffic
3. Test with verbose logs
4. Review subnet configuration

#### Issue: Too Many Security Group Rules
```
Error: Security group rule limit exceeded
```

**Solution:**
1. Reduce number of rules per security group
2. Use consolidated rules where possible
3. Increase security group limit (contact AWS support)

### 10. S3 Issues

#### Issue: Bucket Name Already Exists
```
Error: BucketAlreadyExists
```

**Solution:**
1. Bucket names are globally unique
2. Choose a different bucket name
3. Use random suffix: `${var.name_prefix}-storage-${random_id.bucket_suffix}`

#### Issue: Access Denied
```
Error: AccessDeniedException when accessing S3
```

**Solution:**
1. Check IAM role policies
2. Verify bucket policies
3. Check resource permissions

### 11. CloudFront Issues

#### Issue: Distribution Takes Too Long
```
Error: Distribution provisioning
```

**Solution:**
1. CloudFront deployments take 15-20 minutes
2. Wait for status to become "Deployed"
3. Check status in AWS Console

#### Issue: SSL Certificate Invalid
```
Error: Certificate validation failed
```

**Solution:**
1. Check DNS validation records are created
2. Verify domain ownership
3. Use email validation as alternative
4. Re-run certificate creation if needed

### 12. Auto-Scaling Issues

#### Issue: Scaling Not Working
```
Error: Service not scaling up/down
```

**Solution:**
1. Check auto-scaling policies
2. Verify metrics are being collected
3. Review CloudWatch alarms
4. Check min/max capacity settings

### 13. Cost-Related Issues

#### Issue: High Costs
```
Concern: Monthly bill is too high
```

**Solution:**
1. Review CloudWatch metrics
2. Use AWS Cost Explorer
3. Consider reserved instances for RDS
4. Review auto-scaling policies
5. Disable unnecessary features in dev
6. Use scheduled scaling for non-production

## Debugging Commands

### Check Terraform State
```bash
terraform state list
terraform show
```

### Get Resource Details
```bash
aws ecs describe-services --cluster lms-dev-cluster --services lms-dev-app-service
aws rds describe-db-instances --db-instance-identifier lms-dev-db
```

### Check Logs
```bash
# CloudWatch Logs
aws logs tail /ecs/lms-dev-app --follow

# VPC Flow Logs
aws logs tail lms-dev-vpc-flow-logs --follow
```

### Validate Configuration
```bash
terraform validate
terraform fmt -check
```

### Check Resource Availability
```bash
# Check availability zones
aws ec2 describe-availability-zones --region us-east-1

# Check instance types
aws ec2 describe-instance-type-offerings --region us-east-1

# Check RDS instance classes
aws rds describe-orderable-db-instance-options \
  --engine postgres \
  --engine-version 15.4
```

## Getting Help

### Terraform Documentation
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)

### AWS Documentation
- [ECS Best Practices](https://docs.aws.amazon.com/AmazonECS/latest/bestpracticesguide/intro.html)
- [RDS PostgreSQL Documentation](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_PostgreSQL.html)

### Support Channels
- AWS Support (if you have a support plan)
- Terraform Community Forum
- GitHub Issues

## Prevention Tips

1. **Always run `terraform plan`** before applying
2. **Use separate environments** for dev, staging, prod
3. **Enable AWS Config** for compliance monitoring
4. **Regular backups** of Terraform state
5. **Review costs** weekly using AWS Cost Explorer
6. **Monitor CloudWatch** metrics and alarms
7. **Test changes in dev** before production
8. **Use Git** for version control
9. **Document changes** and decisions
10. **Review security** groups and IAM policies regularly

