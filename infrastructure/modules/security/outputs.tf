output "alb_security_group_id" {
  description = "Security group ID for ALB"
  value       = aws_security_group.alb.id
}

output "app_security_group_id" {
  description = "Security group ID for application services"
  value       = aws_security_group.app.id
}

output "rds_security_group_id" {
  description = "Security group ID for RDS"
  value       = aws_security_group.rds.id
}

output "redis_security_group_id" {
  description = "Security group ID for Redis"
  value       = aws_security_group.redis.id
}

output "waf_web_acl_id" {
  description = "WAF Web ACL ID"
  value       = var.enable_waf ? aws_wafv2_web_acl.main[0].id : null
}

output "waf_web_acl_arn" {
  description = "WAF Web ACL ARN"
  value       = var.enable_waf ? aws_wafv2_web_acl.main[0].arn : null
}

output "acm_certificate_arn" {
  description = "ACM certificate ARN"
  value       = var.certificate_domain_name != "" ? aws_acm_certificate.main[0].arn : null
}

output "cloudfront_certificate_arn" {
  description = "ACM certificate ARN for CloudFront (us-east-1)"
  value       = var.certificate_domain_name != "" ? aws_acm_certificate.cloudfront[0].arn : null
}

output "secrets_arns" {
  description = "ARNs of AWS Secrets Manager secrets"
  value = {
    app_secrets    = aws_secretsmanager_secret.app_secrets.arn
    db_credentials = aws_secretsmanager_secret.db_credentials.arn
    bedrock_keys   = aws_secretsmanager_secret.bedrock_keys.arn
  }
}

