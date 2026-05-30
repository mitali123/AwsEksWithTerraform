variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version for EKS."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where EKS is deployed."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for the control plane ENIs and managed node group."
  type        = list(string)
}

variable "endpoint_public_access_cidrs" {
  description = "CIDRs allowed to access the public EKS API endpoint."
  type        = list(string)
}

variable "cluster_role_arn" {
  description = "IAM role ARN for the EKS control plane."
  type        = string
}

variable "node_role_arn" {
  description = "IAM role ARN for the managed node group."
  type        = string
}

variable "node_instance_types" {
  description = "Instance types for the managed node group."
  type        = list(string)
}

variable "node_disk_size" {
  description = "Disk size in GiB for managed nodes."
  type        = number
}

variable "kms_key_arn" {
  description = "KMS key ARN for Kubernetes secret encryption."
  type        = string
}

variable "enable_container_insights" {
  description = "Whether to install the Amazon CloudWatch Observability EKS add-on."
  type        = bool
}

variable "enable_cluster_autoscaler_iam" {
  description = "Whether to create the Cluster Autoscaler IAM role and policy."
  type        = bool
}
