# Dev Environment

This folder is the deployable `dev` entrypoint. It calls the reusable root module from `../..` and owns the remote state backend for the environment.

## Files

| File | Purpose |
| --- | --- |
| `backend.tf` | S3 backend defaults for dev state. GitHub Actions can override these values during `terraform init`. |
| `main.tf` | Calls the reusable root module. |
| `variables.tf` | Environment-level inputs passed into the root module. |
| `terraform.tfvars.example` | Example values to copy into `terraform.tfvars`. |
| `outputs.tf` | Useful deployment outputs such as kubeconfig command and autoscaler role ARN. |

## Typical Commands

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan -out dev-eks.tfplan
terraform apply dev-eks.tfplan
```

