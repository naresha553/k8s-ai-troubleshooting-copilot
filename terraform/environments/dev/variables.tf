# =============================================================================
# Dev Environment — variables.tf
# All configurable inputs for the sandbox deployment.
# =============================================================================

variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name used in resource naming"
  type        = string
  default     = "k8s-copilot"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version"
  type        = string
  default     = "1.29"
}

# --- Node group (cost-aware defaults) ---

variable "node_instance_types" {
  description = "EC2 instance types for EKS nodes"
  type        = list(string)
  default     = ["t3.small"]
}

variable "node_desired_size" {
  description = "Desired number of EKS worker nodes"
  type        = number
  default     = 1
}

variable "node_min_size" {
  description = "Minimum number of EKS worker nodes"
  type        = number
  default     = 1
}

variable "node_max_size" {
  description = "Maximum number of EKS worker nodes"
  type        = number
  default     = 2
}

variable "node_capacity_type" {
  description = "ON_DEMAND or SPOT (SPOT is cheaper but can be interrupted)"
  type        = string
  default     = "ON_DEMAND"
}

variable "enable_control_plane_logs" {
  description = "Enable EKS control plane logs (small CloudWatch cost)"
  type        = bool
  default     = false
}

variable "enable_irsa" {
  description = "Enable OIDC provider for IAM Roles for Service Accounts"
  type        = bool
  default     = true
}
