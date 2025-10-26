output "dashboard_url" {
  description = "CloudWatch dashboard URL"
  value       = "https://${var.region}.console.aws.amazon.com/cloudwatch/home?region=${var.region}#dashboards:name=${aws_cloudwatch_dashboard.main.dashboard_name}"
}

output "sns_topic_arn" {
  description = "SNS topic ARN for alarms"
  value       = var.enable_alarm_notifications ? aws_sns_topic.alerts[0].arn : null
}

output "log_delivery_role_arn" {
  description = "IAM role ARN for CloudWatch log delivery"
  value       = aws_iam_role.log_delivery.arn
}

