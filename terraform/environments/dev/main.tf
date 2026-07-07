# =============================================================================
# Dev Environment — main.tf
# Wires VPC, IAM, and EKS modules together for the sandbox lab.
#
# Deployment order:
#   1. IAM roles (cluster + nodes)
#   2. VPC (networking + security groups)
#   3. EKS cluster + node group + OIDC (IRSA)
# =============================================================================

locals {
  name_prefix  = "${var.project_name}-${var.environment}"
  cluster_name = local.name_prefix

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
  }
}

# -----------------------------------------------------------------------------
# Step 1: IAM — roles must exist before EKS cluster creation
# -----------------------------------------------------------------------------
module "iam" {
  source = "../../modules/iam"

  name_prefix = local.name_prefix
  tags        = local.common_tags
}

# -----------------------------------------------------------------------------
# Step 2: VPC — network foundation with cost-aware single NAT Gateway
# -----------------------------------------------------------------------------
module "vpc" {
  source = "../../modules/vpc"

  name_prefix  = local.name_prefix
  cluster_name = local.cluster_name
  vpc_cidr     = var.vpc_cidr
  az_count     = 2 # EKS minimum

  tags = local.common_tags
}

# -----------------------------------------------------------------------------
# Step 3: EKS — cluster + managed node group in private subnets
# -----------------------------------------------------------------------------
module "eks" {
  source = "../../modules/eks"

  cluster_name = local.cluster_name
  environment  = var.environment

  cluster_role_arn = module.iam.eks_cluster_role_arn
  node_role_arn    = module.iam.eks_nodes_role_arn

  # EKS control plane spans all subnets; nodes only in private subnets
  subnet_ids         = concat(module.vpc.public_subnet_ids, module.vpc.private_subnet_ids)
  private_subnet_ids = module.vpc.private_subnet_ids

  cluster_security_group_id = module.vpc.eks_cluster_security_group_id

  kubernetes_version      = var.kubernetes_version
  node_instance_types     = var.node_instance_types
  node_desired_size       = var.node_desired_size
  node_min_size           = var.node_min_size
  node_max_size           = var.node_max_size
  node_capacity_type      = var.node_capacity_type
  enable_control_plane_logs = var.enable_control_plane_logs
  enable_irsa             = var.enable_irsa

  tags = local.common_tags

  depends_on = [module.iam, module.vpc]
}
