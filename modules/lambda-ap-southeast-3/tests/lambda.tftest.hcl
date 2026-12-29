mock_provider "aws" {}

run "status_server" {
  command = plan

  assert {
    condition     = aws_lambda_function.status_server.runtime == "nodejs24.x" && aws_lambda_function.status_server.memory_size == 256
    error_message = "statusServer runtime/memory mismatch."
  }
  assert {
    condition     = aws_lambda_function_url.status_server.authorization_type == "NONE"
    error_message = "statusServer URL must be public (NONE auth)."
  }
  assert {
    condition     = aws_lambda_permission.status_server_url.function_url_auth_type == "NONE"
    error_message = "statusServer URL permission must be NONE auth."
  }
}

run "start_stop_minecraft_functions" {
  command = plan

  assert {
    condition = alltrue([
      for f in [aws_lambda_function.start_ec2_minecraft, aws_lambda_function.stop_ec2_minecraft] :
      f.runtime == "python3.14" && f.handler == "lambda_function.lambda_handler"
    ])
    error_message = "Start/Stop Minecraft functions must use python3.14 and lambda_function.lambda_handler."
  }
  assert {
    condition     = aws_lambda_function.start_ec2_minecraft.function_name == "StartEC2Minecraft" && aws_lambda_function.stop_ec2_minecraft.function_name == "StopEC2Minecraft"
    error_message = "Function names mismatch."
  }
  assert {
    condition     = aws_lambda_function_url.start_ec2_minecraft.cors[0].allow_methods == toset(["POST"])
    error_message = "StartEC2Minecraft URL must only allow POST."
  }
}

run "stop_schedule" {
  command = plan

  assert {
    condition     = aws_cloudwatch_event_rule.stop_ec2_instances.schedule_expression == "cron(0 19 * * ? *)" && aws_cloudwatch_event_rule.stop_ec2_instances.state == "ENABLED"
    error_message = "StopEC2Instances must be enabled with cron(0 19 * * ? *)."
  }
  assert {
    condition     = aws_cloudwatch_event_target.stop_ec2_instances.rule == "StopEC2Instances"
    error_message = "Event target must be attached to StopEC2Instances."
  }
  assert {
    condition     = aws_lambda_permission.stop_ec2_minecraft_events.principal == "events.amazonaws.com"
    error_message = "EventBridge must be allowed to invoke StopEC2Minecraft."
  }
}

run "ec2_monitor_iam" {
  command = plan

  assert {
    condition     = jsondecode(aws_iam_role.ec2_monitor.assume_role_policy).Statement[0].Principal.Service == "lambda.amazonaws.com"
    error_message = "EC2Monitor role must be assumable by Lambda."
  }
  assert {
    condition     = contains(jsondecode(aws_iam_policy.ec2_monitor.policy).Statement[0].Action, "ec2:Start*") && contains(jsondecode(aws_iam_policy.ec2_monitor.policy).Statement[0].Action, "ec2:Stop*")
    error_message = "EC2Monitor policy must allow ec2:Start* and ec2:Stop*."
  }
  assert {
    condition     = length(jsondecode(aws_iam_policy.ec2_monitor.policy).Statement[2].Resource) == 3
    error_message = "DescribeInstances must be scoped to 3 instances."
  }
}
