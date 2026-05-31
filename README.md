# AWS EKS Terraform Stack

This repository provisions a small AWS EKS environment with a managed control plane and one managed worker node. It creates networking, IAM, security groups, CloudWatch logging, KMS secret encryption, EKS add-ons, and optional Cluster Autoscaler IAM.

## Architecture

```text
AWS account / aws_region

+----------------------------------------------------------------------------------+
| IAM + Observability                                                              |
| - IAM roles: EKS control plane role, managed node role                           |
| - CloudWatch: control plane logs, Container Insights                             |
| - KMS: Kubernetes secret encryption                                              |
+----------------------------------------------------------------------------------+
                                      |
                                      v
+----------------------------------------------------------------------------------+
| EKS control plane                                                                |
| - Kubernetes version: 1.30 default                                               |
| - Uses private subnet ENIs                                                       |
| - Manages the worker node through an EKS managed node group                      |
+----------------------------------------------------------------------------------+
                                      |
                                      v
+----------------------------------------------------------------------------------+
| VPC 10.42.0.0/16                                                                 |
|                                                                                  |
|  Public subnet layer                                                             |
|  +----------------------------+      +----------------------------+              |
|  | AZ-1 public subnet         |      | AZ-2 public subnet         |              |
|  | 10.42.0.0/24               |      | 10.42.1.0/24               |              |
|  | Route: 0.0.0.0/0 -> IGW    |      | Route: 0.0.0.0/0 -> IGW    |              |
|  | NAT Gateway lives here     |      |                            |              |
|  +----------------------------+      +----------------------------+              |
|                 |                                                                |
|                 v                                                                |
|        Internet Gateway                                                          |
|                                                                                  |
|  Private subnet layer                                                            |
|  +----------------------------+      +----------------------------+              |
|  | AZ-1 private subnet        |      | AZ-2 private subnet        |              |
|  | 10.42.10.0/24              |      | 10.42.11.0/24              |              |
|  | Route: 0.0.0.0/0 -> NAT    |      | Route: 0.0.0.0/0 -> NAT    |              |
|  |                            |      |                            |              |
|  | Managed node group subnet  |      | Managed node group subnet  |              |
|  +----------------------------+      +----------------------------+              |
|                 \                         /                                      |
|                  \                       /                                       |
|                   v                     v                                        |
|              +---------------------------------------------------+               |
|              | EKS managed node group                            |               |
|              | - desired/min/max: 1 worker node                  |               |
|              | - instance type: t3.small default                 |               |
|              | - worker runs in one of the private subnets       |               |
|              | - pods run on the worker node                     |               |
|              +---------------------------------------------------+               |
|                                                                                  |
+----------------------------------------------------------------------------------+
```

Default networking values are defined in `variables.tf` and can be overridden per environment. The public subnets support internet-facing load balancers. The managed node group is configured with both private subnets, and its single worker node is launched into one of those private subnets by EKS.

## Layout

- `modules/networking`: VPC, subnets, internet gateway, NAT gateway, and routing.
- `modules/iam`: EKS control plane and worker node IAM roles.
- `modules/eks`: Control plane, managed node group, security groups, add-ons, OIDC, and optional Cluster Autoscaler IAM.
- `modules/observability`: CloudWatch log groups and KMS key.
- `environments/dev`: Deployable environment wrapper with remote state backend.
- `.github/workflows/terraform.yml`: Plan and approval-gated apply workflow.


## Design Notes

- Creates new networking: VPC, two public subnets, two private subnets, routing, IGW, and NAT.
- Runs worker nodes in private subnets with no SSH ingress.
- Enables public and private EKS API access. Restrict `endpoint_public_access_cidrs` before production use.
- Uses one NAT gateway to reduce cost. Use one NAT gateway per AZ for production resilience.
- Encrypts Kubernetes secrets with a customer-managed KMS key.
- Enables all EKS control plane log types and Container Insights.
- Assumes the S3 state bucket and DynamoDB lock table already exist.

## Prerequisites

- Terraform `>= 1.6.0`
- AWS CLI v2
- `kubectl`
- AWS credentials with permission to create VPC, EKS, IAM, KMS, CloudWatch, and EC2 resources
- Existing S3 bucket for Terraform state
- Existing DynamoDB table for Terraform state locking

## Remote State

Remote state is enabled in `environments/dev/backend.tf`. The S3 bucket and DynamoDB lock table must already exist.

Terraform backends cannot use normal input variables, so the backend file uses editable defaults:

```hcl
bucket         = "replace-with-existing-terraform-state-bucket"
key            = "eks/dev/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "replace-with-existing-terraform-lock-table"
encrypt        = true
```

GitHub Actions overrides these values during `terraform init` from repository variables. The root-level `backend.tf.example` is only a reference if you choose to deploy from the repository root.

