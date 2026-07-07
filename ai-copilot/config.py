"""Load environment variables from .env for local development."""

import os
from pathlib import Path

from dotenv import load_dotenv

# Load ai-copilot/.env when the app or scripts start
_ENV_PATH = Path(__file__).resolve().parent / ".env"
load_dotenv(_ENV_PATH)

OPENAI_API_KEY: str | None = os.getenv("OPENAI_API_KEY")
OPENAI_MODEL: str = os.getenv("OPENAI_MODEL", "gpt-4o-mini")
LLM_ENABLED: bool = bool(OPENAI_API_KEY and not OPENAI_API_KEY.startswith("sk-your"))
