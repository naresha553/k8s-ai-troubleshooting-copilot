# OpenSearch Module (Phase 3 — Not Yet Implemented)

> **⚠️ COST WARNING**: Amazon OpenSearch Service is a **paid, high-cost** service.
> Even a minimal dev domain can cost **$50–150+/month**.
>
> **Please confirm you want to proceed before this module is implemented.**

## Planned Design (Cost-Aware)

| Option | Est. Monthly Cost | Tradeoff |
|--------|-------------------|----------|
| OpenSearch `t3.small.search` × 1 | ~$26 + storage | No HA, fine for sandbox |
| OpenSearch `t3.small.search` × 2 | ~$52 + storage | Multi-AZ, more resilient |
| Self-hosted OpenSearch on EKS | Node cost only | More ops work, cheapest |

## Alternative: Amazon OpenSearch Serverless

- Pay per OCU (OpenSearch Compute Unit)
- Can be cheaper for intermittent lab usage
- We'll evaluate during Phase 3 implementation

## What This Module Will Create

- OpenSearch domain in private subnets
- Security group allowing access from EKS nodes
- IAM policy for Fluent Bit (via IRSA)
- Index templates for `k8s-logs-*` and `k8s-docs-*`
- k-NN plugin enabled for vector search

## Status

🔜 **Phase 3** — awaiting your approval for OpenSearch costs.

To proceed, tell me:
1. Preferred option (managed OpenSearch vs self-hosted on EKS)
2. Your monthly budget ceiling for the search layer
