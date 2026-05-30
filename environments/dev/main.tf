# ******************** Dev EKS Stack Module ********************
module "eks_stack" {
  source = "../.."

  aws_region                    = var.aws_region
  environment                   = var.environment
  cluster_name                  = var.cluster_name
  kubernetes_version            = var.kubernetes_version
  vpc_cidr                      = var.vpc_cidr
  public_subnet_cidrs           = var.public_subnet_cidrs
  private_subnet_cidrs          = var.private_subnet_cidrs
  availability_zones            = var.availability_zones
  endpoint_public_access_cidrs  = var.endpoint_public_access_cidrs
  node_instance_types           = var.node_instance_types
  node_disk_size                = var.node_disk_size
  cloudwatch_log_retention_days = var.cloudwatch_log_retention_days
  enable_container_insights     = var.enable_container_insights
  enable_cluster_autoscaler_iam = var.enable_cluster_autoscaler_iam
  tags                          = var.tags
}
