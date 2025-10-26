# Terraform Variables Reference

## Global Variables

### project_name
- **Type**: `string`
- **Default**: `"lms"`
- **Description**: Project name used in resource naming

### environment
- **Type**: `string`
- **Description**: Environment name (dev, prod)
- **Required**: Yes

### region
- **Type**: `string`
- **Default**: `"us-east-1"`
- **Description**: AWS region for resource deployment

### availability_zones
- **Type**: `list(string)`
- **Description**: List of availability zones to use

## Networking Variables

### vpc_cidr
- **Type**: `string`
- **Default**: `"10.0.0.0/16"`
- **Description**: CIDR block for VPC

### public_subnet_cidrs
- **Type**: `list(string)`
- **Description**: CIDR blocks for public subnets

### private_subnet_cidrs
- **Type**: `list(string)`
- **Description**: CIDR blocks for private subnets

## Database Variables

### db_instance_class
- **Type**: `string`
- **Description**: RDS instance type
- **Default**: `"db.t3.medium"`

### db_engine_version
- **Type**: `string`
- **Description**: PostgreSQL engine version
- **Default**: `"15.4"`

### db_allocated_storage
- **Type**: `number`
- **Description**: Initial storage allocation in GB

### db_max_allocated_storage
- **Type**: `number`
- **Description**: Maximum auto-scaling storage in GB

## Compute Variables

### min_capacity
- **Type**: `number`
- **Description**: Minimum number of tasks/instances
- **Default**: `1`

### max_capacity
- **Type**: `number`
- **Description**: Maximum number of tasks/instances
- **Default**: `10`

### desired_capacity
- **Type**: `number`
- **Description**: Desired number of tasks/instances
- **Default**: `2`

## AI Services Variables

### bedrock_model_id
- **Type**: `string`
- **Description**: AWS Bedrock model ID to use
- **Default**: `"anthropic.claude-v2"`

## Security Variables

### enable_waf
- **Type**: `bool`
- **Description**: Enable AWS WAF
- **Default**: `true`

### enable_encryption
- **Type**: `bool`
- **Description**: Enable encryption at rest
- **Default**: `true`

## Cost Optimization Variables

### use_nat_gateway
- **Type**: `bool`
- **Description**: Use NAT Gateway (vs NAT Instance)
- **Default**: `true`

### enable_auto_scaling
- **Type**: `bool`
- **Description**: Enable auto-scaling
- **Default**: `true`

