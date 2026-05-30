# ******************** AWS Account Data Source ********************
data "aws_caller_identity" "current" {}

# ******************** AWS Region Data Source ********************
data "aws_region" "current" {}

# ******************** EKS Secrets KMS Key Policy ********************
data "aws_iam_policy_document" "eks_secrets" {
  statement {
    sid = "EnableIamPermissions"

    actions   = ["kms:*"]
    resources = ["*"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
  }

  statement {
    sid = "AllowCloudWatchLogsEncryption"

    actions = [
      "kms:Decrypt",
      "kms:DescribeKey",
      "kms:Encrypt",
      "kms:GenerateDataKey*",
      "kms:ReEncrypt*"
    ]
    resources = ["*"]

    principals {
      type        = "Service"
      identifiers = ["logs.${data.aws_region.current.name}.amazonaws.com"]
    }

    condition {
      test     = "ArnLike"
      variable = "kms:EncryptionContext:aws:logs:arn"
      values   = ["arn:aws:logs:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:log-group:/aws/eks/${var.cluster_name}/cluster*"]
    }
  }
}

# ******************** EKS Secrets KMS Key ********************
resource "aws_kms_key" "eks_secrets" {
  description             = "KMS key for EKS Kubernetes secret envelope encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.eks_secrets.json
}

# ******************** EKS Secrets KMS Alias ********************
resource "aws_kms_alias" "eks_secrets" {
  name          = "alias/${var.cluster_name}-eks-secrets"
  target_key_id = aws_kms_key.eks_secrets.key_id
}

# ******************** EKS Control Plane Log Group ********************
resource "aws_cloudwatch_log_group" "eks_cluster" {
  name              = "/aws/eks/${var.cluster_name}/cluster"
  retention_in_days = var.log_retention_days
  kms_key_id        = aws_kms_key.eks_secrets.arn
}

# ******************** Container Insights Application Log Group ********************
resource "aws_cloudwatch_log_group" "container_insights_application" {
  count = var.enable_container_logs ? 1 : 0

  name              = "/aws/containerinsights/${var.cluster_name}/application"
  retention_in_days = var.log_retention_days
}
