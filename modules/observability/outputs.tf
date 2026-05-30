output "eks_cluster_log_group_name" {
  description = "CloudWatch log group name for EKS control plane logs."
  value       = aws_cloudwatch_log_group.eks_cluster.name
}

output "eks_secrets_kms_key_arn" {
  description = "KMS key ARN used for EKS secret encryption."
  value       = aws_kms_key.eks_secrets.arn
}

