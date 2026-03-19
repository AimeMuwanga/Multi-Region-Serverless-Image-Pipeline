//s3.tf
resource "aws_s3_bucket" "bucket_us" {
  provider = aws.primary
  bucket   = "my-pipeline-us-east-1"
}

resource "aws_s3_bucket" "bucket_eu" {
  provider = aws.secondary
  bucket   = "my-pipeline-eu-west-1"
}


resource "aws_s3control_multi_region_access_point" "global_entry" {
  details {
    name = "image-pipeline-global-endpoint"

    region {
      bucket = aws_s3_bucket.bucket_us.id
    }

    region {
      bucket = aws_s3_bucket.bucket_eu.id
    }
  }
}

resource "aws_s3_bucket_notification" "bucket_notification_us" {
  provider = aws.primary
  bucket   = aws_s3_bucket.bucket_us.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.processor_us.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "uploads/"
  }
}

resource "aws_s3_bucket_notification" "bucket_notification_eu" {
  provider = aws.secondary
  bucket   = aws_s3_bucket.bucket_eu.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.processor_eu.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "uploads/"
  }
}

resource "aws_s3_bucket_replication_configuration" "replication_us_to_eu" {
  provider = aws.primary
  bucket   = aws_s3_bucket.bucket_us.id
  role     = aws_iam_role.s3_replication_role.arn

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

resource "aws_lambda_permission" "allow_s3_us" {
  provider      = aws.primary
  statement_id  = "AllowExecutionFromS3US"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.processor_us.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.bucket_us.arn
}

resource "aws_lambda_permission" "allow_s3_eu" {
  provider      = aws.secondary
  statement_id  = "AllowExecutionFromS3EU"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.processor_eu.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.bucket_eu.arn
}

resource "aws_s3_bucket_versioning" "us" {
  provider = aws.primary
  bucket   = aws_s3_bucket.bucket_us.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_versioning" "eu" {
  provider = aws.secondary
  bucket   = aws_s3_bucket.bucket_eu.id

  versioning_configuration {
    status = "Enabled"
  }
}
