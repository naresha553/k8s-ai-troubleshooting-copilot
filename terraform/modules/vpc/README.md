# VPC Module

Creates the networking foundation for the EKS cluster.

## Resources Created

| Resource | Count | Purpose |
|----------|-------|---------|
| VPC | 1 | Isolated network (`10.0.0.0/16` default) |
| Public subnets | 2 | NAT Gateway, future public load balancers |
| Private subnets | 2 | EKS nodes, OpenSearch (Phase 3) |
| Internet Gateway | 1 | Public internet access |
| NAT Gateway | **1** | Outbound internet for private subnets |
| Elastic IP | 1 | Static IP for NAT |
| Route tables | 2 | Public (→ IGW), Private (→ NAT) |
| Security groups | 2 | EKS cluster + worker nodes |

## Cost Note

A **single NAT Gateway** saves approximately **$32/month** compared to one per AZ. This is the recommended default for sandbox/dev environments.

## Usage

```hcl
module "vpc" {
  source = "../../modules/vpc"

  name_prefix  = "k8s-copilot-dev"
  cluster_name = "k8s-copilot-dev"
  vpc_cidr     = "10.0.0.0/16"
  az_count     = 2

  tags = {
    Project = "k8s-copilot"
  }
}
```

## Outputs

- `vpc_id`, `public_subnet_ids`, `private_subnet_ids`
- `eks_cluster_security_group_id`, `eks_nodes_security_group_id`
