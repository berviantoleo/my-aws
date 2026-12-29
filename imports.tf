# Import blocks for existing Lambda functions and their IAM roles.
# Import blocks are only allowed in the root module.
# They can be removed after the first successful apply.

# ---------------------------------------------------------------------------
# ap-southeast-1
# ---------------------------------------------------------------------------

import {
  to = module.lambda_ap_southeast_1.aws_iam_role.iam_for_lambda
  id = "iam_for_lambda"
}
import {
  to = module.lambda_ap_southeast_1.aws_iam_role_policy.lambda_custom
  id = "iam_for_lambda:lambda-custom"
}
import {
  to = module.lambda_ap_southeast_1.aws_iam_role.durable_function
  id = "durable-function-role"
}
import {
  to = module.lambda_ap_southeast_1.aws_iam_role_policy_attachment.durable_function_basic
  id = "durable-function-role/arn:aws:iam::aws:policy/service-role/AWSLambdaBasicDurableExecutionRolePolicy"
}
import {
  to = module.lambda_ap_southeast_1.aws_iam_role.app_runner
  id = "AppRunner"
}
import {
  to = module.lambda_ap_southeast_1.aws_iam_policy.app_runner_resumer
  id = "arn:aws:iam::092318301320:policy/AppRunnerResumer"
}
import {
  to = module.lambda_ap_southeast_1.aws_iam_role_policy_attachment.app_runner_resumer
  id = "AppRunner/arn:aws:iam::092318301320:policy/AppRunnerResumer"
}

import {
  to = module.lambda_ap_southeast_1.aws_lambda_function.lambda_container_demo
  id = "lambda_container_demo"
}
import {
  to = module.lambda_ap_southeast_1.aws_lambda_function_url.lambda_container_demo
  id = "lambda_container_demo"
}
import {
  to = module.lambda_ap_southeast_1.aws_lambda_permission.lambda_container_demo_url
  id = "lambda_container_demo/FunctionURLAllowPublicAccess"
}
import {
  to = module.lambda_ap_southeast_1.aws_lambda_function.my_durable_function
  id = "myDurableFunction"
}
import {
  to = module.lambda_ap_southeast_1.aws_lambda_function.turn_off_app_runner
  id = "turnOffAppRunner"
}
import {
  to = module.lambda_ap_southeast_1.aws_lambda_permission.turn_off_app_runner_events
  id = "turnOffAppRunner/lambda-2848c2b6-02cc-48f0-9ada-b857dc7b5412"
}

# ---------------------------------------------------------------------------
# ap-southeast-3
# ---------------------------------------------------------------------------

import {
  to = module.lambda_ap_southeast_3.aws_iam_role.ec2_monitor
  id = "EC2Monitor"
}
import {
  to = module.lambda_ap_southeast_3.aws_iam_policy.ec2_monitor
  id = "arn:aws:iam::092318301320:policy/EC2Monitor"
}
import {
  to = module.lambda_ap_southeast_3.aws_iam_role_policy_attachment.ec2_monitor
  id = "EC2Monitor/arn:aws:iam::092318301320:policy/EC2Monitor"
}

import {
  to = module.lambda_ap_southeast_3.aws_lambda_function.status_server
  id = "statusServer"
}
import {
  to = module.lambda_ap_southeast_3.aws_lambda_function_url.status_server
  id = "statusServer"
}
import {
  to = module.lambda_ap_southeast_3.aws_lambda_permission.status_server_url
  id = "statusServer/FunctionURLAllowPublicAccess"
}
import {
  to = module.lambda_ap_southeast_3.aws_lambda_function.start_ec2_minecraft
  id = "StartEC2Minecraft"
}
import {
  to = module.lambda_ap_southeast_3.aws_lambda_function_url.start_ec2_minecraft
  id = "StartEC2Minecraft"
}
import {
  to = module.lambda_ap_southeast_3.aws_lambda_permission.start_ec2_minecraft_url
  id = "StartEC2Minecraft/FunctionURLAllowPublicAccess"
}
import {
  to = module.lambda_ap_southeast_3.aws_lambda_function.stop_ec2_minecraft
  id = "StopEC2Minecraft"
}
import {
  to = module.lambda_ap_southeast_3.aws_lambda_permission.stop_ec2_minecraft_events
  id = "StopEC2Minecraft/lambda-2e8c6e22-2551-4e06-bdcb-3ffbc1a5c2f2"
}

# ---------------------------------------------------------------------------
# EventBridge
# ---------------------------------------------------------------------------

import {
  to = module.lambda_ap_southeast_1.aws_cloudwatch_event_rule.restart_daily
  id = "restart-daily"
}
import {
  to = module.lambda_ap_southeast_1.aws_cloudwatch_event_target.restart_daily
  id = "restart-daily/tp29115641vrwkvchng"
}
import {
  to = module.lambda_ap_southeast_3.aws_cloudwatch_event_rule.stop_ec2_instances
  id = "StopEC2Instances"
}
import {
  to = module.lambda_ap_southeast_3.aws_cloudwatch_event_target.stop_ec2_instances
  id = "StopEC2Instances/606cjikw8kim49u7rn7k"
}
