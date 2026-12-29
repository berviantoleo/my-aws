mock_provider "aws" {}

run "container_demo_function" {
  command = plan

  assert {
    condition     = aws_lambda_function.lambda_container_demo.package_type == "Image"
    error_message = "lambda_container_demo must be an image-based function."
  }
  assert {
    condition     = aws_lambda_function.lambda_container_demo.tracing_config[0].mode == "Active"
    error_message = "lambda_container_demo must have active tracing."
  }
  assert {
    condition     = aws_lambda_function_url.lambda_container_demo.authorization_type == "NONE"
    error_message = "lambda_container_demo URL must be public (NONE auth)."
  }
  assert {
    condition     = aws_lambda_permission.lambda_container_demo_url.action == "lambda:InvokeFunctionUrl" && aws_lambda_permission.lambda_container_demo_url.function_url_auth_type == "NONE"
    error_message = "lambda_container_demo URL permission is misconfigured."
  }
}

run "durable_function" {
  command = plan

  assert {
    condition     = aws_lambda_function.my_durable_function.runtime == "nodejs24.x" && aws_lambda_function.my_durable_function.handler == "index.handler"
    error_message = "myDurableFunction runtime/handler mismatch."
  }
  assert {
    condition     = aws_lambda_function.my_durable_function.durable_config[0].execution_timeout == 900 && aws_lambda_function.my_durable_function.durable_config[0].retention_period == 7
    error_message = "myDurableFunction durable_config mismatch."
  }
  assert {
    condition     = aws_lambda_function.my_durable_function.logging_config[0].log_format == "JSON"
    error_message = "myDurableFunction must log in JSON."
  }
  assert {
    condition     = aws_iam_role_policy_attachment.durable_function_basic.policy_arn == "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicDurableExecutionRolePolicy"
    error_message = "Durable function role must use the durable basic execution policy."
  }
}

run "turn_off_app_runner" {
  command = plan

  assert {
    condition     = aws_lambda_function.turn_off_app_runner.function_name == "turnOffAppRunner" && aws_lambda_function.turn_off_app_runner.timeout == 3
    error_message = "turnOffAppRunner configuration mismatch."
  }
  assert {
    condition     = aws_cloudwatch_event_rule.restart_daily.schedule_expression == "rate(1 day)" && aws_cloudwatch_event_rule.restart_daily.state == "ENABLED"
    error_message = "restart-daily rule must be enabled at rate(1 day)."
  }
  assert {
    condition     = aws_lambda_permission.turn_off_app_runner_events.principal == "events.amazonaws.com"
    error_message = "EventBridge must be allowed to invoke turnOffAppRunner."
  }
  assert {
    condition     = aws_cloudwatch_event_target.restart_daily.rule == "restart-daily"
    error_message = "Event target must be attached to restart-daily."
  }
}

run "iam_roles_trust_lambda" {
  command = plan

  assert {
    condition = alltrue([
      for r in [aws_iam_role.iam_for_lambda, aws_iam_role.durable_function, aws_iam_role.app_runner] :
      jsondecode(r.assume_role_policy).Statement[0].Principal.Service == "lambda.amazonaws.com"
    ])
    error_message = "All roles must be assumable by lambda.amazonaws.com."
  }
  assert {
    condition     = contains(jsondecode(aws_iam_policy.app_runner_resumer.policy).Statement[0].Action, "apprunner:PauseService")
    error_message = "AppRunnerResumer must allow apprunner:PauseService."
  }
}
