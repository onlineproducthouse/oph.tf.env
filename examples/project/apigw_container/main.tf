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

      service_discovery = {
        name   = "example"
        enable = true
        arch   = "apigw"

        sg_rules = {
          svc_disc = [
            { name = "http", type = "ingress", protocol = "tcp", cidr_blocks = ["0.0.0.0/0"], from_port = 80, to_port = 80 },
            { name = "https", type = "ingress", protocol = "tcp", cidr_blocks = ["0.0.0.0/0"], from_port = 443, to_port = 443 },
            { name = "exampleapi", type = "egress", protocol = "tcp", cidr_blocks = [], from_port = 3000, to_port = 3000 },
            { name = "anotherapi", type = "egress", protocol = "tcp", cidr_blocks = [], from_port = 3001, to_port = 3001 },
          ]

          container = [
            { name = "exampleapi", type = "ingress", protocol = "tcp", cidr_blocks = [], from_port = 3000, to_port = 3000 },
            { name = "anotherapi", type = "ingress", protocol = "tcp", cidr_blocks = [], from_port = 3001, to_port = 3001 },
            { name = "public", type = "egress", protocol = "-1", cidr_blocks = ["0.0.0.0/0"], from_port = 0, to_port = 0 },
          ]
        }

        domains = [
          { name = "example", domain_name = "api.example.com", zone_id = "HOSTED_ZONE_ID", acm_cert_arn = "arn:aws:acm:us-east-1:123412341234:certificate/certificate-id" },
        ]
      }
    },
  ]

  spaces = [
    {
      name = "example"

      cw_logs = {
        name = "example"
      }

      cluster = [
        {
          name     = "example"
          network  = "example"
          svc_disc = "api.example.com"

          instance = {
            enable   = true
            image_id = "ami-00b56dffbc984f2c1"
            type     = "t4g.micro"
          }
        }
      ]
    },
  ]

  containers = [
    {
      name          = "example"
      network       = "example"
      space         = "example"
      cluster       = "example"
      svc_disc_name = "example"
      domain_name   = "api.example.com"

      proc_type             = "web"
      image                 = "DOCKER_IMAGE"
      cpu                   = 100
      memory                = 100
      port                  = 10000
      cw_logs_stream_prefix = "CW_LOG_STREAM_PREFIX"
    },
  ]
}

output "env" {
  value = module.env
}
