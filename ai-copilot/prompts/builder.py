"""Build structured troubleshooting responses from retrieved context."""

from pathlib import Path

PROMPT_PATH = Path(__file__).parent / "troubleshoot.txt"


def load_prompt_template() -> str:
    return PROMPT_PATH.read_text(encoding="utf-8")


def build_rule_based_response(
    question: str,
    doc_hits: list[dict],
    log_hits: list[dict],
) -> dict:
    """
    Generate a structured answer without an LLM.
    Uses the top doc hit for root cause/remediation and log hits for evidence.
    """
    top_doc = doc_hits[0] if doc_hits else {}
    topic = top_doc.get("topic", "unknown")
    title = top_doc.get("title", "Kubernetes issue")
    content = top_doc.get("content", "")

    # Pull kubectl commands from doc content (lines starting with kubectl)
    kubectl_cmds = [
        line.strip().replace("```bash", "").replace("```", "")
        for line in content.splitlines()
        if line.strip().startswith("kubectl")
    ][:5]

    # Build evidence from logs
    evidence = []
    for hit in log_hits[:3]:
        log_line = hit.get("log", "")
        k8s = hit.get("kubernetes", {}) or {}
        pod = k8s.get("pod_name", "unknown-pod")
        ns = k8s.get("namespace_name", "unknown-ns")
        evidence.append(f"[{ns}/{pod}] {log_line[:200]}")

    if not evidence and "crashloop" in question.lower():
        evidence.append("Pod events show Back-off restarting failed container (check kubectl describe pod)")

    remediation = []
    if "Remediation" in content:
        section = content.split("## Remediation Steps")[-1].split("##")[0]
        remediation = [
            line.strip("1234567890. ").strip()
            for line in section.splitlines()
            if line.strip() and not line.startswith("#")
        ][:4]

    return {
        "question": question,
        "root_cause": f"{title}: see documentation topic '{topic}'",
        "summary": content[:400] + ("..." if len(content) > 400 else ""),
        "evidence": evidence,
        "kubectl_commands": kubectl_cmds or [
            "kubectl get pods -A",
            "kubectl describe pod <pod-name> -n <namespace>",
            "kubectl logs <pod-name> -n <namespace> --previous",
        ],
        "remediation_steps": remediation or [
            "Inspect pod events and container logs",
            "Fix the underlying configuration or image issue",
            "Redeploy and verify pod reaches Running state",
        ],
        "sources": {
            "docs": [d.get("source_file", "") for d in doc_hits],
            "log_count": len(log_hits),
        },
    }


def build_llm_prompt(question: str, doc_hits: list[dict], log_hits: list[dict]) -> str:
    """Format context for optional LLM call."""
    template = load_prompt_template()
    doc_context = "\n\n".join(
        f"### {d.get('title', '')}\n{d.get('content', '')}" for d in doc_hits
    )
    log_context = "\n".join(
        f"- {h.get('log', '')[:300]}" for h in log_hits[:5]
    )
    return template.format(
        question=question,
        doc_context=doc_context or "No docs found.",
        log_context=log_context or "No logs found.",
    )
