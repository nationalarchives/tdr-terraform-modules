output "s3_bucket_id" {
  value = local.s3_bucket_id
}

output "s3_bucket_arn" {
  value = local.s3_bucket_arn
}

output "s3_bucket_domain_name" {
  value = local.s3_bucket_domain_name
}

output "s3_bucket_regional_domain_name" {
  value = local.s3_bucket_regional_domain_name
}

output "s3_bucket_name" {
  value = local.bucket_name
}

output "s3_log_bucket_name" {
  description = "Name of the access log bucket, or an empty string if access logs are not enabled"
  value       = try(aws_s3_bucket.log_bucket[0].id, "")
}
