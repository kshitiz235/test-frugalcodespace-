# Snippet: Ollama + Qwen3 for Development

## Purpose

Run a simple local inference loop for development using Qwen3.

## Commands

```bash
# Install (macOS example)
brew install ollama

# Start Ollama service
ollama serve

# Pull model
ollama pull qwen3:8b

# Run a test prompt
ollama run qwen3:8b "Summarize this design in 5 bullets"
```

## Verification

- `ollama list` shows `qwen3:8b`
- Prompt returns a non-error response in <30s for simple input

## Linked components

- [Ollama](../components/software/ollama.md)
- [Qwen3-8B](../components/models/qwen3-8b.md)
- [Development](../components/environments/development.md)
