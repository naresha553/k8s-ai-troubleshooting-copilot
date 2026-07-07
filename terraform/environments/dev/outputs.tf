# =============================================================================
# Dev Environment — outputs.tf
# Key values displayed after terraform apply.
# =============================================================================

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "Private subnet IDs (for OpenSearch in Phase 3)"
  value       = module.vpc.private_subnet_ids
}

output "cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "Kubernetes API endpoint"
  value       = module.eks.cluster_endpoint
}

output "cluster_oidc_issuer_url" {
  description = "OIDC issuer URL for IRSA"
  value       = module.eks.cluster_oidc_issuer_url
}

output "oidc_provider_arn" {
  description = "OIDC provider ARN for IRSA trust policies"
  value       = module.eks.oidc_provider_arn
}

output "configure_kubectl" {
  description = "Run this command to configure kubectl"
  value       = module.eks.configure_kubectl
}

output "node_group_status" {
  description = "Status of the EKS node group"
  value       = module.eks.node_group_status
}
