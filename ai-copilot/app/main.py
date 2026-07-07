"""
FastAPI troubleshooting copilot — Phases 3-4.

RAG pipeline:
  1. Embed user question
  2. Vector-search k8s-docs index
  3. Keyword-search k8s-logs-* indices
  4. LLM response when OPENAI_API_KEY is set in .env (else rule-based fallback)

Run:
  cd ai-copilot
  copy .env.example .env    # add your OpenAI key
  uvicorn app.main:app --reload --port 8000
"""

import logging

from fastapi import FastAPI, HTTPException

import config  # noqa: F401 — loads .env on import
from app.models import TroubleshootRequest, TroubleshootResponse
from config import LLM_ENABLED, OPENAI_MODEL
from llm.client import generate_llm_response
from prompts.builder import build_rule_based_response
from retriever.opensearch_client import get_client, search_docs, search_logs

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(
    title="K8s Troubleshooting Copilot",
    description="RAG-powered Kubernetes troubleshooting assistant",
    version="0.2.0",
)


@app.get("/health")
def health():
    """Health check — OpenSearch + LLM configuration status."""
    try:
        client = get_client()
        os_ok = client.ping()
    except Exception as exc:
        raise HTTPException(status_code=503, detail=str(exc)) from exc

    return {
        "status": "ok" if os_ok else "degraded",
        "opensearch": os_ok,
        "llm_enabled": LLM_ENABLED,
        "llm_model": OPENAI_MODEL if LLM_ENABLED else None,
    }


@app.post("/api/v1/troubleshoot", response_model=TroubleshootResponse)
def troubleshoot(req: TroubleshootRequest):
    """
    Answer a troubleshooting question using RAG over docs + logs.
    Uses OpenAI when OPENAI_API_KEY is set in ai-copilot/.env
    """
    client = get_client()

    try:
        doc_hits = search_docs(client, req.question)
        log_hits = search_logs(client, req.question)
    except Exception as exc:
        raise HTTPException(
            status_code=503,
            detail=f"OpenSearch query failed: {exc}. Run scripts/index_docs.py and ensure Fluent Bit is shipping logs.",
        ) from exc

    if LLM_ENABLED:
        try:
            llm_result = generate_llm_response(req.question, doc_hits, log_hits)
            return TroubleshootResponse(
                question=req.question,
                root_cause=llm_result["root_cause"],
                summary=llm_result["summary"],
                evidence=llm_result["evidence"],
                kubectl_commands=llm_result["kubectl_commands"],
                remediation_steps=llm_result["remediation_steps"],
                sources={
                    "docs": [d.get("source_file") for d in doc_hits],
                    "log_count": len(log_hits),
                },
                llm_used=True,
            )
        except Exception as exc:
            logger.warning("LLM call failed, falling back to rule-based: %s", exc)

    result = build_rule_based_response(req.question, doc_hits, log_hits)
    return TroubleshootResponse(**result, llm_used=False)
