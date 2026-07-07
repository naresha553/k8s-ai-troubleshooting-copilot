# AI Copilot (Phases 3-4)

Python RAG API for Kubernetes troubleshooting.

## Quick Start

```powershell
# After local lab is running:
.\local\scripts\setup-phase3.ps1

# Start API
cd ai-copilot
uvicorn app.main:app --reload --port 8000
```

## API

### Health check
```
GET http://localhost:8000/health
```

### Troubleshoot
```
POST http://localhost:8000/api/v1/troubleshoot
Content-Type: application/json

{
  "question": "Why is crashloop-app in CrashLoopBackOff?"
}
```

Response includes:
- `root_cause`
- `evidence` (from OpenSearch logs)
- `kubectl_commands`
- `remediation_steps`

## Optional LLM (OpenAI)

1. Get an API key from https://platform.openai.com/api-keys
2. Enable LLM responses:

```powershell
# Option A — pass key directly
.\local\scripts\enable-llm.ps1 -ApiKey "sk-your-key-here"

# Option B — edit .env manually
copy ai-copilot\.env.example ai-copilot\.env
# Edit ai-copilot\.env and set OPENAI_API_KEY
.\local\scripts\enable-llm.ps1
```

3. Verify LLM is active:

```powershell
Invoke-RestMethod http://127.0.0.1:8000/health
# llm_enabled should be true
```

Responses will show `"llm_used": true` in the JSON output.
Uses `gpt-4o-mini` by default (~$0.001 per query). Change `OPENAI_MODEL` in `.env` if needed.

## Project Layout

```
ai-copilot/
├── app/main.py           # FastAPI endpoints
├── embeddings/embedder.py # Local sentence-transformers
├── retriever/             # OpenSearch queries
├── prompts/               # LLM prompt templates
└── scripts/
    ├── setup_indices.py   # Create k8s-docs index
    └── index_docs.py      # Chunk + embed + index docs
```

## Re-index docs after editing

```powershell
cd ai-copilot
python scripts/index_docs.py
```
