"""OpenAI LLM client for RAG-enhanced troubleshooting responses."""

import json
import logging

from openai import OpenAI

from config import OPENAI_API_KEY, OPENAI_MODEL
from prompts.builder import build_llm_prompt

logger = logging.getLogger(__name__)


def generate_llm_response(
    question: str,
    doc_hits: list[dict],
    log_hits: list[dict],
) -> dict:
    """
    Call OpenAI with retrieved context and return parsed JSON fields.
    Raises on API or parse errors so the caller can fall back to rule-based mode.
    """
    if not OPENAI_API_KEY:
        raise ValueError("OPENAI_API_KEY is not configured")

    client = OpenAI(api_key=OPENAI_API_KEY)
    prompt = build_llm_prompt(question, doc_hits, log_hits)

    logger.info("Calling OpenAI model=%s", OPENAI_MODEL)
    completion = client.chat.completions.create(
        model=OPENAI_MODEL,
        messages=[
            {
                "role": "system",
                "content": (
                    "You are a Kubernetes SRE expert. "
                    "Answer only using the provided documentation and logs. "
                    "Respond with valid JSON only."
                ),
            },
            {"role": "user", "content": prompt},
        ],
        response_format={"type": "json_object"},
        temperature=0.2,
    )

    raw = completion.choices[0].message.content
    data = json.loads(raw)

    return {
        "root_cause": data.get("root_cause", ""),
        "summary": data.get("summary", data.get("root_cause", "")),
        "evidence": data.get("evidence", []),
        "kubectl_commands": data.get("kubectl_commands", []),
        "remediation_steps": data.get("remediation_steps", []),
    }
