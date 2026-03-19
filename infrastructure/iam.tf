//iam.tf
# VERSIONING 
resource "aws_s3_bucket_versioning" "us_versioning" {
  provider = aws.primary
  bucket   = aws_s3_bucket.bucket_us.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_versioning" "eu_versioning" {
  provider = aws.secondary
  bucket   = aws_s3_bucket.bucket_eu.id

  versioning_configuration {
    status = "Enabled"
  }
}

# IAM ROLE FOR REPLICATION
resource "aws_iam_role" "s3_replication_role" {
  name = "s3-replication-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
      Service = "s3.amazonaws.com" }
      Action = "sts:AssumeRole"
    }]
  })
}

# IAM POLICY
resource "aws_iam_role_policy" "s3_replication_policy" {
  name = "s3-replication-policy"
  role = aws_iam_role.s3_replication_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [

      {
        Effect = "Allow"
        Action = [
          "s3:GetReplicationConfiguration",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.bucket_us.arn
        ]
      },

      {
        Effect = "Allow"
        Action = [
          "s3:GetObjectVersionForReplication",
          "s3:GetObjectVersionAcl",
          "s3:GetObjectVersionTagging"
        ]
        Resource = [
          "${aws_s3_bucket.bucket_us.arn}/*"
        ]
      },

      {
        Effect = "Allow"
        Action = [
          "s3:ReplicateObject",
          "s3:ReplicateDelete",
          "s3:ReplicateTags",
          "s3:ObjectOwnerOverrideToBucketOwner"
        ]
        Resource = [
          "${aws_s3_bucket.bucket_eu.arn}/*"
        ]
      }
    ]
  })
}


# REPLICATION CONFIGURATION
resource "aws_s3_bucket_replication_configuration" "s3_replication" {
  provider = aws.primary
  bucket   = aws_s3_bucket.bucket_us.id
  role     = aws_iam_role.s3_replication_role.arn

  depends_on = [
    aws_s3_bucket_versioning.us_versioning,
    aws_s3_bucket_versioning.eu_versioning
  ]

  rule {
    id     = "replicate-all"
    status = "Enabled"

    delete_marker_replication {
      status = "Enabled"
    }

    filter {}

    destination {
      bucket        = aws_s3_bucket.bucket_eu.arn
      storage_class = "STANDARD"
    }
  }
}

resource "aws_cloudwatch_log_group" "replication_logs_primary" {
  name              = "/aws/s3/replication"
  retention_in_days = 30
  provider          = aws.primary
}

resource "aws_cloudwatch_log_group" "replication_logs_secondary" {
  name              = "/aws/s3/replication"
  retention_in_days = 30
  provider          = aws.secondary
}

# IAM ROLE FOR API GATEWAY TO S3
resource "aws_iam_role" "api_gateway_s3_role" {
  name = "api-gateway-s3-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "apigateway.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "api_s3_policy" {
  name = "api-s3-policy"
  role = aws_iam_role.api_gateway_s3_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action   = ["s3:PutObject"]
      Effect   = "Allow"
      Resource = ["${aws_s3_bucket.bucket_us.arn}/uploads/*"]
    }]
  })
}



