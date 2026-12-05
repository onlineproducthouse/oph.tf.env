# OPH Environment Terraform Modules - Platform - Content

This module provisions an AWS S3 Bucket for content

## Resources provisioned

- AWS S3 Bucket
  - Versioning is enabled
  - Server side encryption is enabled with SSE algorithm set to AES256
- AWS S3 Bucket CORS Configuration
  - Configures provided CORS rules
