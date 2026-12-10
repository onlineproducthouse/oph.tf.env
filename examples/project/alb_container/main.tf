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

        target_groups = [
          {
            name              = "exampleapi"
            alb_name          = "example"
            port              = 3000
            health_check_path = "/ping"
          },
          {
            name              = "anotherapi"
            alb_name          = "example"
            port              = 3001
            health_check_path = "/ping"
          },
        ]

        listeners = [
          {
            // HTTP, port 80
            name     = "http"
            alb_name = "example"
          },
          {
            name         = "https"
            alb_name     = "example"
            protocol     = "HTTPS"
            port         = 443
            acm_cert_arn = "arn:aws:acm:us-east-1:123412341234:certificate/certificate-id"
          },
        ]

        listener_rules = [
          {
            name          = "http_to_https"
            type          = "redirect"
            listener_name = "http"
            domain_name   = "exampleapi.example.com"
            zone_id       = "HOSTED_ZONE_ID"
            redirect      = {}
          },
          {
            name          = "alb_to_exampleapi"
            type          = "forward"
            listener_name = "https"
            domain_name   = "exampleapi.example.com"
            zone_id       = "HOSTED_ZONE_ID"
            forward       = { target_group_name = "exampleapi" }
          },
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
          svc_disc = "examplealb"

          asg = {
            subnet_type = "private"
          }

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
      name                  = "example"
      network               = "example"
      space                 = "example"
      cluster               = "example"
      svc_disc_name         = "examplealb"
      alb_target_group_name = "exampleapi"

      proc_type             = "web"
      image                 = "DOCKER_IMAGE"
      cpu                   = 100
      memory                = 100
      port                  = 3000
      cw_logs_stream_prefix = "CW_LOG_STREAM_PREFIX"
    },
    {
      name                  = "another"
      network               = "example"
      space                 = "example"
      cluster               = "example"
      svc_disc_name         = "examplealb"
      alb_target_group_name = "anotherapi"

      proc_type             = "web"
      image                 = "DOCKER_IMAGE"
      cpu                   = 100
      memory                = 100
      port                  = 3001
      cw_logs_stream_prefix = "CW_LOG_STREAM_PREFIX"
    },
  ]
}

output "env" {
  value = module.env
}
