provider "aws" {
  region = var.aws_region
}

locals {
  repository_name = "${var.project_name}-repo"
  service_name    = "${var.project_name}-svc"
  tags = {
    Project = var.project_name
    Managed = "terraform"
  }
}

# ECR
resource "aws_ecr_repository" "repo" {
  name                 = local.repository_name
  image_tag_mutability = "MUTABLE"
  image_scanning_configuration { scan_on_push = true }
  tags = local.tags
}

# IAM
data "aws_iam_policy_document" "apprunner_ecr_access" {
  statement {
    actions = [
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
      "ecr:BatchCheckLayerAvailability"
    ]
    resources = [
      aws_ecr_repository.repo.arn
    ]
  }
  statement {
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }
  statement {
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["*"]
  }
}

# resource "aws_iam_role" "apprunner_role" {
#   name = "${var.project_name}-apprunner-role"
#   assume_role_policy = jsonencode({
#     Version = "2012-10-17",
#     Statement = [{
#       Effect    = "Allow",
#       Principal = { Service = "build.apprunner.amazonaws.com" },
#       Action    = "sts.AssumeRole"
#     }]
#   })
#   tags = local.tags
# }

# resource "aws_iam_role_policy" "apprunner_role_policy" {
#   name   = "${var.project_name}-apprunner-ecr"
#   role   = aws_iam_role.apprunner_role.id
#   policy = data.aws_iam_policy_document.apprunner_ecr_access.json
# }

# Cloudwatch Logs
resource "aws_cloudwatch_log_group" "lg" {
  name              = "/aws/apprunner/${local.service_name}"
  retention_in_days = 14
  tags              = local.tags
}

# App Runner service using ECR image
# resource "aws_apprunner_service" "svc" {
#   service_name = local.service_name
#   tags         = local.tags
# 
#   source_configuration {
#     authentication_configuration {
#       access_role_arn = aws_iam_role.apprunner_role.arn
#     }
# 
#     image_repository {
#       image_identifier      = "${aws_ecr_repository.repo.repository_url}:latest"
#       image_repository_type = "ECR"
# 
#       image_configuration {
#         port = "8000"
#         runtime_environment_variables = {
#           ENV = "prod"
#         }
#       }
#     }
# 
#     auto_deployments_enabled = true
#   }
# 
#   instance_configuration {
#     cpu    = var.apprunner_cpu
#     memory = var.apprunner_memory
#   }
# 
#   health_check_configuration {
#     path                = "/healthz"
#     healthy_threshold   = 1
#     unhealthy_threshold = 5
#     interval            = 5
#     timeout             = 5
#     protocol            = "HTTP"
#   }
# 
#   # Auto scaling with limits
#   auto_scaling_configuration_arn = aws_apprunner_auto_scaling_configuration_version.ascv.arn
# }

# resource "aws_apprunner_auto_scaling_configuration_version" "ascv" {
#   auto_scaling_configuration_name = "${var.project_name}-asc"
#   max_concurrency                 = var.apprunner_max_concurrency
#   max_size                        = var.apprunner_max_size
#   min_size                        = var.apprunner_min_size
#   tags                            = local.tags
# }