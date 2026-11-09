# OPH Environment Terraform Modules - Project - Website

This module provisions resources for a static website hosted on AWS S3 with AWS CloudFront (with OAC).

## Resources provisioned

- Host
  - AWS S3 Bucket
    - Server side enryption is enabled
    - Versioning is enabled
- CDN
  - AWS CloundFring Distribution
- AWS Route53 Record Alias record for website domain name associated with the CDN
