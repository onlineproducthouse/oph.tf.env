# OPH Environment Terraform Modules - Network

This module provisions the network resources required to host an application on AWS.

The only resource provisioned directly in this module is the VPC. The provisioning of the VPC is optional, however, the user can provide their own VPC ID where network resources will be provisioned.

The rest of the resources in this module are provisioned through submodules: [subnets](./subnets/README.md) and [service discovery](./svc_disc/README.md)
