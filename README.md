# Kubernetes Troubleshooting Copilot

A hands-on DevOps + AI lab for Kubernetes troubleshooting: centralized logging, vector search, and a RAG-powered Python copilot.

## Two Deployment Tracks

| Track | When to use | Cost |
|-------|-------------|------|
| **Local (recommended)** | EKS blocked in sandbox, or learning offline | **$0** |
| **AWS EKS** | Sandbox allows EKS | ~$120/month |

> Your sandbox account blocks `eks:CreateCluster` via SCP — **use the local track**.

## Quick Start (Local Lab)

```powershell
# 1. Start Docker Desktop (wait until "Engine running")

# 2. Bootstrap everything
.\local\scripts\setup-lab.ps1

# 3. Verify
kubectl get pods -n demo
kubectl describe pod -n demo -l app=crashloop-app   # practice troubleshooting
```

Full guide: **[local/README.md](local/README.md)**

## What This Project Does

1. **Phase 1**: Infrastructure — local kind cluster **or** AWS EKS (Terraform)
2. **Phase 2**: Sample apps (nginx + CrashLoopBackOff) + Fluent Bit log collection
3. **Phase 3**: OpenSearch for logs + documentation vector search
4. **Phase 4**: Python AI copilot with RAG
5. **Phase 5**: Incident labs (ImagePullBackOff, OOMKilled, etc.)

## Architecture

```
User Question → Python Copilot → OpenSearch (logs + docs) → LLM → Root Cause + kubectl commands
                     ↑
              Fluent Bit ← Pod logs (nginx, crashloop, incidents)
```

See [docs/architecture.md](docs/architecture.md).

## Repository Structure

```
k8s-ai-troubleshooting-copilot/
├── local/              # ★ Local lab (kind + Docker OpenSearch) — START HERE
├── kubernetes/         # Apps, logging, incident manifests
├── ai-copilot/         # Python RAG API (Phase 4)
├── terraform/          # AWS EKS track (optional, if your account allows EKS)
└── docs/               # Setup, troubleshooting, interview notes
```

## Prerequisites (Local Track)

| Tool | Purpose |
|------|---------|
| Docker Desktop | Runs kind + OpenSearch |
| kubectl | Manage the cluster |
| Helm | Install Fluent Bit |
| Python 3.11+ | AI copilot (Phase 4) |

## Phases Roadmap

| Phase | Status | Description |
|-------|--------|-------------|
| 1 | ✅ Local ready | kind cluster + Docker OpenSearch |
| 1 | ⏸️ AWS paused | EKS blocked by sandbox SCP |
| 2 | ✅ Ready | nginx + crashloop apps, Fluent Bit |
| 3 | ✅ Ready | OpenSearch + vector search + doc indexing |
| 4 | ✅ Ready | Python RAG copilot API |
| 5 | 🔜 Next | Incident scenario labs |

## Documentation

- [Local Lab Setup](local/README.md) — **start here**
- [AWS Setup](docs/setup.md) — if EKS becomes available
- [Architecture](docs/architecture.md)
- [Troubleshooting](docs/troubleshooting.md)
- [Interview Notes](docs/interview-notes.md)

## Teardown

```powershell
.\local\scripts\teardown-lab.ps1   # local — $0
# terraform destroy                 # AWS track only
```

## License

MIT — suitable for portfolio and learning use.
