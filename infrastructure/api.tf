//api.tf
resource "aws_api_gateway_rest_api" "image_api" {
  provider    = aws.primary
  name        = "ImageUploadAPI"
  description = "Serverless Image Upload API"

  binary_media_types = [
    "image/jpeg",
    "image/png"
  ]
}

resource "aws_api_gateway_resource" "upload_resource" {
  rest_api_id = aws_api_gateway_rest_api.image_api.id
  parent_id   = aws_api_gateway_rest_api.image_api.root_resource_id
  path_part   = "upload"
}

resource "aws_api_gateway_resource" "object_resource" {
  rest_api_id = aws_api_gateway_rest_api.image_api.id
  parent_id   = aws_api_gateway_resource.upload_resource.id
  path_part   = "{object}"
}

resource "aws_api_gateway_method" "put_image" {
  rest_api_id   = aws_api_gateway_rest_api.image_api.id
  resource_id   = aws_api_gateway_resource.object_resource.id
  http_method   = "PUT"
  authorization = "NONE"

  request_parameters = {
    "method.request.path.object" = true
  }
}

resource "aws_api_gateway_integration" "s3_upload" {
  provider                = aws.primary
  rest_api_id             = aws_api_gateway_rest_api.image_api.id
  resource_id             = aws_api_gateway_resource.object_resource.id
  http_method             = aws_api_gateway_method.put_image.http_method
  integration_http_method = "PUT"
  type                    = "AWS"

  uri = "arn:aws:apigateway:us-east-1:s3:path/${aws_s3_bucket.bucket_us.id}/uploads/{object}"

  credentials = aws_iam_role.api_gateway_s3_role.arn

  request_parameters = {
    "integration.request.path.object" = "method.request.path.object"
  }
}

resource "aws_api_gateway_method_response" "response_200" {
  rest_api_id = aws_api_gateway_rest_api.image_api.id
  resource_id = aws_api_gateway_resource.object_resource.id
  http_method = aws_api_gateway_method.put_image.http_method
  status_code = "200"
}

resource "aws_api_gateway_integration_response" "integration_response_200" {
  rest_api_id = aws_api_gateway_rest_api.image_api.id
  resource_id = aws_api_gateway_resource.object_resource.id
  http_method = aws_api_gateway_method.put_image.http_method
  status_code = aws_api_gateway_method_response.response_200.status_code
}

resource "aws_api_gateway_deployment" "deployment" {
  rest_api_id = aws_api_gateway_rest_api.image_api.id

  depends_on = [
    aws_api_gateway_integration.s3_upload
  ]
}

resource "aws_api_gateway_stage" "prod" {
  rest_api_id   = aws_api_gateway_rest_api.image_api.id
  deployment_id = aws_api_gateway_deployment.deployment.id
  stage_name    = "prod"
}
