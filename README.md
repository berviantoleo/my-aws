# My AWS IAC (Infrastructure as Code)

My AWS IAC.

[Module ECS](/modules/ecs) is part of [post](https://dev.to/aws-builders/my-first-experience-learning-terraform-and-amazon-ecs-aws-fargate-2p7l)

## Module beanstalk-admin

[modules/beanstalk-admin](/modules/beanstalk-admin) creates the Elastic Beanstalk application and environment (Docker on Amazon Linux 2023, behind an Application Load Balancer), the IAM service and instance roles, and a private S3 artifact bucket for the PersonalWeb Admin application. State stays in the HCP Terraform workspace `aws-personal-iac`. The root config calls the module with the `aws.ap-southeast-1` provider alias.

### Key inputs

| Input | Notes |
|---|---|
| `name` | Prefix for the application, environment, roles, and bucket. |
| `supabase_url`, `supabase_anon_key` | Required, non-empty. |
| `supabase_service_role_key` | Required, non-empty, `sensitive = true`. |
| `admin_allowed_emails` | List with at least one entry. |
| `certificate_arn` | Optional. Enables the HTTPS listener. Without it the environment serves HTTP only, which is not suitable for production. |
| `instance_type`, `idle_timeout_seconds`, `artifact_retention_days`, `tags` | Optional. The idle timeout must be greater than 60. |
| `create_github_deploy_role` | Optional, default `false`. See below. |

Secrets have no defaults and are never committed. Set them as sensitive variables in the HCP Terraform workspace (`supabase_url`, `supabase_anon_key`, `supabase_service_role_key`, `admin_allowed_emails`). The service-role key still appears in Terraform state, which HCP Terraform encrypts and restricts.

### Outputs

`application_name`, `environment_name`, `artifact_bucket`, `environment_cname`, and `deploy_role_arn` (null when the deploy role is disabled). No output exposes a secret.

### Optional OIDC deploy role

Set `create_github_deploy_role = true`, `github_repository` (`owner/repo`), and `github_oidc_provider_arn` to create an IAM role that GitHub Actions assumes through OIDC, limited to the `main` branch. The module does not create the OIDC provider. Use `deploy_role_arn` as the `AWS_DEPLOY_ROLE_ARN` repository variable in PersonalWeb.

### Single instance

The environment runs exactly one instance (`MinSize = 1`, `MaxSize = 1`). The Admin app is a Blazor Server app and does not share ASP.NET Data Protection keys between instances, so do not scale it out.

### Tests

```
cd modules/beanstalk-admin
terraform init -backend=false
terraform test
```

The tests use `mock_provider "aws"` and `command = plan`, so they need no AWS credentials. CI also runs `terraform fmt -check -recursive` and `terraform validate`.

### Caveat: HTTP to HTTPS redirect

When `certificate_arn` is set, the module adds an `aws:elbv2:listenerrule:redirect` setting on the default listener. This setting does not produce a true 80 to 443 redirect. It is a listener rule on the port 80 listener and does not replace a redirect action. Do not rely on it to force HTTPS. Verify the behavior after the first apply, and if a true redirect is required, configure it on the load balancer listener outside Beanstalk.

## LICENSE

MIT
