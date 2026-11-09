# OPH Environment Terraform Modules - Project - Container

This module provisions resources for ECS service and task running on EC2 instances.

## Resources provisioned

- AWS ECS Service. Here the service discovery architecture used is important.
  - if service discovery architecture = ALB, the service is configured to work with a load balance
  - if service discovery architecture = APIGW, the service is configured to work with a service connect configuration
- AWS ECS Task Defition
  - port mapping is only done if the process type is set to `web`
