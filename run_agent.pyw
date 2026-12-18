"""Windowless entry point used by Task Scheduler (pythonw.exe run_agent.pyw)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
os.chdir(HERE)
sys.path.insert(0, HERE)
sys.argv = ["agent", "serve"]
# pythonw has no console; keep stray output in a file instead of losing it.
os.makedirs(os.path.join(HERE, "data"), exist_ok=True)
sys.stdout = sys.stderr = open(os.path.join(HERE, "data", "console.log"), "a", encoding="utf-8", buffering=1)

from agent.__main__ import main  # noqa: E402

main()
