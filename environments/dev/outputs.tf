output "cluster_name" {
  value = module.eks_stack.cluster_name
}

output "cluster_endpoint" {
  value = module.eks_stack.cluster_endpoint
}

output "update_kubeconfig_command" {
  value = module.eks_stack.update_kubeconfig_command
}

output "cluster_autoscaler_role_arn" {
  value = module.eks_stack.cluster_autoscaler_role_arn
}

