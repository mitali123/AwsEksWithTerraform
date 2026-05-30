# ******************** AWS Provider ********************
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = merge(
      {
        Project     = var.cluster_name
        Environment = var.environment
        ManagedBy   = "Terraform"
      },
      var.tags
    )
  }
}

# ******************** Availability Zones Data Source ********************
data "aws_availability_zones" "available" {
  state = "available"
}

# ******************** Local Naming And Placement Values ********************
locals {
  selected_azs = length(var.availability_zones) > 0 ? var.availability_zones : slice(data.aws_availability_zones.available.names, 0, 2)
  name_prefix  = "${var.environment}-${var.cluster_name}"
}

# ******************** Networking Module ********************
module "networking" {
  source = "./modules/networking"

  name                 = local.name_prefix
  cluster_name         = var.cluster_name
  vpc_cidr             = var.vpc_cidr
  availability_zones   = local.selected_azs
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}

# ******************** IAM Module ********************
module "iam" {
  source = "./modules/iam"

  name_prefix = local.name_prefix
}

# ******************** Observability Module ********************
module "observability" {
  source = "./modules/observability"

  cluster_name          = var.cluster_name
  log_retention_days    = var.cloudwatch_log_retention_days
  enable_container_logs = true
}

# ******************** EKS Module ********************
module "eks" {
  source = "./modules/eks"

  cluster_name                  = var.cluster_name
  kubernetes_version            = var.kubernetes_version
  vpc_id                        = module.networking.vpc_id
  private_subnet_ids            = module.networking.private_subnet_ids
  endpoint_public_access_cidrs  = var.endpoint_public_access_cidrs
  cluster_role_arn              = module.iam.cluster_role_arn
  node_role_arn                 = module.iam.node_role_arn
  node_instance_types           = var.node_instance_types
  node_disk_size                = var.node_disk_size
  kms_key_arn                   = module.observability.eks_secrets_kms_key_arn
  enable_container_insights     = var.enable_container_insights
  enable_cluster_autoscaler_iam = var.enable_cluster_autoscaler_iam
}
