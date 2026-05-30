output "cluster_name" {
  description = "EKS cluster name."
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS API endpoint."
  value       = module.eks.cluster_endpoint
}

output "cluster_security_group_id" {
  description = "Security group attached to the EKS control plane."
  value       = module.eks.cluster_security_group_id
}

output "node_security_group_id" {
  description = "Security group attached to the managed node group."
  value       = module.eks.node_security_group_id
}

output "private_subnet_ids" {
  description = "Private subnet IDs used by the worker node group."
  value       = module.networking.private_subnet_ids
}

output "update_kubeconfig_command" {
  description = "Command to configure kubectl access."
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.eks.cluster_name}"
}

output "cluster_autoscaler_role_arn" {
  description = "IAM role ARN for Cluster Autoscaler, when enabled."
  value       = module.eks.cluster_autoscaler_role_arn
}