## GitHub Actions Deployment

The workflow in `.github/workflows/terraform.yml` plans on pull requests and supports manual, approval-gated apply.

```mermaid
flowchart LR
  pr["Pull request<br/>or manual workflow"] --> fmt["terraform fmt"]
  fmt --> init["terraform init<br/>S3 backend + DynamoDB lock"]
  init --> validate["terraform validate"]
  validate --> plan["terraform plan"]
  plan --> display["Display plan<br/>logs + job summary"]
  display --> approval["GitHub Environment approval<br/>dev"]
  approval --> apply["terraform apply<br/>saved plan artifact"]

  state["Remote state<br/>S3 bucket + DynamoDB lock table"] --- init
  state --- apply
```

Configure these GitHub repository variables:

- `AWS_REGION`: AWS region, for example `us-east-1`.
- `TF_STATE_BUCKET`: Existing S3 bucket for Terraform state.
- `TF_STATE_DYNAMODB_TABLE`: Existing DynamoDB lock table.
- `TF_STATE_KEY`: Optional state key. Defaults to `eks/dev/terraform.tfstate`.

Configure this GitHub repository secret:

- `AWS_ROLE_TO_ASSUME`: IAM role ARN used by GitHub Actions through OIDC.

Create a GitHub Environment named `dev` with required reviewers. Pull requests run format, init, validate, and plan. Manual runs with `action=apply` wait for `dev` approval, then apply the saved plan artifact.

## Manual Deploy

From the `dev` environment:

```bash
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
```

Either update the placeholder backend values in `environments/dev/backend.tf`, or pass them during init:

```bash
terraform init \
  -backend-config="bucket=<existing-state-bucket>" \
  -backend-config="key=eks/dev/terraform.tfstate" \
  -backend-config="region=us-east-1" \
  -backend-config="dynamodb_table=<existing-lock-table>" \
  -backend-config="encrypt=true"
terraform plan -out dev-eks.tfplan
terraform apply dev-eks.tfplan
```

If `environments/dev/backend.tf` already has the correct backend values, use:

```bash
terraform init
terraform plan -out dev-eks.tfplan
terraform apply dev-eks.tfplan
```

The repository root is a reusable module. Deploy through `environments/dev` so remote state stays environment-specific.

After apply finishes, configure `kubectl`:

```bash
aws eks update-kubeconfig --region us-east-1 --name dev-eks
kubectl get nodes
```
Note: Deployment with Github Actions workflow is recommended.

## Cluster Autoscaler

When `enable_cluster_autoscaler_iam = true`, Terraform creates the IAM role and IRSA trust policy for `kube-system/cluster-autoscaler`. 

### Deploy Cluster Autoscaler with Helm

1. Get the IAM role ARN from Terraform

Use the `cluster_autoscaler_role_arn` output

2. Add the Helm repo

helm repo add autoscaler https://kubernetes.github.io/autoscaler
helm repo update

3. Create cluster-autoscaler-values.yaml

```
rbac:
  serviceAccount:
    create: true
    name: cluster-autoscaler
    annotations:
      eks.amazonaws.com/role-arn: <cluster_autoscaler_role_arn>

autoDiscovery:
  clusterName: dev-eks

awsRegion: ap-south-1

extraArgs:
  balance-similar-node-groups: "true"
  skip-nodes-with-system-pods: "false"
```

Replace `cluster_autoscaler_role_arn` with the Terraform output.

4. Install Cluster Autoscaler

```
helm upgrade --install cluster-autoscaler \
  autoscaler/cluster-autoscaler \
  -n kube-system \
  --create-namespace \
  -f cluster-autoscaler-values.yaml
```

5. Verify
```
kubectl get pods -n kube-system | grep cluster-autoscaler
kubectl logs -n kube-system deployment/cluster-autoscaler
```

The default node group has `min_size = 1`, `desired_size = 1`, and `max_size = 1`; increase `max_size` before expecting autoscaling.
Note: Ensure your node group has max_size > desired_size, otherwise Cluster Autoscaler cannot scale out. For example:
```
min_size     = 1
desired_size = 1
max_size     = 5
```

## Cleanup

From the same directory where you deployed:

```bash
terraform plan -destroy -out destroy.tfplan
terraform show destroy.tfplan
terraform apply destroy.tfplan
```

If deletion is blocked by Kubernetes load balancers or persistent volumes:

```bash
kubectl delete svc --all --all-namespaces
kubectl delete pvc --all --all-namespaces
```

Then recreate and apply the destroy plan.

## Security Notes

- Restrict `endpoint_public_access_cidrs` before using this outside a sandbox.
- Keep worker nodes in private subnets.
- Avoid adding SSH ingress to the node security group.
- Review IAM permissions before enabling extra add-ons or workloads.
- Prefer remote state with encryption and locking for team usage.
