# =============================================================================
# EKS Module — main.tf
# Creates an EKS cluster with a single managed node group.
#
# Cost note: defaults to 1× t3.small node. Increase only when needed.
# =============================================================================

# -----------------------------------------------------------------------------
# EKS Cluster
# -----------------------------------------------------------------------------
resource "aws_eks_cluster" "main" {
  name     = var.cluster_name
  role_arn = var.cluster_role_arn
  version  = var.kubernetes_version

  vpc_config {
    subnet_ids              = var.subnet_ids
    security_group_ids      = [var.cluster_security_group_id]
    endpoint_public_access  = var.endpoint_public_access
    endpoint_private_access = var.endpoint_private_access
  }

  # Enable control plane logging (optional; small additional CloudWatch cost)
  enabled_cluster_log_types = var.enable_control_plane_logs ? [
    "api", "audit", "authenticator", "controllerManager", "scheduler"
  ] : []

  tags = var.tags
}

# -----------------------------------------------------------------------------
# EKS Managed Node Group
# Nodes run in private subnets; AWS manages AMI updates and draining.
# -----------------------------------------------------------------------------
resource "aws_eks_node_group" "main" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "${var.cluster_name}-nodes"
  node_role_arn   = var.node_role_arn
  subnet_ids      = var.private_subnet_ids

  scaling_config {
    desired_size = var.node_desired_size
    min_size     = var.node_min_size
    max_size     = var.node_max_size
  }

  instance_types = var.node_instance_types
  capacity_type  = var.node_capacity_type # ON_DEMAND or SPOT (SPOT is cheaper)

  # Disk size for container images and logs
  disk_size = var.node_disk_size

  # Rolling update strategy
  update_config {
    max_unavailable = 1
  }

  labels = {
    role        = "general"
    environment = var.environment
  }

  tags = merge(var.tags, {
    Name = "${var.cluster_name}-node"
  })

  depends_on = [
    aws_eks_cluster.main
  ]

  lifecycle {
    ignore_changes = [scaling_config[0].desired_size] # Allow cluster autoscaler to adjust
  }
}

# -----------------------------------------------------------------------------
# aws-auth / EKS access — for sandbox, cluster creator gets admin via IAM
# In production, use EKS Access Entries API instead.
# -----------------------------------------------------------------------------

# Data source to verify cluster is reachable after creation
data "aws_eks_cluster" "main" {
  name = aws_eks_cluster.main.name

  depends_on = [aws_eks_node_group.main]
}

data "aws_eks_cluster_auth" "main" {
  name = aws_eks_cluster.main.name
}

# -----------------------------------------------------------------------------
# IRSA — OIDC Provider (Phase 3: pod-level IAM roles for Fluent Bit, etc.)
# Created after cluster; enables IAM Roles for Service Accounts.
# -----------------------------------------------------------------------------
data "tls_certificate" "eks" {
  count = var.enable_irsa ? 1 : 0
  url   = aws_eks_cluster.main.identity[0].oidc[0].issuer
}

resource "aws_iam_openid_connect_provider" "eks" {
  count = var.enable_irsa ? 1 : 0

  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.eks[0].certificates[0].sha1_fingerprint]
  url             = aws_eks_cluster.main.identity[0].oidc[0].issuer

  tags = var.tags
}
