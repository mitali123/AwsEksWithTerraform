output "cluster_name" {
  description = "EKS cluster name."
  value       = aws_eks_cluster.this.name
}

output "cluster_endpoint" {
  description = "EKS API endpoint."
  value       = aws_eks_cluster.this.endpoint
}

output "cluster_security_group_id" {
  description = "Security group attached to the control plane."
  value       = aws_security_group.cluster.id
}

output "node_security_group_id" {
  description = "Security group attached to worker nodes."
  value       = aws_security_group.nodes.id
}

output "cluster_autoscaler_role_arn" {
  description = "Cluster Autoscaler IAM role ARN."
  value       = var.enable_cluster_autoscaler_iam ? aws_iam_role.cluster_autoscaler[0].arn : null
}

