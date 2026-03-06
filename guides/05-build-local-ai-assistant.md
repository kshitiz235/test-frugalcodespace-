# Guide: Build a Local AI Assistant App

---

## Metadata

| Field | Value |
|---|---|
| **Audience** | DevOps / Analyst / Developer |
| **Difficulty** | Advanced |
| **Time Estimate** | 45 mins |
| **Owner** | AI Platform Team |

---

## Objective

Build a fully local AI assistant as a Python CLI app and optional web UI. The assistant maintains conversation history, supports system prompts, streams responses in real time, and logs all interactions locally. Success means you can chat with your local model in a persistent session — with no cloud, no API keys, and no data leakage.

---

## Prerequisites

### Hardware
- Mac Mini, Apple Silicon, 24 GB RAM minimum
- Guides `01` and `02` completed — Ollama running, `assistant` model built

### Software
- Python 3.11+
- `pip` available
- Optional: Node.js 20+ (for the web UI variant)

### Access / Permissions
- Terminal access
- Write access to a project directory

---

## Steps

### Step 1 — Set up the project

```bash
mkdir -p ~/local-assistant/{logs,config}
cd ~/local-assistant
python3 -m venv .venv
source .venv/bin/activate
pip install requests rich prompt_toolkit
```

Package purposes:
- `requests` — HTTP calls to Ollama API
- `rich` — beautiful terminal output with Markdown rendering
- `prompt_toolkit` — multi-line input, history, and keyboard shortcuts

---

### Step 2 — Create the assistant configuration

```bash
cat > ~/local-assistant/config/assistant.json << 'EOF'
{
  "model": "assistant",
  "ollama_url": "http://localhost:11434",
  "system_prompt": "You are a helpful assistant running entirely on local hardware. Be concise, accurate, and honest about uncertainty.",
  "max_history_turns": 20,
  "stream": true,
  "log_conversations": true,
  "log_dir": "logs"
}
EOF
```

---

### Step 3 — Build the core assistant script

```bash
cat > ~/local-assistant/assistant.py << 'PYEOF'
#!/usr/bin/env python3
"""
Local AI Assistant — powered by Ollama
"""

import json
import os
import sys
import requests
from datetime import datetime
from pathlib import Path
from rich.console import Console
from rich.markdown import Markdown
from rich.panel import Panel
from prompt_toolkit import PromptSession
from prompt_toolkit.history import FileHistory

CONFIG_PATH = Path(__file__).parent / "config" / "assistant.json"
console = Console()


def load_config() -> dict:
    with open(CONFIG_PATH) as f:
        return json.load(f)


def log_turn(log_path: Path, role: str, content: str):
    with open(log_path, "a") as f:
        f.write(json.dumps({"ts": datetime.utcnow().isoformat(), "role": role, "content": content}) + "\n")


def stream_response(cfg: dict, messages: list) -> str:
    url = f"{cfg['ollama_url']}/api/chat"
    payload = {"model": cfg["model"], "messages": messages, "stream": True}
    full_response = ""

    with requests.post(url, json=payload, stream=True, timeout=120) as r:
        r.raise_for_status()
        console.print("\n[bold cyan]Assistant:[/bold cyan] ", end="")
        for line in r.iter_lines():
            if not line:
                continue
            chunk = json.loads(line)
            token = chunk.get("message", {}).get("content", "")
            print(token, end="", flush=True)
            full_response += token
            if chunk.get("done"):
                break

    print()  # newline after stream ends
    return full_response


def main():
    cfg = load_config()
    session_id = datetime.utcnow().strftime("%Y%m%d-%H%M%S")
    log_path = Path(cfg["log_dir"]) / f"session-{session_id}.jsonl"
    log_path.parent.mkdir(exist_ok=True)

    messages = [{"role": "system", "content": cfg["system_prompt"]}]

    history_file = Path.home() / ".local-assistant-history"
    session = PromptSession(history=FileHistory(str(history_file)))

    console.print(Panel.fit(
        "[bold green]Local AI Assistant[/bold green]\n"
        f"Model: [cyan]{cfg['model']}[/cyan]  |  "
        f"Ollama: [cyan]{cfg['ollama_url']}[/cyan]\n"
        "Type [bold]exit[/bold] or [bold]Ctrl+C[/bold] to quit  |  "
        "[bold]/clear[/bold] to reset history",
        title="🤖 Assistant Ready",
    ))

    while True:
        try:
            user_input = session.prompt("\nYou: ").strip()
        except (KeyboardInterrupt, EOFError):
            console.print("\n[dim]Goodbye.[/dim]")
            break

        if not user_input:
            continue
        if user_input.lower() in ("exit", "quit"):
            console.print("[dim]Goodbye.[/dim]")
            break
        if user_input == "/clear":
            messages = [{"role": "system", "content": cfg["system_prompt"]}]
            console.print("[dim]Conversation history cleared.[/dim]")
            continue

        messages.append({"role": "user", "content": user_input})
        if cfg["log_conversations"]:
            log_turn(log_path, "user", user_input)

        try:
            response = stream_response(cfg, messages)
        except requests.exceptions.ConnectionError:
            console.print("[red]Error: Cannot reach Ollama. Is it running? (`brew services start ollama`)[/red]")
            messages.pop()
            continue

        messages.append({"role": "assistant", "content": response})
        if cfg["log_conversations"]:
            log_turn(log_path, "assistant", response)

        # Trim history to avoid unbounded context growth
        max_turns = cfg.get("max_history_turns", 20)
        if len(messages) > max_turns * 2 + 1:
            messages = [messages[0]] + messages[-(max_turns * 2):]


if __name__ == "__main__":
    main()
PYEOF

chmod +x ~/local-assistant/assistant.py
```

