# =========================================
# CloudWatch Log Groups — Explicit Declaration & Tagging
# =========================================
#
# Lambda auto-creates log groups on first invocation, but those
# don't inherit Terraform's default_tags. By declaring them here
# and wiring depends_on, we guarantee tags and retention are set
# before any Lambda execution.

# --- Import pre-existing log groups into Terraform state ---

import {
  to = aws_cloudwatch_log_group.activation_lambda
  id = "/aws/lambda/${local.activation_lambda_name}"
}

import {
  to = aws_cloudwatch_log_group.optout_lambda
  id = "/aws/lambda/${local.optout_lambda_name}"
}

# --- Log group definitions (inherit provider default_tags) ---

resource "aws_cloudwatch_log_group" "activation_lambda" {
  name              = "/aws/lambda/${local.activation_lambda_name}"
  retention_in_days = 365
}

resource "aws_cloudwatch_log_group" "optout_lambda" {
  name              = "/aws/lambda/${local.optout_lambda_name}"
  retention_in_days = 365
}

resource "aws_cloudwatch_log_group" "email_localization_lambda" {
  name              = "/aws/lambda/pipeline-email-localization"
  retention_in_days = 365
}

resource "aws_cloudwatch_log_group" "recommendation_lambda" {
  name              = "/aws/lambda/pipeline-recommendation"
  retention_in_days = 365
}

resource "aws_cloudwatch_log_group" "data_load_lambda" {
  name              = "/aws/lambda/pipeline-data-load"
  retention_in_days = 365
}

resource "aws_cloudwatch_log_group" "transactional_message_lambda" {
  name              = "/aws/lambda/pipeline-transactional-message"
  retention_in_days = 365
}

# --- Lambda modules with depends_on to enforce ordering ---

module "recommendation_lambda" {
  source = "./modules/lambda/processing_lambda"
  # ... lambda config ...
  depends_on = [
    module.common_python_layer,
    module.data_warehouse_s3,
    aws_cloudwatch_log_group.recommendation_lambda
  ]
}

module "email_localization_lambda" {
  source = "./modules/lambda/processing_lambda"
  # ... lambda config ...
  depends_on = [
    module.common_python_layer,
    module.email_localization_s3,
    aws_cloudwatch_log_group.email_localization_lambda
  ]
}

module "data_load_lambda" {
  source = "./modules/lambda/processing_lambda"
  # ... lambda config ...
  depends_on = [
    module.processing_lambda,
    module.data_warehouse_s3,
    aws_cloudwatch_log_group.data_load_lambda
  ]
}

module "transactional_message_lambda" {
  source = "./modules/lambda/processing_lambda"
  # ... lambda config ...
  depends_on = [
    module.data_warehouse_s3,
    module.processing_lambda,
    module.data_load_lambda,
    aws_cloudwatch_log_group.transactional_message_lambda
  ]
}

module "activation_lambda" {
  source = "./modules/lambda/processing_lambda"
  # ... lambda config ...
  depends_on = [
    module.common_python_layer,
    aws_cloudwatch_log_group.activation_lambda
  ]
}

module "optout_lambda" {
  source = "./modules/lambda/processing_lambda"
  # ... lambda config ...
  depends_on = [
    module.common_python_layer,
    aws_cloudwatch_log_group.optout_lambda
  ]
}
