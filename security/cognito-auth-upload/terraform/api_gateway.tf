locals {
  flattened_endpoints = flatten([
    for endpoint in var.endpoints : [
      for method in endpoint.methods : {
        path                 = endpoint.path
        method               = method.method
        lambda_function_name = method.lambda_function_name
        lambda_function_arn  = method.lambda_function_arn
      }
    ]
  ])
}

locals {
  paths = toset(flatten([
    for endpoint in var.endpoints : [
      for i in range(0, length(compact(split("/", endpoint.path)))) :
      "/${join("/", slice(compact(split("/", endpoint.path)), 0, i + 1))}"
    ]
  ]))
}

# --- API Gateway Resources (path hierarchy) ---

resource "aws_api_gateway_resource" "root" {
  for_each = { for path in local.paths : path => path if length(split("/", path)) == 2 }

  rest_api_id = var.rest_api_id
  parent_id   = var.root_resource_id
  path_part   = element(split("/", each.key), length(split("/", each.key)) - 1)

  lifecycle { create_before_destroy = true }
}

resource "aws_api_gateway_resource" "nested" {
  for_each = { for path in local.paths : path => path if length(split("/", path)) > 2 }

  rest_api_id = var.rest_api_id
  parent_id   = aws_api_gateway_resource.root[join("/", slice(split("/", each.key), 0, length(split("/", each.key)) - 1))].id
  path_part   = element(split("/", each.key), length(split("/", each.key)) - 1)

  lifecycle { create_before_destroy = true }
  depends_on = [aws_api_gateway_resource.root]
}

# --- Request validation ---

locals {
  all_resources = merge(aws_api_gateway_resource.root, aws_api_gateway_resource.nested)

  request_models_map = {
    "/users-POST"           = { "application/json" = aws_api_gateway_model.user_create.name }
    "/users/{username}-PUT" = { "application/json" = aws_api_gateway_model.user_update.name }
  }

  # NOTE: email was removed from /upload-POST params — it's now extracted
  # from the Cognito Authorizer claims, not from the query string.
  request_parameters_map = {
    "/users/{username}-GET"    = { "method.request.path.username" = true }
    "/users/{username}-PUT"    = { "method.request.path.username" = true }
    "/users/{username}-DELETE" = { "method.request.path.username" = true }
    "/upload-POST" = {
      "method.request.querystring.filename" = true
      "method.request.querystring.country"  = true
    }
  }
}

resource "aws_api_gateway_request_validator" "this" {
  name                        = "request-validator"
  rest_api_id                 = var.rest_api_id
  validate_request_body       = true
  validate_request_parameters = true
}

# --- Request body schemas ---

resource "aws_api_gateway_model" "user_create" {
  rest_api_id  = var.rest_api_id
  name         = "UserCreate"
  content_type = "application/json"

  schema = jsonencode({
    "$schema" : "http://json-schema.org/draft-04/schema#",
    "type" : "object",
    "properties" : {
      "email"      : { "type" : "string", "format" : "email", "minLength" : 5, "maxLength" : 100 },
      "password"   : { "type" : "string", "minLength" : 8, "maxLength" : 50 },
      "givenName"  : { "type" : "string", "minLength" : 1, "maxLength" : 50 },
      "familyName" : { "type" : "string", "minLength" : 1, "maxLength" : 50 },
      "country"    : { "type" : "string", "minLength" : 2, "maxLength" : 100 },
      "role"       : { "type" : "string", "enum" : ["user", "admin"] }
    },
    "required" : ["email", "password", "givenName", "familyName", "role"],
    "additionalProperties" : false
  })
}

resource "aws_api_gateway_model" "user_update" {
  rest_api_id  = var.rest_api_id
  name         = "UserUpdate"
  content_type = "application/json"

  schema = jsonencode({
    "$schema" : "http://json-schema.org/draft-04/schema#",
    "type" : "object",
    "properties" : {
      "givenName"  : { "type" : "string", "minLength" : 1, "maxLength" : 50 },
      "familyName" : { "type" : "string", "minLength" : 1, "maxLength" : 50 },
      "country"    : { "type" : "string", "minLength" : 2, "maxLength" : 100 },
      "role"       : { "type" : "string", "enum" : ["user", "admin"] }
    },
    "additionalProperties" : false
  })
}

