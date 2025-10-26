# S3 Bucket for application storage
resource "aws_s3_bucket" "app_storage" {
  bucket = "${var.name_prefix}-storage"

  tags = merge(
    var.tags,
    {
      Name = "${var.name_prefix}-storage"
    }
  )
}

# S3 Bucket Versioning
resource "aws_s3_bucket_versioning" "app_storage" {
  count  = var.enable_versioning ? 1 : 0
  bucket = aws_s3_bucket.app_storage.id

  versioning_configuration {
    status = "Enabled"
  }
}

# S3 Bucket Encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "app_storage" {
  count  = var.enable_encryption ? 1 : 0
  bucket = aws_s3_bucket.app_storage.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# S3 Bucket Public Access Block
resource "aws_s3_bucket_public_access_block" "app_storage" {
  bucket = aws_s3_bucket.app_storage.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# S3 Bucket Policy for CloudFront
resource "aws_s3_bucket_policy" "app_storage" {
  count  = var.enable_cloudfront ? 1 : 0
  bucket = aws_s3_bucket.app_storage.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudFrontServicePrincipal"
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.app_storage.arn}/*"
        Condition = {
          StringEquals = {
            AWS = "${aws_cloudfront_origin_access_identity.app_storage[0].iam_arn}"
          }
        }
      }
    ]
  })
}

# CloudFront Origin Access Identity
resource "aws_cloudfront_origin_access_identity" "app_storage" {
  count    = var.enable_cloudfront ? 1 : 0
  comment = "${var.name_prefix} OAI"
}

# CloudFront Distribution
resource "aws_cloudfront_distribution" "app_storage" {
  count   = var.enable_cloudfront ? 1 : 0
  comment = "${var.name_prefix} CloudFront Distribution"
  enabled = true

  origin {
    domain_name = aws_s3_bucket.app_storage.bucket_regional_domain_name
    origin_id   = "S3-${aws_s3_bucket.app_storage.bucket}"

    s3_origin_config {
      origin_access_identity = aws_cloudfront_origin_access_identity.app_storage[0].cloudfront_access_identity_path
    }
  }

  default_cache_behavior {
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    target_origin_id       = "S3-${aws_s3_bucket.app_storage.bucket}"
    viewer_protocol_policy = "redirect-to-https"

    forwarded_values {
      query_string = false

      cookies {
        forward = "none"
      }
    }

    min_ttl     = 0
    default_ttl = 3600
    max_ttl     = 86400

    compress = true
  }

  price_class = "PriceClass_100"

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = var.acm_certificate_arn == null
    acm_certificate_arn            = var.acm_certificate_arn
    ssl_support_method            = var.acm_certificate_arn != null ? "sni-only" : null
    minimum_protocol_version      = var.acm_certificate_arn != null ? "TLSv1.2_2021" : null
  }

  logging_config {
    bucket          = aws_s3_bucket.logs[0].bucket_domain_name
    prefix          = "cloudfront/"
    include_cookies = false
  }

  depends_on = [
    aws_s3_bucket.logs
  ]

  tags = var.tags
}

# S3 Bucket for CloudFront logs
resource "aws_s3_bucket" "logs" {
  count  = var.enable_cloudfront ? 1 : 0
  bucket = "${var.name_prefix}-cloudfront-logs"

  tags = merge(
    var.tags,
    {
      Name = "${var.name_prefix}-cloudfront-logs"
    }
  )
}

resource "aws_s3_bucket_public_access_block" "logs" {
  count  = var.enable_cloudfront ? 1 : 0
  bucket = aws_s3_bucket.logs[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_policy" "logs" {
  count  = var.enable_cloudfront ? 1 : 0
  bucket = aws_s3_bucket.logs[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.logs[0].arn}/*"
      }
    ]
  })
}

