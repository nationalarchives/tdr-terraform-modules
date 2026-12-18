variable "api_definition" {
  description = "The json definition of the API"
}
variable "api_name" {}
variable "environment" {}
variable "common_tags" {}
variable "region" {
  default = "eu-west-2"
}

variable "security_policy" {
  description = "See https://docs.aws.amazon.com/apigateway/latest/api/API_CreateRestApi.html#API_CreateRestApi_RequestSyntax"
  type        = string
  default     = null
}

variable "endpoint_access_mode" {
  description = "Valid values are BASIC and STRICT. Only available for REST APIs that use a security_policy value beginning with SecurityPolicy_ and is required when one of those values is configured."
  type        = string
  default     = null

  validation {
    condition     = var.endpoint_access_mode == null || contains(["BASIC", "STRICT"], var.endpoint_access_mode)
    error_message = "Valid values are BASIC and STRICT"
  }
}
