"""Thin wrapper around the local Ollama server."""
from __future__ import annotations

import json
import logging
import re

import ollama

from .config import settings

log = logging.getLogger(__name__)


class LLMError(RuntimeError):
    pass


def _client() -> ollama.Client:
    return ollama.Client(host=settings()["llm"]["host"])


def check() -> tuple[bool, str]:
    """Is Ollama running and is the configured model installed?"""
    model = settings()["llm"]["model"]
    try:
        names = [m.model for m in _client().list().models]
    except Exception as e:  # noqa: BLE001
        return False, f"Ollama is not reachable at {settings()['llm']['host']} ({e}). Start Ollama."
    if not any(n == model or n.split(":")[0] == model for n in names):
        return False, f"Model '{model}' is not installed. Run: ollama pull {model}"
    return True, model


def chat_json(system: str, user: str, schema: dict, temperature: float | None = None) -> dict:
    cfg = settings()["llm"]
    opts = {"temperature": cfg["temperature"] if temperature is None else temperature, "num_ctx": cfg["num_ctx"]}
    messages = [{"role": "system", "content": system}, {"role": "user", "content": user}]
    last_err = None
    for attempt in range(3):
        try:
            try:
                resp = _client().chat(model=cfg["model"], messages=messages, format=schema, options=opts, think=False)
            except (TypeError, ollama.ResponseError) as e:
                if "think" not in str(e).lower():
                    raise
                resp = _client().chat(model=cfg["model"], messages=messages, format=schema, options=opts)
            content = resp.message.content or ""
            content = re.sub(r"<think>.*?</think>", "", content, flags=re.S).strip()
            return json.loads(content)
        except json.JSONDecodeError as e:
            last_err = e
            log.warning("LLM returned invalid JSON (attempt %s): %s", attempt + 1, e)
        except ollama.ResponseError as e:
            raise LLMError(f"Ollama error: {e}") from e
        except Exception as e:  # connection errors etc.
            raise LLMError(f"Could not reach Ollama: {e}") from e
    raise LLMError(f"Model kept returning invalid JSON: {last_err}")
