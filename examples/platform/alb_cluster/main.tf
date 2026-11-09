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
          { is_private = false, cidr_blocks = ["10.0.0.0/24", "10.0.1.0/24"] },
          { is_private = true, cidr_blocks = ["10.0.10.0/24", "10.0.11.0/24"] },
        ]
      }

      service_discovery = {
        name   = "example"
        enable = true
        arch   = "alb"

        albs = [{ name = "examplealb" }]

        sg_rules = [
          { name = "public", type = "egress", protocol = "-1", cidr_blocks = ["0.0.0.0/0"], port = 0 },
          { name = "api", type = "ingress", protocol = "tcp", cidr_blocks = ["0.0.0.0/0"], port = 3000 },
        ]

        target_groups = [
          {
            name              = "exampleapi"
            domain_name       = "api.example.com"
            zone_id           = "HOSTED_ZONE_ID"
            alb_name          = "examplealb"
            port              = 3000
            health_check_path = "/ping"
            acm_cert_arn      = "arn:aws:acm:us-east-1:123412341234:certificate/certificate-id"
          },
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
          name     = "example"
          network  = "example"
          svc_disc = "examplealb"

          asg = {
            subnet_type = "private"
          }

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
