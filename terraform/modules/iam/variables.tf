# =============================================================================
# IAM Module — variables.tf
# =============================================================================

variable "name_prefix" {
  description = "Prefix for IAM role names"
  type        = string
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}
