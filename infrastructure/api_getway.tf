
# US API GATEWAY
########################################

resource "aws_api_gateway_rest_api" "image_api_us" {
  provider    = aws.primary
  name        = "ImageUploadAPI-US"
  description = "Serverless Image Upload Gateway"
}

resource "aws_api_gateway_resource" "upload_resource_us" {
  provider    = aws.primary
  rest_api_id = aws_api_gateway_rest_api.image_api_us.id
  parent_id   = aws_api_gateway_rest_api.image_api_us.root_resource_id
  path_part   = "upload"
}

resource "aws_api_gateway_resource" "object_resource_us" {
  provider    = aws.primary
  rest_api_id = aws_api_gateway_rest_api.image_api_us.id
  parent_id   = aws_api_gateway_resource.upload_resource_us.id
  path_part   = "{object}"
}

resource "aws_api_gateway_method" "get_object_us" {
  provider      = aws.primary
  rest_api_id   = aws_api_gateway_rest_api.image_api_us.id
  resource_id   = aws_api_gateway_resource.object_resource_us.id
  http_method   = "GET"
  authorization = "NONE"

  request_parameters = {
    "method.request.path.object" = true
  }
}

resource "aws_api_gateway_integration" "s3_get_us" {
  provider                = aws.primary
  rest_api_id             = aws_api_gateway_rest_api.image_api_us.id
  resource_id             = aws_api_gateway_resource.object_resource_us.id
  http_method             = aws_api_gateway_method.get_object_us.http_method
  integration_http_method = "GET"
  type                    = "AWS"

  uri = "arn:aws:apigateway:us-east-1:s3:path/${aws_s3_bucket.bucket_us.id}/uploads/{object}"

  credentials = aws_iam_role.api_gateway_s3_role.arn

  request_parameters = {
    "integration.request.path.object" = "method.request.path.object"
  }
}

resource "aws_api_gateway_deployment" "deployment_us" {
  provider    = aws.primary
  rest_api_id = aws_api_gateway_rest_api.image_api_us.id

  depends_on = [
    aws_api_gateway_integration.s3_get_us
  ]
}

resource "aws_api_gateway_stage" "stage_us" {
  provider      = aws.primary
  rest_api_id   = aws_api_gateway_rest_api.image_api_us.id
  deployment_id = aws_api_gateway_deployment.deployment_us.id
  stage_name    = "prod"
}


# EU API GATEWAY
########################################

resource "aws_api_gateway_rest_api" "image_api_eu" {
  provider    = aws.secondary
  name        = "ImageUploadAPI-EU"
  description = "Serverless Image Upload Gateway"
}

resource "aws_api_gateway_resource" "upload_resource_eu" {
  provider    = aws.secondary
  rest_api_id = aws_api_gateway_rest_api.image_api_eu.id
  parent_id   = aws_api_gateway_rest_api.image_api_eu.root_resource_id
  path_part   = "upload"
}

resource "aws_api_gateway_resource" "object_resource_eu" {
  provider    = aws.secondary
  rest_api_id = aws_api_gateway_rest_api.image_api_eu.id
  parent_id   = aws_api_gateway_resource.upload_resource_eu.id
  path_part   = "{object}"
}

resource "aws_api_gateway_method" "get_object_eu" {
  provider      = aws.secondary
  rest_api_id   = aws_api_gateway_rest_api.image_api_eu.id
  resource_id   = aws_api_gateway_resource.object_resource_eu.id
  http_method   = "GET"
  authorization = "NONE"

  request_parameters = {
    "method.request.path.object" = true
  }
}

resource "aws_api_gateway_integration" "s3_get_eu" {
  provider                = aws.secondary
  rest_api_id             = aws_api_gateway_rest_api.image_api_eu.id
  resource_id             = aws_api_gateway_resource.object_resource_eu.id
  http_method             = aws_api_gateway_method.get_object_eu.http_method
  integration_http_method = "GET"
  type                    = "AWS"

  uri = "arn:aws:apigateway:eu-west-1:s3:path/${aws_s3_bucket.bucket_eu.id}/uploads/{object}"

  credentials = aws_iam_role.api_gateway_s3_role.arn

  request_parameters = {
    "integration.request.path.object" = "method.request.path.object"
  }
}

resource "aws_api_gateway_deployment" "deployment_eu" {
  provider    = aws.secondary
  rest_api_id = aws_api_gateway_rest_api.image_api_eu.id

  depends_on = [
    aws_api_gateway_integration.s3_get_eu
  ]
}

resource "aws_api_gateway_stage" "stage_eu" {
  provider      = aws.secondary
  rest_api_id   = aws_api_gateway_rest_api.image_api_eu.id
  deployment_id = aws_api_gateway_deployment.deployment_eu.id
  stage_name    = "prod"
}


