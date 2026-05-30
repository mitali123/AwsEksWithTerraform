# Terraform Modules

This directory contains reusable modules consumed by the root module.

| Module | Purpose |
| --- | --- |
| `networking` | Creates the VPC, public/private subnets, route tables, IGW, NAT gateway, and subnet tags used by Kubernetes load balancers. |
| `iam` | Creates IAM roles for the EKS control plane and managed node group. |
| `observability` | Creates the KMS key and CloudWatch log groups used for EKS logging and secret encryption. |
| `eks` | Creates the EKS control plane, managed node group, add-ons, security groups, OIDC provider, and optional Cluster Autoscaler IAM. |

The root module wires these modules together. Environment folders, such as `environments/dev`, should call the root module instead of calling child modules directly.

