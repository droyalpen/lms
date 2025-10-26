# CloudWatch Dashboard
resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.name_prefix}-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/ECS", "CPUUtilization", "ClusterName", "${var.name_prefix}-cluster", "ServiceName", "${var.name_prefix}-app-service"],
            ["AWS/ECS", "MemoryUtilization", "ClusterName", "${var.name_prefix}-cluster", "ServiceName", "${var.name_prefix}-app-service"]
          ]
          period = 300
          stat   = "Average"
          region = var.region
          title  = "ECS Service Metrics"
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/ApplicationELB", "TargetResponseTime", "LoadBalancer", "app/lb"],
            ["AWS/ApplicationELB", "RequestCount", "LoadBalancer", "app/lb"]
          ]
          period = 300
          stat   = "Average"
          region = var.region
          title  = "Load Balancer Metrics"
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", "${var.name_prefix}-db"],
            ["AWS/RDS", "DatabaseConnections", "DBInstanceIdentifier", "${var.name_prefix}-db"]
          ]
          period = 300
          stat   = "Average"
          region = var.region
          title  = "RDS Metrics"
        }
      }
    ]
  })
}

# SNS Topic for Alarms
resource "aws_sns_topic" "alerts" {
  count = var.enable_alarm_notifications ? 1 : 0
  name  = "${var.name_prefix}-alerts"

  tags = var.tags
}

resource "aws_sns_topic_subscription" "email" {
  count = var.enable_alarm_notifications && length(var.sns_topic_emails) > 0 ? length(var.sns_topic_emails) : 0

  topic_arn = aws_sns_topic.alerts[0].arn
  protocol  = "email"
  endpoint  = var.sns_topic_emails[count.index]
}

# CloudWatch Alarms
resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  alarm_name          = "${var.name_prefix}-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "This metric monitors ECS CPU utilization"
  alarm_actions       = var.enable_alarm_notifications ? [aws_sns_topic.alerts[0].arn] : []

  dimensions = {
    ClusterName = "${var.name_prefix}-cluster"
    ServiceName = "${var.name_prefix}-app-service"
  }

  tags = var.tags
}

resource "aws_cloudwatch_metric_alarm" "high_memory" {
  alarm_name          = "${var.name_prefix}-high-memory"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "MemoryUtilization"
  namespace           = "AWS/ECS"
  period              = "300"
  statistic           = "Average"
  threshold           = "85"
  alarm_description   = "This metric monitors ECS memory utilization"
  alarm_actions       = var.enable_alarm_notifications ? [aws_sns_topic.alerts[0].arn] : []

  dimensions = {
    ClusterName = "${var.name_prefix}-cluster"
    ServiceName = "${var.name_prefix}-app-service"
  }

  tags = var.tags
}

resource "aws_cloudwatch_metric_alarm" "db_high_cpu" {
  alarm_name          = "${var.name_prefix}-db-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "This metric monitors RDS CPU utilization"
  alarm_actions       = var.enable_alarm_notifications ? [aws_sns_topic.alerts[0].arn] : []

  dimensions = {
    DBInstanceIdentifier = "${var.name_prefix}-db"
  }

  tags = var.tags
}

# IAM Role for Log Delivery
resource "aws_iam_role" "log_delivery" {
  name = "${var.name_prefix}-log-delivery"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "logs.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "log_delivery" {
  role       = aws_iam_role.log_delivery.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/CloudWatchLogsDeliveryRole"
}

