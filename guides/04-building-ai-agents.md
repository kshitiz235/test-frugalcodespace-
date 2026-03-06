# Guide: Building AI Agents

## Metadata

**Audience:** DevOps / AI Engineers / Developers  
**Difficulty:** Intermediate  
**Time Estimate:** 90 mins  
**Owner:** AI Engineering Team  

---

## Objective

This guide walks you through building a functional AI agent — a system that uses a language model to reason, plan, and take actions through tools. By the end, you will have a working local agent capable of executing multi-step tasks autonomously using Ollama and a Python-based agent loop.

Success looks like: an agent that accepts a high-level goal, selects and invokes tools, processes results, and produces a final answer — all without human intervention at each step.

---

## Prerequisites

### Hardware

- Mac Mini (24GB RAM minimum) — Tier 1  
- Mac Mini 64GB or Nvidia DGX Spark — Tier 2 (recommended for larger models)

### Software

- Ollama installed and running (`ollama serve`)
- Qwen3.5 9B model pulled (Tier 1) or Qwen3.5-35B-A3B (Tier 2)
- Python 3.10+
- `pip` or `uv` package manager

### Access / Permissions

- Terminal access
- Internet connection (for initial model pull and package install)
- Read/write access to working directory

---

## Steps

### Step 1 — Pull the Model

Open a terminal and pull your target model:

```bash
# Tier 1
ollama pull qwen2.5:9b

# Tier 2
ollama pull qwen2.5:35b
```

Confirm the model is available:

```bash
ollama list
```

---

### Step 2 — Install Python Dependencies

Create a project directory and set up a virtual environment:

```bash
mkdir ai-agent && cd ai-agent
python3 -m venv .venv
source .venv/bin/activate
pip install ollama requests duckduckgo-search
```

---

### Step 3 — Define Your Tools

Tools are functions the agent can call. Create `tools.py`:

```python
# tools.py
import subprocess
from duckduckgo_search import DDGS

def web_search(query: str) -> str:
    """Search the web for a query and return top results."""
    results = DDGS().text(query, max_results=3)
    return "\n".join(f"- {r['title']}: {r['body']}" for r in results)

def run_python(code: str) -> str:
    """Execute a Python code snippet and return stdout."""
    result = subprocess.run(
        ["python3", "-c", code],
        capture_output=True, text=True, timeout=10
    )
    return result.stdout or result.stderr

TOOLS = {
    "web_search": {
        "fn": web_search,
        "description": "Search the web. Input: query string.",
    },
    "run_python": {
        "fn": run_python,
        "description": "Run Python code. Input: code string. Returns stdout.",
    },
}
```

---

### Step 4 — Build the Agent Loop

Create `agent.py`:

```python
# agent.py
import json
import ollama
from tools import TOOLS

SYSTEM_PROMPT = """You are an AI agent. To complete tasks, you may call tools.
When you need a tool, respond ONLY with JSON in this format:
{"tool": "tool_name", "input": "your input here"}

When you have a final answer, respond with plain text starting with FINAL:.
Available tools: """ + ", ".join(f"{k}: {v['description']}" for k, v in TOOLS.items())

def run_agent(goal: str, max_steps: int = 8):
    messages = [
        {"role": "system", "content": SYSTEM_PROMPT},
        {"role": "user", "content": goal},
    ]

    for step in range(max_steps):
        print(f"\n--- Step {step + 1} ---")
        response = ollama.chat(model="qwen2.5:9b", messages=messages)
        reply = response["message"]["content"].strip()
        print(f"Agent: {reply}")

        if reply.startswith("FINAL:"):
            print("\n✅ Agent completed task.")
            print(reply[6:].strip())
            return

        try:
            action = json.loads(reply)
            tool_name = action["tool"]
            tool_input = action["input"]

            if tool_name not in TOOLS:
                result = f"Error: unknown tool '{tool_name}'"
            else:
                result = TOOLS[tool_name]["fn"](tool_input)

            print(f"Tool result: {result[:300]}")
            messages.append({"role": "assistant", "content": reply})
            messages.append({"role": "user", "content": f"Tool result: {result}"})

        except json.JSONDecodeError:
            messages.append({"role": "assistant", "content": reply})
            messages.append({"role": "user", "content": "Please use the tool JSON format or prefix your answer with FINAL:"})

    print("⚠️ Max steps reached without final answer.")

if __name__ == "__main__":
    run_agent("What is the current price of gold per ounce, and what is that in euros if 1 USD = 0.92 EUR?")
```

---

### Step 5 — Run the Agent

```bash
python3 agent.py
```

The agent will loop, calling tools as needed, until it produces a `FINAL:` response or hits the step limit.

---

### Step 6 — Extend the Agent (Optional)

To add a new tool, define it in `tools.py` and add it to the `TOOLS` dict:

```python
def read_file(path: str) -> str:
    with open(path, "r") as f:
        return f.read()

TOOLS["read_file"] = {
    "fn": read_file,
    "description": "Read a local file. Input: file path.",
}
```

No other changes needed — the system prompt is auto-generated from `TOOLS`.

---

## Verification

Run the agent against a simple, verifiable goal:

```bash
python3 -c "from agent import run_agent; run_agent('What is 17 * 34? Use the run_python tool.')"
```

**Expected output:**

- Agent calls `run_python` with `print(17 * 34)`
- Tool result: `578`
- Agent responds with `FINAL: 17 * 34 = 578`

**Acceptance criteria:**

- Agent completes the task in ≤ 3 steps
- Final answer is correct
- No unhandled Python exceptions

---

## Troubleshooting

| Symptom | Likely Cause | Fix |
|---|---|---|
| `ollama: command not found` | Ollama not installed or not in PATH | Install from ollama.com or run `export PATH=$PATH:/usr/local/bin` |
| Model not found error | Model not pulled | Run `ollama pull qwen2.5:9b` |
| Agent loops without stopping | Model not following JSON format | Switch to a larger model (Tier 2) or tighten the system prompt |
| `ModuleNotFoundError` | Dependencies not installed | Run `pip install ollama duckduckgo-search` in the active venv |
| Tool timeout | Code snippet runs too long | Reduce `timeout=` in `run_python` or add input validation |
| `JSONDecodeError` on every step | Model outputting markdown-wrapped JSON | Add `"Do not wrap JSON in backticks"` to system prompt |

---

## Rollback

To cleanly remove the setup:

```bash
# Remove the model
ollama remove qwen2.5:9b

# Remove the project and venv
deactivate
rm -rf ai-agent/
```

No system-level changes are made beyond the Ollama model cache (`~/.ollama/models`).

---

## Frugal Lens

| Dimension | Assessment |
|---|---|
| **Cost** | Minimal — fully local inference, no API fees |
| **Sovereignty** | Complete — model and tool execution stay on-device |
| **Maintainability** | Low overhead — single Python file, no framework lock-in |

---

## References

### Components

- [Ollama Documentation](https://ollama.com/docs)
- [Qwen2.5 Model Card](https://ollama.com/library/qwen2.5)
- [DuckDuckGo Search Python](https://pypi.org/project/duckduckgo-search/)

### Related Guides

- `00-install-ollama.md` — Ollama setup on Mac Mini
- `02-multi-agent-orchestration.md` — Running multiple agents in parallel
- `03-agent-memory.md` — Adding persistent memory to agents
