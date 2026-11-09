provider "aws" {
  region = "us-east-1"
}

module "env" {
  source = "../../.."

  region = "us-east-1"

  websites = [
    {
      name           = "example"
      domain_name    = "www.example.com"
      hosted_zone_id = "ZONE_ID"
      acm_cert_arn   = "arn:aws:acm:us-east-1:123412341234:certificate/certificate-id"
    },
  ]
}

output "env" {
  value = module.env
}
