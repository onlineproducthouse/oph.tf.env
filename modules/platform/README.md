# OPH Environment Terraform Modules - Platform

This module provisions resources for compute and supporting services within a platform.

The resources in this module are provisioned through submodules:

- [cluster](./cluster/README.md)
- [content](./content/README.md)
- [logging](./logging/README.md)
- [roles](./roles/README.md) (only provisioned if cluster resources are defined, the user has no control beyond that)
