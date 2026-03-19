//outputs.tf
output "primary_bucket_name" {
  value = aws_s3_bucket.bucket_us.id
}

output "secondary_bucket_name" {
  value = aws_s3_bucket.bucket_eu.id
}

output "replication_role_arn" {
  value = aws_iam_role.s3_replication_role.arn
}

output "global_upload_alias" {
  description = "The global alias to use for image uploads"
  value       = aws_s3control_multi_region_access_point.global_entry.alias
}

output "api_url" {
  value = "https://${aws_api_gateway_rest_api.image_api.id}.execute-api.us-east-1.amazonaws.com/prod/upload"
}
