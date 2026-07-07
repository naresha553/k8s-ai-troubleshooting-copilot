# =============================================================================
# EKS Module — variables.tf
# =============================================================================

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "environment" {
  description = "Environment label (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "kubernetes_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.29"
}

variable "cluster_role_arn" {
  description = "ARN of the IAM role for the EKS cluster"
  type        = string
}

variable "node_role_arn" {
  description = "ARN of the IAM role for EKS worker nodes"
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs for the EKS cluster (public + private)"
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for worker nodes"
  type        = list(string)
}

variable "cluster_security_group_id" {
  description = "Security group ID for the EKS control plane"
  type        = string
}

# --- Node group sizing (cost-aware defaults) ---

variable "node_instance_types" {
  description = "EC2 instance types for the node group"
  type        = list(string)
  default     = ["t3.small"] # ~$15/month — smallest practical for EKS workloads
}

variable "node_desired_size" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 1
}

variable "node_min_size" {
  description = "Minimum number of worker nodes"
  type        = number
  default     = 1
}

variable "node_max_size" {
  description = "Maximum number of worker nodes"
  type        = number
  default     = 2
}

variable "node_disk_size" {
  description = "Disk size in GB for each worker node"
  type        = number
  default     = 20
}

variable "node_capacity_type" {
  description = "ON_DEMAND or SPOT (SPOT is ~70% cheaper but can be interrupted)"
  type        = string
  default     = "ON_DEMAND"
}

# --- Cluster endpoint access ---

variable "endpoint_public_access" {
  description = "Allow public access to the Kubernetes API (easier for sandbox)"
  type        = bool
  default     = true
}

variable "endpoint_private_access" {
  description = "Allow private access to the Kubernetes API from within VPC"
  type        = bool
  default     = true
}

variable "enable_control_plane_logs" {
  description = "Enable EKS control plane logs to CloudWatch (small extra cost)"
  type        = bool
  default     = false # Off by default to save cost
}

variable "enable_irsa" {
  description = "Create OIDC provider for IAM Roles for Service Accounts (IRSA)"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}
