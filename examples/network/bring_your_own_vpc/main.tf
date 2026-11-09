provider "aws" {
  region = "us-east-1"
}

module "env" {
  source = "../../.."

  region = "us-east-1"

  networks = [
    {
      name   = "example"
      vpc_id = "123412341234"

      # rest of configuration
    },
  ]
}

output "env" {
  value = module.env
}
