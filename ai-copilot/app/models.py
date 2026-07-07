"""Pydantic models for the troubleshooting API."""

from pydantic import BaseModel, Field


class TroubleshootRequest(BaseModel):
    question: str = Field(..., example="Why is crashloop-app in CrashLoopBackOff?")


class TroubleshootResponse(BaseModel):
    question: str
    root_cause: str
    summary: str
    evidence: list[str]
    kubectl_commands: list[str]
    remediation_steps: list[str]
    sources: dict
    llm_used: bool = False
