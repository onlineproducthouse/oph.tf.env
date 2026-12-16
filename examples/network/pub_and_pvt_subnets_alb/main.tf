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

        albs = [{ name = "example" }]

        domains = [
          {
            name         = "example"
            alb_name     = "example"
            domain_name  = "exampleapi.example.com"
            zone_id      = "HOSTED_ZONE_ID"
            acm_cert_arn = "arn:aws:acm:us-east-1:123412341234:certificate/certificate-id"
          },
          {
            name         = "another"
            alb_name     = "example"
            domain_name  = "anotherapi.example.com"
            zone_id      = "HOSTED_ZONE_ID"
            acm_cert_arn = "arn:aws:acm:us-east-1:123412341234:certificate/certificate-id"
          },
        ]

        sg_rules = {
          svc_disc = [
            { name = "http", type = "ingress", protocol = "tcp", cidr_blocks = ["0.0.0.0/0"], port = 80 },
            { name = "https", type = "ingress", protocol = "tcp", cidr_blocks = ["0.0.0.0/0"], port = 443 },
            { name = "exampleapi", type = "egress", protocol = "tcp", cidr_blocks = [], port = 3000 },
            { name = "anotherapi", type = "egress", protocol = "tcp", cidr_blocks = [], port = 3001 },
          ]

          container = [
            { name = "exampleapi", type = "ingress", protocol = "tcp", cidr_blocks = [], port = 3000 },
            { name = "anotherapi", type = "ingress", protocol = "tcp", cidr_blocks = [], port = 3001 },
            { name = "public", type = "egress", protocol = "-1", cidr_blocks = ["0.0.0.0/0"], port = 0 },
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
            name          = "example_http_to_https"
            type          = "redirect"
            alb_name      = "example"
            listener_name = "http"
            domain_name   = "exampleapi.example.com"
            zone_id       = "HOSTED_ZONE_ID"
          },
          {
            name          = "alb_to_exampleapi"
            type          = "forward"
            alb_name      = "example"
            listener_name = "https"
            domain_name   = "exampleapi.example.com"
            zone_id       = "HOSTED_ZONE_ID"
            forward       = { target_group_name = "exampleapi" }
          },

          {
            name          = "another_http_to_https"
            type          = "redirect"
            alb_name      = "example"
            listener_name = "http"
            domain_name   = "anotherapi.example.com"
            zone_id       = "HOSTED_ZONE_ID"
          },
          {
            name          = "alb_to_anotherapi"
            type          = "forward"
            alb_name      = "example"
            listener_name = "https"
            domain_name   = "anotherapi.example.com"
            zone_id       = "HOSTED_ZONE_ID"
            forward       = { target_group_name = "anotherapi" }
          },
        ]
      }
    },
  ]
}

output "env" {
  value = module.env
}
