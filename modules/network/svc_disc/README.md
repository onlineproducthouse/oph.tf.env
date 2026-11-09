# OPH Environment Terraform Modules - Network - "Service Discovery"

*This module assumes subnet(s) have been provisioned. See [OPH Environment Terraform Modules - Network - Subnets](../subnets/README.md)*

This module provisions the service discovery resources for you to find your service over the Internet. There are two approaches in this module, that is, the load balancer (ALB) approach and the API Gateway (APIGW) approach.

The ALB approach is highly recommended for working with ECS hosted services as there is advance integration developed around them working together. However, this is a rather expensive approach when considering how much ALBs go for.

In the spirit of KICS (Keep It Cheap Stupid), we setup a APIGW approach for a pay per use alternative to the ALB.

## Resources provisioned

- AWS Security Group in a given VPC.
- AWS Security Group Rule(s), if provided, in the security group.
- Service discovery resources (Either [ALB](#alb) or [APIGW](#apigw)).
- AWS Route53 Record (Alias) for the service discovery's domain name.

### ALB

- AWS Application Load Balancer
- A target group in the load balancer
- A listener for the target group in the load balancer

### APIGW

- AWS API Gateway (V2)
- A stage in the API Gateway
- VPC link for the API Gateway
- Assign a domain name for the API Gateway
- Map API Gateway with domain and stage
- Route for the API Gateway
- AWS Service Discovery HTTP namespace for the API Gateway
- Integration between the API Gateway and HTTP namespace
