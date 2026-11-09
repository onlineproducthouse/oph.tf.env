provider "aws" {
  region = "us-east-1"
}

module "env" {
  source = "../../.."

  region = "us-east-1"

  platforms = [
    {
      name = "example"

      storage = {
        cors_rules = [
          {
            id              = "example"
            allowed_headers = ["*"]
            allowed_methods = ["*"]
            allowed_origins = ["*"]
            expose_headers  = ["*"]
            max_age_seconds = 3600
          },
        ]
      }
    },
  ]
}

output "env" {
  value = module.env
}
