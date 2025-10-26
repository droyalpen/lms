# Infrastructure Architecture

## Overview

The AI-powered LMS platform infrastructure is built on AWS using a modular, scalable architecture.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                        CloudFront CDN                            │
│                         (Optional)                              │
└────────────────────────────┬────────────────────────────────────┘
                             │
┌────────────────────────────▼────────────────────────────────────┐
│                   Application Load Balancer                      │
│                         + AWS WAF                                │
└────────────────────────────┬────────────────────────────────────┘
                             │
┌────────────────────────────▼────────────────────────────────────┐
│                    ECS Cluster (Fargate)                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │   App Tasks  │  │   App Tasks  │  │   App Tasks  │          │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘          │
│         │                 │                  │                  │
│         └─────────────────┼──────────────────┘                  │
│                           │                                     │
└───────────────────────────┼─────────────────────────────────────┘
                            │
          ┌─────────────────┼─────────────────┐
          │                 │                 │
┌─────────▼────────┐ ┌──────▼───────┐ ┌──────▼─────┐
│  Amazon RDS      │ │ ElastiCache  │ │ Amazon S3  │
│  (PostgreSQL)    │ │  (Redis)     │ │ (Storage)  │
└──────────────────┘ └──────────────┘ └────────────┘
          │
          └─────────────┬──────────────────────┐
                        │                      │
              ┌─────────▼───────┐   ┌─────────▼─────────┐
              │ AWS Bedrock     │   │ Secrets Manager   │
              │ (AI Services)   │   │ (Credentials)     │
              └─────────────────┘   └───────────────────┘

       ┌──────────────────────────────────────────┐
       │    CloudWatch + CloudWatch Logs          │
       │    (Monitoring & Logging)                │
       └──────────────────────────────────────────┘
```

## Components

### Networking

- **VPC**: Isolated network environment with public and private subnets
- **Public Subnets**: Internet-facing resources (ALB, NAT Gateway)
- **Private Subnets**: Internal resources (ECS tasks, RDS, Redis)
- **NAT Gateway**: Provides outbound internet access for private resources
- **Internet Gateway**: Enables communication with the internet
- **VPC Flow Logs**: Network traffic logging for security analysis

### Compute

- **ECS Fargate**: Serverless container platform for running application containers
- **Auto Scaling**: Automatically adjusts the number of tasks based on CPU/memory utilization
- **Application Load Balancer**: Distributes incoming traffic across multiple tasks
- **Target Groups**: Health checks and traffic routing

### Database

- **Amazon RDS PostgreSQL**: Primary relational database for application data
- **Multi-AZ** (Production): High availability with automatic failover
- **Automated Backups**: Point-in-time recovery and daily snapshots
- **Performance Insights**: Database performance monitoring
- **Encryption**: Data encrypted at rest using AWS KMS

### Caching

- **Amazon ElastiCache Redis**: In-memory caching for session storage and frequently accessed data
- Improves application performance and reduces database load

### Storage

- **Amazon S3**: Object storage for files, media, and documents
- **CloudFront**: Content delivery network for global content distribution
- **Versioning**: Track and recover previous versions of objects
- **Lifecycle Policies**: Automatic transition to cost-effective storage classes

### AI Services

- **AWS Bedrock**: Foundation models for AI-powered features
- Supports Claude and other generative AI models
- Secure, managed AI service with logging

### Security

- **AWS WAF**: Web application firewall protection
- **Security Groups**: Network-level firewall rules
- **IAM Roles**: Least privilege access control
- **Secrets Manager**: Secure storage of credentials and API keys
- **Encryption**: Data encrypted in transit (TLS) and at rest (KMS)
- **VPC Isolation**: Private subnets prevent direct internet access

### Monitoring & Logging

- **CloudWatch**: Metrics, logs, and alarms
- **CloudWatch Dashboards**: Visual monitoring of key metrics
- **SNS Alerts**: Email notifications for critical alarms
- **ECS Insights**: Container performance monitoring
- **RDS Performance Insights**: Database performance analysis
- **VPC Flow Logs**: Network traffic analysis

## Network Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                          VPC                                 │
│  CIDR: 10.0.0.0/16                                          │
│                                                              │
│  ┌─────────────────────────────────────────────────────┐   │
│  │              Public Subnets                          │   │
│  │  10.0.1.0/24 (AZ-1a)    10.0.2.0/24 (AZ-1b)         │   │
│  │  ┌────────────┐          ┌────────────┐            │   │
│  │  │  ALB       │          │ NAT Gateway│            │   │
│  │  └────────────┘          └────────────┘            │   │
│  │                                                     │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                              │
│  ┌─────────────────────────────────────────────────────┐   │
│  │              Private Subnets                         │   │
│  │  10.0.10.0/24 (AZ-1a)   10.0.20.0/24 (AZ-1b)       │   │
│  │  ┌────────────┐          ┌────────────┐            │   │
│  │  │ ECS Tasks │          │ ECS Tasks  │            │   │
│  │  └────────────┘          └────────────┘            │   │
│  │  ┌────────────┐                                     │   │
│  │  │ RDS (PG)   │                                     │   │
│  │  └────────────┘                                     │   │
│  │  ┌────────────┐                                     │   │
│  │  │ Redis      │                                     │   │
│  │  └────────────┘                                     │   │
│  └─────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

## Security Layers

1. **Network Security**
   - VPC isolation
   - Security groups for network-level filtering
   - Private subnets for sensitive resources
   - VPC Flow Logs for traffic monitoring

2. **Application Security**
   - AWS WAF for DDoS and OWASP Top 10 protection
   - HTTPS/TLS encryption
   - Secrets Manager for credential management

3. **Data Security**
   - Encryption at rest (KMS)
   - Encryption in transit (TLS)
   - Backup encryption
   - Database access restricted to application layer

4. **Identity & Access**
   - IAM roles with least privilege
   - Separate roles for execution and task permissions
   - MFA recommended for administrative access

## High Availability

- **Multi-AZ Deployment** (Production): Resources spread across multiple availability zones
- **Auto Scaling**: Automatic horizontal scaling based on demand
- **Load Balancing**: Traffic distribution across multiple healthy instances
- **Database Backups**: Automated backups with point-in-time recovery
- **Health Checks**: Automatic replacement of unhealthy instances

## Cost Optimization

- **Dev Environment**: Single NAT Gateway, smaller instances, minimal backups
- **Prod Environment**: Multi-AZ, larger instances, comprehensive backups
- **Auto Scaling**: Pay only for what you use
- **Reserved Instances**: Consider for production RDS for cost savings
- **S3 Lifecycle**: Automatic transition to cost-effective storage classes

## Scaling Strategy

### Horizontal Scaling
- ECS tasks scale based on CPU/memory metrics
- Application Load Balancer distributes traffic
- Read replicas for RDS (can be added)

### Vertical Scaling
- Upgrade instance types as needed
- Increase storage allocation
- Adjust CPU/memory for ECS tasks

## Disaster Recovery

- **Backups**: Daily automated RDS snapshots
- **Multi-AZ**: Automatic failover in production
- **Point-in-Time Recovery**: Restore to any point within backup retention period
- **Cross-Region Backup**: Can be configured for additional redundancy

## Compliance & Governance

- **CloudTrail**: API logging for audit trails
- **Config**: Resource configuration monitoring
- **Tagging**: Consistent resource tagging for cost allocation
- **IAM Policies**: Enforced access controls

