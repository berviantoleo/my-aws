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

resource "aws_iam_role" "iam_for_lambda" {
  name = "iam_for_lambda"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = ""
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "lambda_custom" {
  name = "lambda-custom"
  role = aws_iam_role.iam_for_lambda.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "dynamodb:DescribeTable",
          "dynamodb:GetRecords",
          "dynamodb:GetShardIterator",
          "dynamodb:ListTables",
          "dynamodb:Scan",
          "dynamodb:Query",
          "dynamodb:BatchWriteItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:DeleteItem",
        ]
        Resource = ["*"]
      },
    ]
  })
}

resource "aws_iam_role" "durable_function" {
  name = "durable-function-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "durable_function_basic" {
  role       = aws_iam_role.durable_function.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicDurableExecutionRolePolicy"
}

resource "aws_iam_role" "app_runner" {
  name        = "AppRunner"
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

resource "aws_iam_policy" "app_runner_resumer" {
  name = "AppRunnerResumer"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "VisualEditor0"
      Effect = "Allow"
      Action = [
        "apprunner:PauseService",
        "apprunner:DescribeService",
        "apprunner:ResumeService",
        "apprunner:ListServices",
      ]
      Resource = "*"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "app_runner_resumer" {
  role       = aws_iam_role.app_runner.name
  policy_arn = aws_iam_policy.app_runner_resumer.arn
}

# ---------------------------------------------------------------------------
# lambda_container_demo (container image)
# ---------------------------------------------------------------------------

resource "aws_lambda_function" "lambda_container_demo" {
  function_name = "lambda_container_demo"
  role          = aws_iam_role.iam_for_lambda.arn
  package_type  = "Image"
  image_uri     = "092318301320.dkr.ecr.ap-southeast-1.amazonaws.com/lambda-sharp:main"
  memory_size   = 128
  timeout       = 60
  architectures = ["x86_64"]

  tracing_config {
    mode = "Active"
  }

  tags = {
    env = "dev"
  }
}

resource "aws_lambda_function_url" "lambda_container_demo" {
  function_name      = aws_lambda_function.lambda_container_demo.function_name
  authorization_type = "NONE"

  cors {
    allow_credentials = true
    allow_headers     = ["date", "keep-alive"]
    allow_methods     = ["*"]
    allow_origins     = ["*"]
    expose_headers    = ["date", "keep-alive"]
    max_age           = 300
  }
}

resource "aws_lambda_permission" "lambda_container_demo_url" {
  statement_id           = "FunctionURLAllowPublicAccess"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.lambda_container_demo.function_name
  principal              = "*"
  function_url_auth_type = "NONE"
}

# ---------------------------------------------------------------------------
# myDurableFunction
# ---------------------------------------------------------------------------

data "archive_file" "my_durable_function" {
  type        = "zip"
  source_dir  = "${path.module}/src/myDurableFunction"
  output_path = "${path.module}/.build/myDurableFunction.zip"
}

resource "aws_lambda_function" "my_durable_function" {
  function_name    = "myDurableFunction"
  role             = aws_iam_role.durable_function.arn
  runtime          = "nodejs24.x"
  handler          = "index.handler"
  memory_size      = 512
  timeout          = 30
  architectures    = ["x86_64"]
  filename         = data.archive_file.my_durable_function.output_path
  source_code_hash = data.archive_file.my_durable_function.output_base64sha256

  durable_config {
    execution_timeout = 900
    retention_period  = 7
  }

  logging_config {
    log_format            = "JSON"
    application_log_level = "INFO"
    system_log_level      = "INFO"
  }
}

# ---------------------------------------------------------------------------
# turnOffAppRunner
# ---------------------------------------------------------------------------

data "archive_file" "turn_off_app_runner" {
  type        = "zip"
  source_dir  = "${path.module}/src/turnOffAppRunner"
  output_path = "${path.module}/.build/turnOffAppRunner.zip"
}

resource "aws_lambda_function" "turn_off_app_runner" {
  function_name    = "turnOffAppRunner"
  role             = aws_iam_role.app_runner.arn
  runtime          = "nodejs24.x"
  handler          = "index.handler"
  memory_size      = 128
  timeout          = 3
  architectures    = ["x86_64"]
  filename         = data.archive_file.turn_off_app_runner.output_path
  source_code_hash = data.archive_file.turn_off_app_runner.output_base64sha256

  tags = {
    Env = "dev"
  }
}

resource "aws_lambda_permission" "turn_off_app_runner_events" {
  statement_id  = "lambda-2848c2b6-02cc-48f0-9ada-b857dc7b5412"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.turn_off_app_runner.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.restart_daily.arn
}

# ---------------------------------------------------------------------------
# EventBridge: restart-daily -> turnOffAppRunner
# ---------------------------------------------------------------------------

resource "aws_cloudwatch_event_rule" "restart_daily" {
  name                = "restart-daily"
  schedule_expression = "rate(1 day)"
  state               = "ENABLED"
}

resource "aws_cloudwatch_event_target" "restart_daily" {
  rule      = aws_cloudwatch_event_rule.restart_daily.name
  target_id = "tp29115641vrwkvchng"
  arn       = aws_lambda_function.turn_off_app_runner.arn
}