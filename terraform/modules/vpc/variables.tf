# =============================================================================
# VPC Module — variables.tf
# Input variables for the VPC, subnets, and security groups.
# =============================================================================

variable "name_prefix" {
  description = "Prefix for all resource names (e.g., k8s-copilot-dev)"
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster name — used for subnet tagging (required by AWS LB controller)"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC (default /16 gives plenty of room for subnets)"
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  description = "Number of availability zones to use (minimum 2 for EKS)"
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 2
    error_message = "EKS requires at least 2 availability zones."
  }
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}