# --- API methods — all protected by Cognito Authorizer ---

resource "aws_api_gateway_method" "this" {
  for_each = { for ep in local.flattened_endpoints : "${ep.path}-${ep.method}" => ep }

  rest_api_id          = var.rest_api_id
  resource_id          = local.all_resources[each.value.path].id
  http_method          = each.value.method
  authorization        = "COGNITO_USER_POOLS"
  authorizer_id        = var.authorizer_id
  api_key_required     = true
  request_validator_id = aws_api_gateway_request_validator.this.id

  request_models     = lookup(local.request_models_map, "${each.value.path}-${each.value.method}", {})
  request_parameters = lookup(local.request_parameters_map, "${each.value.path}-${each.value.method}", {})
}

# --- Lambda integrations ---

resource "aws_api_gateway_integration" "this" {
  for_each = { for ep in local.flattened_endpoints : "${ep.path}-${ep.method}" => ep }

  rest_api_id             = var.rest_api_id
  resource_id             = local.all_resources[each.value.path].id
  http_method             = aws_api_gateway_method.this[each.key].http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = "arn:aws:apigateway:${var.region}:lambda:path/2015-03-31/functions/${each.value.lambda_function_arn}/invocations"
}

resource "aws_lambda_permission" "this" {
  for_each = { for ep in local.flattened_endpoints : "${ep.path}-${ep.method}" => ep }

  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = each.value.lambda_function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${var.api_execution_arn}/*/*"
}

# --- CORS (OPTIONS preflight) ---

resource "aws_api_gateway_method" "options" {
  for_each = { for ep in var.endpoints : ep.path => ep }

  rest_api_id      = var.rest_api_id
  resource_id      = local.all_resources[each.key].id
  http_method      = "OPTIONS"
  authorization    = "NONE"
  api_key_required = false
}

resource "aws_api_gateway_method_response" "options_200" {
  for_each = { for ep in var.endpoints : ep.path => ep }

  rest_api_id = var.rest_api_id
  resource_id = local.all_resources[each.key].id
  http_method = aws_api_gateway_method.options[each.key].http_method
  status_code = 200

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }

  response_models = { "application/json" = "Empty" }
  depends_on      = [aws_api_gateway_method.options]
}

resource "aws_api_gateway_integration" "options_mock" {
  for_each = { for ep in var.endpoints : ep.path => ep }

  rest_api_id = var.rest_api_id
  resource_id = local.all_resources[each.key].id
  http_method = aws_api_gateway_method.options[each.key].http_method
  type        = "MOCK"

  request_templates = {
    "application/json" = jsonencode({ statusCode = 200 })
  }

  depends_on = [aws_api_gateway_method.options]
}

locals {
  allowed_methods = {
    for ep in var.endpoints : ep.path => join(",", distinct([
      for method in ep.methods : upper(method.method)
    ]))
  }
}

resource "aws_api_gateway_integration_response" "options_response" {
  for_each = { for ep in var.endpoints : ep.path => ep }

  rest_api_id = var.rest_api_id
  resource_id = local.all_resources[each.key].id
  http_method = aws_api_gateway_method.options[each.key].http_method
  status_code = aws_api_gateway_method_response.options_200[each.key].status_code

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = "'Content-Type,Authorization,X-Amz-Date,X-Amz-Security-Token,x-api-key'"
    "method.response.header.Access-Control-Allow-Methods" = "'${local.allowed_methods[each.key]}'"
    "method.response.header.Access-Control-Allow-Origin"  = "'https://${var.domain_name}'"
  }

  depends_on = [aws_api_gateway_method_response.options_200]
}
