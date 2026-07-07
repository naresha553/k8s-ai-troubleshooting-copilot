# IAM Module

IAM roles and policies for EKS.

## Roles Created

| Role | Trust Principal | Policies |
|------|-----------------|----------|
| `*-eks-cluster-role` | `eks.amazonaws.com` | AmazonEKSClusterPolicy, AmazonEKSVPCResourceController |
| `*-eks-node-role` | `ec2.amazonaws.com` | WorkerNode, CNI, ECR ReadOnly |

## Usage

```hcl
module "iam" {
  source = "../../modules/iam"

  name_prefix = "k8s-copilot-dev"
  tags        = { Project = "k8s-copilot" }
}
```

IRSA (OIDC provider) is configured in the **EKS module** after the cluster is created.
