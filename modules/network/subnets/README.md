# OPH Environment Terraform Modules - Network - Subnets

This module provisions (private/public) subnets in a given VPC. The subnets are configured the same, though the private subnet does have additional resources it will need provisioned.

## Resources provisioned

- AWS Internet Gateway in a given VPC
- AWS subnet for a given list of CIDR blocks in a given VPC and availability zones.
  - When provisioning a private subnet, it is assumed a public subnet is also provisioned.
  - To create a subnet, provide a list of CIDR blocks. When provisioning a private subnet, the private flag must be set to true.
  - The private subnet additionally provisions:
    - AWS Elastic IP for each public subnet CIDR block provided;
    - AWS NAT Gateway in the public subnet and is allocated an AWS Elastic IP
  - For a given subnet:
    - A route table is provisioned in a given VPC,
    - the subnet is associated with the route table,
    - and then a route is provisioned in the route table with a public destination CIDR block of `0.0.0.0/0` and a gateway.
      - For the public subnet, the route provisioned uses the AWS Internet Gateway.
      - For the private subnet, the route provisioned uses the AWS NAT Gateway.

## KICS - Keep It Cheap Stupid

In an ideal world, the private and public subnet approach is the recommended way to provision the network resources used. But when you take into consideration the cost of a NAT gateway, things get very pricey.

If it a database you want to host, or you have the pockets to run internal applications (whether by VPN or VMs for *everyone*), or if it is a must have, then sure, throw in a NAT gateway.

But if it is only an website/API you want to host, that will be reachable over the Internet anyway, under KICS we recommend you only provision the public subnet.

But what about background services? Well the primary constraint being the NAT gateway cost raises the question of how bad must the service be hidden. As in, is the use of security groups not sufficient in protecting the service you don't want reached?
