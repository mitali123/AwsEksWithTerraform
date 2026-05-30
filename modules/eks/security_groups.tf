# ******************** EKS Control Plane Security Group ********************
resource "aws_security_group" "cluster" {
  name        = "${var.cluster_name}-cluster-sg"
  description = "EKS control plane security group"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.cluster_name}-cluster-sg"
  }
}

# ******************** EKS Managed Node Security Group ********************
resource "aws_security_group" "nodes" {
  name        = "${var.cluster_name}-nodes-sg"
  description = "EKS managed node group security group"
  vpc_id      = var.vpc_id

  tags = {
    Name                                             = "${var.cluster_name}-nodes-sg"
    "kubernetes.io/cluster/${var.cluster_name}" = "owned"
  }
}

# ******************** Control Plane Ingress From Nodes ********************
resource "aws_security_group_rule" "cluster_ingress_from_nodes" {
  type                     = "ingress"
  description              = "Allow worker nodes to communicate with the control plane"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.cluster.id
  source_security_group_id = aws_security_group.nodes.id
}

# ******************** Control Plane Egress To Nodes ********************
resource "aws_security_group_rule" "cluster_egress_to_nodes" {
  type                     = "egress"
  description              = "Allow control plane to reach worker node webhooks and kubelet"
  from_port                = 10250
  to_port                  = 65535
  protocol                 = "tcp"
  security_group_id        = aws_security_group.cluster.id
  source_security_group_id = aws_security_group.nodes.id
}

# ******************** Node Ingress From Node Security Group ********************
resource "aws_security_group_rule" "nodes_ingress_self" {
  type              = "ingress"
  description       = "Allow pods and node services to communicate within the node group"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  security_group_id = aws_security_group.nodes.id
  self              = true
}

# ******************** Node Ingress From Control Plane ********************
resource "aws_security_group_rule" "nodes_ingress_from_cluster" {
  type                     = "ingress"
  description              = "Allow control plane traffic to worker nodes"
  from_port                = 10250
  to_port                  = 65535
  protocol                 = "tcp"
  security_group_id        = aws_security_group.nodes.id
  source_security_group_id = aws_security_group.cluster.id
}

# ******************** Node Egress To HTTPS Endpoints ********************
resource "aws_security_group_rule" "nodes_egress_https" {
  type              = "egress"
  description       = "Allow nodes to reach AWS APIs, registries, and package endpoints over HTTPS"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.nodes.id
}

# ******************** Node Egress To Node Security Group ********************
resource "aws_security_group_rule" "nodes_egress_self" {
  type              = "egress"
  description       = "Allow pod and node traffic within the node group"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  security_group_id = aws_security_group.nodes.id
  self              = true
}

# ******************** Node Egress DNS TCP ********************
resource "aws_security_group_rule" "nodes_egress_dns_tcp" {
  type              = "egress"
  description       = "Allow TCP DNS resolution"
  from_port         = 53
  to_port           = 53
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.nodes.id
}

# ******************** Node Egress DNS UDP ********************
resource "aws_security_group_rule" "nodes_egress_dns_udp" {
  type              = "egress"
  description       = "Allow UDP DNS resolution"
  from_port         = 53
  to_port           = 53
  protocol          = "udp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.nodes.id
}
