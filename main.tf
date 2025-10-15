terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # Change this to your preferred region
}

# Create IAM role for Lambda function
resource "aws_iam_role" "lambda_role" {
  name = "hello-jean-terraform-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# Attach basic execution role policy to Lambda role
resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
  role       = aws_iam_role.lambda_role.name
}

# Create Lambda function
resource "aws_lambda_function" "hello_jean_terraform" {
  filename         = "lambda/lambda-deployment.zip"
  function_name    = "hello-jean-terraform"
  role            = aws_iam_role.lambda_role.arn
  handler         = "dist/index.handler"
  runtime         = "nodejs20.x"
  timeout         = 30

  source_code_hash = filebase64sha256("lambda/lambda-deployment.zip")

  depends_on = [
    aws_iam_role_policy_attachment.lambda_basic_execution,
  ]
}

# Create API Gateway REST API
resource "aws_api_gateway_rest_api" "hello_api" {
  name        = "hello-jean-terraform-api"
  description = "API Gateway for Hello Jean Terraform Lambda"
}

# Create API Gateway resource
resource "aws_api_gateway_resource" "hello_resource" {
  rest_api_id = aws_api_gateway_rest_api.hello_api.id
  parent_id   = aws_api_gateway_rest_api.hello_api.root_resource_id
  path_part   = "hello"
}

# Create API Gateway method
resource "aws_api_gateway_method" "hello_method" {
  rest_api_id   = aws_api_gateway_rest_api.hello_api.id
  resource_id   = aws_api_gateway_resource.hello_resource.id
  http_method   = "GET"
  authorization = "NONE"
}

# Create API Gateway integration
resource "aws_api_gateway_integration" "hello_integration" {
  rest_api_id = aws_api_gateway_rest_api.hello_api.id
  resource_id = aws_api_gateway_resource.hello_resource.id
  http_method = aws_api_gateway_method.hello_method.http_method

  integration_http_method = "POST"
  type                   = "AWS_PROXY"
  uri                    = aws_lambda_function.hello_jean_terraform.invoke_arn
}

# Create API Gateway deployment
resource "aws_api_gateway_deployment" "hello_deployment" {
  depends_on = [
    aws_api_gateway_integration.hello_integration,
  ]

  rest_api_id = aws_api_gateway_rest_api.hello_api.id
  stage_name  = "prod"
}

# Grant API Gateway permission to invoke Lambda
resource "aws_lambda_permission" "api_gateway_lambda" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.hello_jean_terraform.function_name
  principal     = "apigateway.amazonaws.com"

  source_arn = "${aws_api_gateway_rest_api.hello_api.execution_arn}/*/*"
}

# Output the API endpoint
output "api_endpoint" {
  description = "API Gateway endpoint URL"
  value       = "${aws_api_gateway_deployment.hello_deployment.invoke_url}/hello"
}

output "lambda_function_name" {
  description = "Name of the Lambda function"
  value       = aws_lambda_function.hello_jean_terraform.function_name
}
