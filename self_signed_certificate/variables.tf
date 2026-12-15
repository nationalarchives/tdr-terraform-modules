variable "project" {
  description = "abbreviation for the project, e.g. tdr, forms the first part of the certificate name"
}

variable "function" {
  description = "forms the second part of the certificate name, eg. jenkins"
}

variable "common_tags" {
  description = "tags used across the project"
}

variable "domain_name" {
  description = "domain name to include in certificate, e.g. app.example.com"
}

variable "environment" {
  description = "Name of the project environment, eg prod"
}
