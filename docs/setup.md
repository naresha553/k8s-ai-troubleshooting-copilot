# Setup Guide

## Choose Your Track

| Track | Guide | Status |
|-------|-------|--------|
| **Local (kind + Docker)** | [local/README.md](../local/README.md) | ✅ Recommended |
| **AWS EKS** | This document (below) | ⏸️ Blocked in your sandbox (SCP denies EKS) |

---

## Local Lab (Start Here)

```powershell
# Start Docker Desktop first, then:
.\local\scripts\setup-lab.ps1
```

See **[local/README.md](../local/README.md)** for full instructions.

---

## AWS EKS Setup (When EKS Is Allowed)

Step-by-step instructions to deploy Phase 1 infrastructure on AWS.

## Prerequisites Checklist

- [ ] AWS sandbox account with admin or sufficient IAM permissions
- [ ] AWS CLI configured (`aws sts get-caller-identity` works)
- [ ] Terraform >= 1.5 installed
- [ ] kubectl installed

## Step 1 — Clone and Navigate

```bash
cd k8s-ai-troubleshooting-copilot/terraform/environments/dev
```

## Step 2 — Configure Variables

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:

```hcl
aws_region   = "us-east-1"          # pick a region near you
project_name = "k8s-copilot"
environment  = "dev"
```

## Step 3 — Initialize Terraform

```bash
terraform init
```

Expected output includes: `Terraform has been successfully initialized!`

## Step 4 — Review the Plan

```bash
terraform plan
```

Review resources being created:

- 1 VPC, 2 public + 2 private subnets
- 1 Internet Gateway, **1 NAT Gateway** (cost-aware)
- 1 EKS cluster + 1 managed node group
- IAM roles and security groups

## Step 5 — Apply

```bash
terraform apply
```

Type `yes` when prompted. Apply takes **15–20 minutes** (EKS cluster creation is slow).

## Step 6 — Configure kubectl

```bash
# Use outputs from terraform
terraform output configure_kubectl

# Or manually:
aws eks update-kubeconfig --region us-east-1 --name k8s-copilot-dev
```

## Step 7 — Verify Cluster

```bash
kubectl get nodes
kubectl get pods -A
```

Expected: 1 node in `Ready` state, system pods running in `kube-system`.

## Step 8 — Tear Down (Important!)

```bash
terraform destroy
```

Confirm with `yes`. This stops ongoing charges for NAT Gateway, EKS, and EC2 nodes.

## Troubleshooting Setup Issues

See [troubleshooting.md](troubleshooting.md) for common Terraform and EKS errors.

## Next Steps

After Phase 1 is working:

1. Phase 2: Deploy sample apps — `kubernetes/README.md`
2. Phase 3: Enable OpenSearch (review cost first!)
3. Phase 4: Run the Python copilot — `ai-copilot/README.md`
