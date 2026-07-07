# Architecture

## High-Level Design

This lab simulates a production-style Kubernetes troubleshooting workflow at sandbox scale.

```mermaid
flowchart TB
    subgraph AWS["AWS Account (Sandbox)"]
        subgraph VPC["VPC"]
            subgraph Public["Public Subnets"]
                NAT["NAT Gateway (single, cost-aware)"]
                IGW["Internet Gateway"]
            end
            subgraph Private["Private Subnets"]
                EKS["EKS Cluster"]
                Nodes["Managed Node Group"]
                OS["OpenSearch (Phase 3)"]
            end
        end
    end

    subgraph K8s["Kubernetes Workloads (Phase 2+)"]
        Apps["Sample Apps"]
        Fail["Failing Apps"]
        FB["Fluent Bit DaemonSet"]
    end

    subgraph AI["AI Copilot (Phase 4)"]
        API["Python FastAPI"]
        Emb["Embeddings"]
        RAG["RAG Retriever"]
        LLM["LLM (optional)"]
    end

    User["Engineer / Interview Candidate"] --> API
    Apps --> FB
    Fail --> FB
    FB --> OS
    API --> Emb --> OS
    OS --> RAG --> LLM
    LLM --> User
    EKS --> Nodes
    Nodes --> Apps
    Nodes --> Fail
    Nodes --> FB
    Private --> NAT --> IGW
```

## Phase 1 — Infrastructure (Current)

### VPC Layout

| Component | Design Choice | Why |
|-----------|---------------|-----|
| AZs | 2 availability zones | EKS minimum requirement |
| Public subnets | 2 (one per AZ) | NAT Gateway, future load balancers |
| Private subnets | 2 (one per AZ) | EKS nodes, OpenSearch |
| NAT Gateway | **1 shared** | Saves ~$32/month vs per-AZ NAT |
| Internet Gateway | 1 | Outbound internet for NAT |

### EKS Layout

| Component | Design Choice | Why |
|-----------|---------------|-----|
| Control plane | AWS-managed | No worker management for control plane |
| Node group | 1× t3.small (configurable) | Lowest viable dev cost |
| Endpoint access | Public + private | Easier sandbox access; tighten for prod |
| IRSA (OIDC) | Enabled | Secure pod-level AWS permissions (Phase 3) |

### Security Groups

- **Cluster SG**: Allows control plane ↔ node communication on port 443.
- **Node SG**: Allows node-to-node, node-to-cluster, and outbound internet (via NAT).

## Phase 2 — Kubernetes Workloads (Planned)

- `nginx` healthy baseline app
- `crashloop-app` intentional CrashLoopBackOff
- Fluent Bit DaemonSet shipping logs to OpenSearch

## Phase 3 — OpenSearch (Planned)

Two indices:

1. `k8s-logs-*` — container stdout/stderr from Fluent Bit
2. `k8s-docs-*` — chunked Kubernetes troubleshooting documentation with vector embeddings

## Phase 4 — AI Copilot (Planned)

RAG pipeline:

1. User asks: *"Why is payment-service in CrashLoopBackOff?"*
2. Embed the question
3. Vector search logs + docs in OpenSearch
4. Build prompt with retrieved context
5. LLM (or rule-based fallback) returns structured answer

## Phase 5 — Incident Labs (Planned)

Each lab deploys a broken workload with a guided troubleshooting path.

## Cost Awareness

See root [README.md](../README.md#estimated-monthly-cost-dev-environment).

Before enabling paid services in later phases, review cost estimates and confirm with your sandbox budget.
