terraform {
  # Terraform backends cannot use normal input variables, so these are static
  # defaults for local dev usage. GitHub Actions can override any of these values
  # with `terraform init -backend-config=...` from repository variables.
  backend "s3" {
    bucket         = "replace-with-existing-terraform-state-bucket"
    key            = "eks/dev/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "replace-with-existing-terraform-lock-table"
    encrypt        = true
  }
}
