#region Host
resource "aws_s3_bucket" "host" {
  bucket = var.domain_name
}

resource "aws_s3_bucket_server_side_encryption_configuration" "host" {
  bucket = aws_s3_bucket.host.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "host" {
  bucket = aws_s3_bucket.host.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_ownership_controls" "host" {
  bucket = aws_s3_bucket.host.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_public_access_block" "host" {
  bucket = aws_s3_bucket.host.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# resource "aws_s3_bucket_acl" "host" {
#   depends_on = [
#     aws_s3_bucket_ownership_controls.host,
#     aws_s3_bucket_public_access_block.host,
#   ]

#   bucket = aws_s3_bucket.host.id
#   acl    = "public-read"
# }

resource "aws_s3_bucket_website_configuration" "host" {
  bucket = aws_s3_bucket.host.id

  index_document {
    suffix = var.index_page
  }

  error_document {
    key = var.error_page
  }
}

resource "aws_s3_bucket_policy" "host" {
  bucket     = aws_s3_bucket.host.id
  depends_on = [aws_s3_bucket_public_access_block.host]

  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Sid" : "AllowCloudFrontServicePrincipal",
        "Effect" : "Allow",
        "Principal" : {
          "Service" : "cloudfront.amazonaws.com"
        },
        "Action" : "s3:GetObject",
        "Resource" : "arn:aws:s3:::${aws_s3_bucket.host.id}/*",
        "Condition" : {
          StringEquals : {
            "AWS:SourceArn" = aws_cloudfront_distribution.cdn.arn
          }
        }
      }
    ]
  })
}
#endregion

#region CDN
resource "aws_cloudfront_origin_access_control" "oac" {
  name                              = aws_s3_bucket.host.id
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "cdn" {
  origin {
    # custom_origin_config {
    #   http_port              = "80"
    #   https_port             = "443"
    #   origin_protocol_policy = "http-only"
    #   origin_ssl_protocols   = ["TLSv1", "TLSv1.1", "TLSv1.2"]
    # }

    domain_name              = aws_s3_bucket.host.bucket_regional_domain_name
    origin_id                = var.domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.oac.id
  }

  enabled             = true
  default_root_object = var.index_page

  default_cache_behavior {
    viewer_protocol_policy = "redirect-to-https"
    compress               = true
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]

    target_origin_id = var.domain_name
    min_ttl          = 86400
    default_ttl      = 86400
    max_ttl          = 86400

    forwarded_values {
      query_string = false

      cookies {
        forward = "none"
      }
    }
  }

  aliases = [var.domain_name]

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn = var.acm_cert_arn
    ssl_support_method  = "sni-only"
  }

  # web_acl_id = var.waf_web_acl_id
}
#endregion

resource "aws_route53_record" "domain_name" {
  zone_id = var.hosted_zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.cdn.domain_name
    zone_id                = aws_cloudfront_distribution.cdn.hosted_zone_id
    evaluate_target_health = true
  }
}
