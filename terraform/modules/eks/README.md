# EKS Module

Creates an Amazon EKS cluster with a managed node group.

## Resources Created

| Resource | Default | Purpose |
|----------|---------|---------|
| EKS Cluster | 1 | Managed Kubernetes control plane |
| Managed Node Group | 1× t3.small | Runs your workloads |

## Cost Note

| Setting | Default | Monthly Impact |
|---------|---------|----------------|
| Instance type | `t3.small` | ~$15/node |
| Node count | 1 | Minimal viable cluster |
| Control plane logs | Off | Saves CloudWatch costs |
| Capacity type | ON_DEMAND | Use SPOT for ~70% savings (less stable) |

EKS control plane is **~$73/month** regardless of node count.

## Usage

```hcl
module "eks" {
  source = "../../modules/eks"

  cluster_name              = "k8s-copilot-dev"
  cluster_role_arn          = module.iam.eks_cluster_role_arn
  node_role_arn             = module.iam.eks_nodes_role_arn
  subnet_ids                = concat(module.vpc.public_subnet_ids, module.vpc.private_subnet_ids)
  private_subnet_ids        = module.vpc.private_subnet_ids
  cluster_security_group_id = module.vpc.eks_cluster_security_group_id

  node_instance_types = ["t3.small"]
  node_desired_size   = 1
}
```

## Verify After Apply

```bash
aws eks update-kubeconfig --region <region> --name <cluster-name>
kubectl get nodes
kubectl get pods -A
```
