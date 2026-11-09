# OPH Environment Terraform Modules

This module provisions resources for running container applications and static websites on AWS, for a given environment e.g. "prod".

The resources provisioned in this module are split into three submodules, namely:

1. Network - resources provisioned in respect of networking. [Click here to read more](./modules/network/README.md)
2. Platform - resources provisioned in respect of the platform running on a given network. [Click here to read more](./modules/platform/README.md)
3. Project

- Container - container application resources. [Click here to read more](./modules/project/container/README.md)
- Website - AWS S3 hosted wesbite resources. [Click here to read more](./modules/project/website/README.md)

## Usage

After you setup the configuration, see usage below, run `terraform init` to install module as a dependency. Then after you can run `terraform apply` to implement the changes.

For examples on how to use this module, please refer to the below examples. The order of the example incrementally uses the features of this module.

- Network
  - [Bring your own VPC](./examples/network/bring_your_own_vpc/main.tf)
  - [Public and Private Subnet using ALB](./examples/network/pub_and_pvt_subnets_alb/main.tf)
  - [Public Subnet using APIGW](./examples/network/pub_subnet_apigw/main.tf)
- Platform
  - [ALB Compute](./examples/platform/alb_compute/main.tf)
  - [APIGW Compute](./examples/platform/apigw_compute/main.tf)
  - [Compute without service discovery](./examples/platform/compute_no_svc_disc/main.tf)
  - [Storage](./examples/platform/storage/main.tf)
- Project
  - [ALB Container](./examples/project/alb_container/main.tf)
  - [APIGW Container](./examples/project/apigw_container/main.tf)
  - [Batch Container](./examples/project/batch_container/main.tf)
  - [Wesite](./examples/project/website/main.tf)

## Contributing

Pull requests are welcome. Please open an issue first to discuss what you would like to change.

Please make sure to update examples as appropriate.

## License

[MIT](https://choosealicense.com/licenses/mit/)
