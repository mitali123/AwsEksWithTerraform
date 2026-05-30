variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days."
  type        = number
}

variable "enable_container_logs" {
  description = "Whether to create the Container Insights application log group."
  type        = bool
  default     = true
}

