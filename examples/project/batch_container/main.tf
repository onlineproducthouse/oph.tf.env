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

      cluster = [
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

  containers = [
    {
      name     = "example"
      network  = "example"
      platform = "example"
      cluster  = "example"

      image                 = "DOCKER_IMAGE"
      cpu                   = 100
      memory                = 100
      cw_logs_stream_prefix = "CW_LOG_STREAM_PREFIX"
    },
  ]
}

output "env" {
  value = module.env
}
