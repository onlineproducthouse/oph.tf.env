provider "aws" {
  region = "us-east-1"
}

module "env" {
  source = "../.."

  region = "us-east-1"

  config = {
    variables = [
      { path = "/ssm/path/to/var", key = "PROTOCOL", value = "http" },
      { path = "/ssm/path/to/var", key = "HOST", value = "localhost" },
      { path = "/ssm/path/to/var", key = "PORT", value = "8080" },
      { path = "/ssm/path/to/var", key = "BASEPATH", value = "/api" },
    ]
  }
}

output "env" {
  value = module.env
}
