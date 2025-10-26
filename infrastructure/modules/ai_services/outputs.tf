output "bedrock_role_arn" {
  description = "IAM role ARN for Bedrock access"
  value       = aws_iam_role.bedrock_access.arn
}

output "bedrock_role_name" {
  description = "IAM role name for Bedrock access"
  value       = aws_iam_role.bedrock_access.name
}

