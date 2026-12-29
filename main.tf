terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
  cloud {
    organization = "bervproject"

    workspaces {
      name = "aws-personal-iac"
    }
  }
}

# ECR
# resource "aws_ecr_repository" "demo_ecr" {
#   provider = aws.ap-southeast-3

#   name                 = "demo_ecr"
#   image_tag_mutability = "MUTABLE"
#   tags = {
#     Environment = "dev"
#   }
# }

# # Create a Dynamo DB
# resource "aws_dynamodb_table" "ap-southeast-3" {
#   provider = aws.ap-southeast-3

#   hash_key         = "id"
#   name             = "note"
#   stream_enabled   = true
#   stream_view_type = "NEW_AND_OLD_IMAGES"
#   read_capacity    = 1
#   write_capacity   = 1

#   attribute {
#     name = "id"
#     type = "S"
#   }

#   ttl {
#     attribute_name = "TimeToExist"
#     enabled        = true
#   }

#   tags = {
#     Environment = "dev"
#   }
# }

resource "aws_s3_bucket" "cert_bucket" {
  provider = aws.ap-southeast-3
  bucket   = var.bucket_name
}

resource "aws_s3_bucket_lifecycle_configuration" "cert_bucket_lifecycle" {
  provider = aws.ap-southeast-3

  bucket = aws_s3_bucket.cert_bucket.id

  rule {
    id = "deletion-rule-1"

    filter {
      prefix = "merged/"
    }

    expiration {
      days = 30
    }

    # ... other transition/expiration actions ...

    status = "Enabled"
  }
}

# module "ecs" {
#  source = "./modules/ecs"
#  providers = {
#    aws = aws.ap-southeast-1
#  }
#}

module "instances" {
  source = "./modules/instances"
  providers = {
    aws = aws.ap-southeast-3
  }
}

# module "beanstalk_admin" {
#   source = "./modules/beanstalk-admin"
#   providers = {
#     aws = aws.ap-southeast-1
#   }

#   name = "personalweb-admin"

#   # Secrets come from HCP Terraform workspace variables.
#   supabase_url              = var.supabase_url
#   supabase_anon_key         = var.supabase_anon_key
#   supabase_service_role_key = var.supabase_service_role_key
#   admin_allowed_emails      = var.admin_allowed_emails
# }

module "lambda_ap_southeast_1" {
  source = "./modules/lambda-ap-southeast-1"
  providers = {
    aws = aws.ap-southeast-1
  }
}
module "lambda_ap_southeast_3" {
  source = "./modules/lambda-ap-southeast-3"
  providers = {
    aws = aws.ap-southeast-3
  }
}
resource "aws_ses_template" "my-report" {
  provider = aws.ap-southeast-3

  name    = "MyReport"
  subject = "Report Usage - {{ReportTime}}!"
  html    = file("templates/aws-report.html")
}
