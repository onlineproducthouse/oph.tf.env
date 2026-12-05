# OPH Environment Terraform Modules - Platform - Cluster

This module provisions resources for ECS running on EC2 instances.

## Resources provisioned

- AWS ECS Cluster
- AWS Launch Template (EC2)
- AWS Auto Scaling Group
- AWS ECS Capacity Provider
- AWS ECS Cluster Capacity Providers (linking cluster with capacity provider)
- AWS Auto Scaling Group Attachment (linking ALB target group to ASG)