---

### Step 4 — Run the assistant

```bash
cd ~/local-assistant
source .venv/bin/activate
python assistant.py
```

You'll see a startup panel, then a `You:` prompt. Type freely — responses stream token by token.

---

### Step 5 — Create a launch alias (optional)

Add to `~/.zshrc`:

```bash
echo 'alias ai="cd ~/local-assistant && source .venv/bin/activate && python assistant.py"' >> ~/.zshrc
source ~/.zshrc
```

Now just type `ai` anywhere to launch your assistant.

---

### Step 6 — (Optional) Launch a minimal web UI with Open WebUI

For a browser-based chat UI that connects to your local Ollama:

```bash
brew install node

# Install Open WebUI via npx (no Docker required)
npx open-webui@latest

# Open http://localhost:3000 in your browser
# Set the Ollama URL to http://localhost:11434
```

---

## Verification

```bash
# Check logs are being written
ls -la ~/local-assistant/logs/

# Inspect a session log
cat ~/local-assistant/logs/session-*.jsonl | python3 -m json.tool | head -40

# Confirm conversation history resets correctly
# Start assistant → chat → type /clear → verify context is gone in follow-up response
```

**Acceptance criteria:**
- Assistant launches without errors
- Responses stream in real time
- `/clear` resets conversation context (model forgets earlier messages)
- Session logs appear in `~/local-assistant/logs/`
- Response latency < 10 seconds for 200-token replies on M2 Mac Mini

---

## Troubleshooting

| Symptom | Likely Cause | Fix |
|---|---|---|
| `ConnectionError` on startup | Ollama service not running | `brew services start ollama` |
| `model not found: assistant` | Custom model not built | Re-run Guide 02, Step 3 |
| Responses not streaming | `stream` set to false | Set `"stream": true` in `config/assistant.json` |
| History not persisting between sessions | `~/.local-assistant-history` not writable | Check permissions: `chmod 644 ~/.local-assistant-history` |
| Context feels short / forgets quickly | `max_history_turns` too low | Increase to `40` in config (uses more RAM) |
| `rich` renders garbled escape codes | Terminal doesn't support 256 colors | Set `TERM=xterm-256color` or use iTerm2 / Warp |

---

## Rollback

To fully remove the assistant:

```bash
deactivate  # exit virtualenv if active
rm -rf ~/local-assistant
sed -i '' '/alias ai=/d' ~/.zshrc
source ~/.zshrc
```

The Ollama models and service are unaffected — see Guide 01 rollback to remove those.

---

## Frugal Lens

| Dimension | Assessment |
|---|---|
| **Cost** | $0 — Python, no paid APIs |
| **Sovereignty** | Conversation logs stored only in `~/local-assistant/logs/` — fully private |
| **Maintainability** | ~150 lines of Python; easily customised or extended |
| **Extensibility** | Add tools, RAG, or file analysis by extending `messages` payload |

---

## References

### Components
- [Ollama Chat API](https://github.com/ollama/ollama/blob/main/docs/api.md#generate-a-chat-completion)
- [Rich library](https://github.com/Textualize/rich)
- [Prompt Toolkit](https://python-prompt-toolkit.readthedocs.io)
- [Open WebUI](https://github.com/open-webui/open-webui)

### Related Guides
- `01-install-ollama.md` — Install Ollama
- `02-run-qwen-local.md` — Configure Qwen models
