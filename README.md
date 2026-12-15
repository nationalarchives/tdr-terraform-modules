# tdr-terraform-modules
* Terraform modules for use by other TDR repositories

## usage
* clone into the root directory of the repository using the module
```
git clone git@github.com:nationalarchives/tdr-terraform-modules.git
```
* specify a branch or tag when cloning if needed
* example block of code to call a module:
```
module "guardduty-s3" {
  source      = "./tdr-terraform-modules/s3"
  project     = "tdr"
  function    = "guardduty"
  common_tags = local.common_tags
}
```

## modules
* Amazon Machine Image (AMI)
* Application Load Balancer (ALB)
* Athena
* Certificate Manager
* Self-signed certificate
* CloudTrail
* Config
* GuardDuty
* Key Management Service (KMS)
* Kinesis Firehose
* Route 53
* Security Hub
* Simple Email Service (SES)
* Simple Notification Service (SNS)
* Simple Storage Service (S3)
* Web Application Firewall (WAF) - should be upgraded to WAFv2 when supported by Terraform

## Self-signed certificates

The `self_signed_certificate` module creates a 14-day self-signed certificate
and imports it into ACM without DNS validation. It is intended for temporary
environments, such as disaster-recovery exercises. Clients will not trust the
certificate unless it is explicitly trusted. Replace it with a publicly
validated certificate when the environment is ready for use.

```hcl
module "self_signed_certificate" {
  source      = "./tdr-terraform-modules/self_signed_certificate"
  project     = "tdr"
  function    = "example"
  common_tags = local.common_tags
  domain_name = "app.example.com"
}
```

The ACM ARN is available as `module.self_signed_certificate.certificate_arn`.
The generated private key is stored in Terraform state; protect access to the
state accordingly. Imported ACM certificates are not automatically renewed
by ACM.
