# OPH Environment Terraform Modules - Platform - Roles

This module provisions resources for logging on ECS running on EC2 instances.

## Resources provisioned

- AWS IAM Role, roles provisioned:
  - instance (EC2/compute)
  - service (ECS)
  - execution (ECS)
  - task (ECS)
- AWS IAM Instance Profile
- AWS IAM Policy, policies provisioned:
  - instance (EC2/compute)
  - service (ECS)
  - execution (ECS)
  - task (ECS)
- Each policy provisioned is attached to its namesake role
- The `AmazonEC2ContainerServiceforEC2Role` is also attached to the instance role
