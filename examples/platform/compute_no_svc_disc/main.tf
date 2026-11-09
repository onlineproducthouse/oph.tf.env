provider "aws" {
  region = "us-east-1"
}

module "env" {
  source = "../../.."

  region = "us-east-1"

  networks = [
    {
      name           = "example"
      vpc_cidr_block = "10.0.0.0/16"

      subnets = {
        enable            = true
        availability_zone = ["us-east-1a", "us-east-1b"]

        items = [
          { cidr_blocks = ["10.0.0.0/24", "10.0.1.0/24"] },
        ]
      }
    },
  ]

  platforms = [
    {
      name = "example"

      cw_logs = {
        name = "example"
      }

      compute = [
        {
          name    = "example"
          network = "example"

          instances = {
            enable        = true
            image_id      = "ami-00b56dffbc984f2c1"
            instance_type = "t4g.micro"
          }
        }
      ]
    },
  ]
}

output "env" {
  value = module.env
}
