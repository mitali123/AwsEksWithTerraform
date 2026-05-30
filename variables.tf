variable "aws_region" {
  description = "AWS region where all resources will be created."
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name used for tagging and namespacing resources."
  type        = string
  default     = "dev"
}

variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
  default     = "dev-eks"
}

variable "kubernetes_version" {
  description = "Kubernetes version for the EKS control plane."
  type        = string
  default     = "1.30"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.42.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets. Must match availability_zones length."
  type        = list(string)
  default     = ["10.42.0.0/24", "10.42.1.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private worker subnets. Must match availability_zones length."
  type        = list(string)
  default     = ["10.42.10.0/24", "10.42.11.0/24"]
}

variable "availability_zones" {
  description = "Availability zones to use. Leave empty to select the first two available AZs in the region."
  type        = list(string)
  default     = []
}

variable "endpoint_public_access_cidrs" {
  description = "CIDR ranges allowed to reach the public EKS API endpoint. Restrict this to trusted IPs for production."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "node_instance_types" {
  description = "EC2 instance types for the managed node group."
  type        = list(string)
  default     = ["t3.small"]
}

variable "node_disk_size" {
  description = "Disk size in GiB for worker nodes."
  type        = number
  default     = 30
}

variable "cloudwatch_log_retention_days" {
  description = "Retention in days for EKS control plane CloudWatch logs."
  type        = number
  default     = 30
}

variable "enable_container_insights" {
  description = "Install the Amazon CloudWatch Observability EKS add-on for Container Insights."
  type        = bool
  default     = true
}

variable "enable_cluster_autoscaler_iam" {
  description = "Create an IRSA role and policy for Cluster Autoscaler. Helm deployment is documented in README."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional tags applied to all supported resources."
  type        = map(string)
  default     = {}
}

