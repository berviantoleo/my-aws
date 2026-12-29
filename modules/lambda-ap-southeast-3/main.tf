terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.0"
    }
  }
}

# ---------------------------------------------------------------------------
# IAM
# ---------------------------------------------------------------------------

resource "aws_iam_role" "ec2_monitor" {
  name        = "EC2Monitor"
  description = "Allows Lambda functions to call AWS services on your behalf."
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_policy" "ec2_monitor" {
  name = "EC2Monitor"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "VisualEditor0"
        Effect   = "Allow"
        Action   = ["ec2:Start*", "ec2:Stop*"]
        Resource = "*"
      },
      {
        Sid      = "VisualEditor1"
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:CreateLogGroup", "logs:PutLogEvents"]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Sid    = "VisualEditor2"
        Effect = "Allow"
        Action = "ec2:DescribeInstances"
        Resource = [
          "arn:aws:ec2:ap-southeast-3:092318301320:instance/i-01f5a7f360f6f865d",
          "arn:aws:ec2:ap-southeast-3:092318301320:instance/i-07ded7af258b8ca96",
          "arn:aws:ec2:ap-southeast-3:092318301320:instance/i-02cc6d351d7c8bc19",
        ]
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ec2_monitor" {
  role       = aws_iam_role.ec2_monitor.name
  policy_arn = aws_iam_policy.ec2_monitor.arn
}

# ---------------------------------------------------------------------------
# statusServer
# ---------------------------------------------------------------------------

data "archive_file" "status_server" {
  type        = "zip"
  source_dir  = "${path.module}/src/statusServer"
  output_path = "${path.module}/.build/statusServer.zip"
}

resource "aws_lambda_function" "status_server" {
  function_name    = "statusServer"
  role             = aws_iam_role.ec2_monitor.arn
  runtime          = "nodejs24.x"
  handler          = "index.handler"
  memory_size      = 256
  timeout          = 3
  architectures    = ["x86_64"]
  filename         = data.archive_file.status_server.output_path
  source_code_hash = data.archive_file.status_server.output_base64sha256
}

resource "aws_lambda_function_url" "status_server" {
  function_name      = aws_lambda_function.status_server.function_name
  authorization_type = "NONE"

  cors {
    allow_origins = ["*"]
  }
}

resource "aws_lambda_permission" "status_server_url" {
  statement_id           = "FunctionURLAllowPublicAccess"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.status_server.function_name
  principal              = "*"
  function_url_auth_type = "NONE"
}

# ---------------------------------------------------------------------------
# StartEC2Minecraft
# ---------------------------------------------------------------------------

data "archive_file" "start_ec2_minecraft" {
  type        = "zip"
  source_dir  = "${path.module}/src/StartEC2Minecraft"
  output_path = "${path.module}/.build/StartEC2Minecraft.zip"
}

resource "aws_lambda_function" "start_ec2_minecraft" {
  function_name    = "StartEC2Minecraft"
  role             = aws_iam_role.ec2_monitor.arn
  runtime          = "python3.14"
  handler          = "lambda_function.lambda_handler"
  memory_size      = 128
  timeout          = 3
  architectures    = ["x86_64"]
  filename         = data.archive_file.start_ec2_minecraft.output_path
  source_code_hash = data.archive_file.start_ec2_minecraft.output_base64sha256
}

resource "aws_lambda_function_url" "start_ec2_minecraft" {
  function_name      = aws_lambda_function.start_ec2_minecraft.function_name
  authorization_type = "NONE"

  cors {
    allow_credentials = true
    allow_methods     = ["POST"]
    allow_origins     = ["*"]
  }
}

resource "aws_lambda_permission" "start_ec2_minecraft_url" {
  statement_id           = "FunctionURLAllowPublicAccess"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.start_ec2_minecraft.function_name
  principal              = "*"
  function_url_auth_type = "NONE"
}

# ---------------------------------------------------------------------------
# StopEC2Minecraft
# ---------------------------------------------------------------------------

data "archive_file" "stop_ec2_minecraft" {
  type        = "zip"
  source_dir  = "${path.module}/src/StopEC2Minecraft"
  output_path = "${path.module}/.build/StopEC2Minecraft.zip"
}

resource "aws_lambda_function" "stop_ec2_minecraft" {
  function_name    = "StopEC2Minecraft"
  role             = aws_iam_role.ec2_monitor.arn
  runtime          = "python3.14"
  handler          = "lambda_function.lambda_handler"
  memory_size      = 128
  timeout          = 3
  architectures    = ["x86_64"]
  filename         = data.archive_file.stop_ec2_minecraft.output_path
  source_code_hash = data.archive_file.stop_ec2_minecraft.output_base64sha256
}

resource "aws_lambda_permission" "stop_ec2_minecraft_events" {
  statement_id  = "lambda-2e8c6e22-2551-4e06-bdcb-3ffbc1a5c2f2"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.stop_ec2_minecraft.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.stop_ec2_instances.arn
}

# ---------------------------------------------------------------------------
# EventBridge: StopEC2Instances -> StopEC2Minecraft
# ---------------------------------------------------------------------------

resource "aws_cloudwatch_event_rule" "stop_ec2_instances" {
  name                = "StopEC2Instances"
  schedule_expression = "cron(0 19 * * ? *)"
  state               = "ENABLED"

  tags = {
    env = "dev"
  }
}

resource "aws_cloudwatch_event_target" "stop_ec2_instances" {
  rule      = aws_cloudwatch_event_rule.stop_ec2_instances.name
  target_id = "606cjikw8kim49u7rn7k"
  arn       = aws_lambda_function.stop_ec2_minecraft.arn
}