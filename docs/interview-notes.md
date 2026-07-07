# Interview Notes

Talking points for DevOps/SRE interviews using this project.

## Elevator Pitch (30 seconds)

> "I built a Kubernetes troubleshooting copilot on AWS EKS. It collects pod logs with Fluent Bit, indexes them in OpenSearch with vector embeddings, and uses RAG to answer 'why is this pod failing?' with evidence, kubectl commands, and remediation steps."

## Key Technical Decisions to Discuss

### 1. Cost-Aware Infrastructure

- **Single NAT Gateway** instead of per-AZ — acceptable for dev/sandbox; production would use one per AZ for HA.
- **Minimal node group** (1× t3.small) — scales up via `desired_size` variable.
- **OpenSearch deferred to Phase 3** — discussed cost tradeoffs before enabling.

### 2. Terraform Module Design

- Separated concerns: `vpc`, `iam`, `eks`, `opensearch` modules.
- Environment-specific config in `environments/dev/`.
- Outputs expose kubeconfig command and subnet IDs for downstream modules.

### 3. EKS Security

- Nodes in **private subnets** — no direct internet exposure.
- **IRSA (OIDC)** enabled for pod-level AWS permissions without node-wide credentials.
- Security groups follow least-privilege between control plane and nodes.

### 4. Observability Pipeline (Phases 2–3)

```
Pod logs → Fluent Bit (DaemonSet) → OpenSearch → Vector index → RAG query
```

**Why Fluent Bit?** Lightweight, CNCF graduated, lower resource footprint than Fluentd.

**Why vector search?** Semantic matching — "OOM" queries find "memory limit exceeded" logs.

### 5. RAG Architecture (Phase 4)

| Step | Component | Interview Point |
|------|-----------|-----------------|
| Ingest | Chunk docs + logs, embed, index | Batch vs streaming tradeoff |
| Query | Embed user question | Same model for consistency |
| Retrieve | k-NN search in OpenSearch | Tune k and similarity threshold |
| Generate | LLM with retrieved context | Reduces hallucination vs raw LLM |

### 6. Incident Labs (Phase 5)

Each scenario teaches a **systematic debugging approach**:

1. `kubectl get pods` — observe state
2. `kubectl describe pod` — events and conditions
3. `kubectl logs` — application output
4. Correlate with centralized logs in OpenSearch
5. Apply fix and verify

## Common Interview Questions

**Q: Why EKS over self-managed Kubernetes?**

A: AWS manages the control plane (HA, patching). Tradeoff: ~$73/month control plane cost and AWS-specific integrations.

**Q: How would you secure this in production?**

A: Private EKS endpoint only, VPN/bastion access, IRSA for all AWS API calls, network policies, Pod Security Standards, secrets in AWS Secrets Manager, WAF on ingress.

**Q: How do you handle log volume/cost?**

A: Log retention policies in OpenSearch, index lifecycle management (ILM), filter noisy logs in Fluent Bit, sample debug logs in production.

**Q: What if the LLM hallucinates?**

A: RAG grounds answers in retrieved logs/docs. Return evidence snippets and kubectl commands the user can verify. Rule-based fallback when LLM is unavailable.

## Demo Flow for Interviews

1. Show `terraform plan` — explain module structure
2. `kubectl get pods` — show a failing pod (CrashLoopBackOff)
3. Query the copilot API — show structured response with evidence
4. Run suggested `kubectl` commands live to verify
5. Apply remediation — pod becomes healthy

## Skills Demonstrated

- Infrastructure as Code (Terraform)
- Kubernetes operations and troubleshooting
- Observability (log aggregation)
- AI/ML integration (embeddings, RAG)
- Cost optimization
- Documentation and runbooks
