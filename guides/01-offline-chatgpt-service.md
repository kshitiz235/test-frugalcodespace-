# Guide: Offline ChatGPT-Style Service (Development)

## Metadata

- **Audience:** Developer / Contributor
- **Difficulty:** Beginner
- **Time Estimate:** 30 minutes
- **Owner:** Frugal AI Docs Team

## Objective

Run a local chat service for development using Ollama + Qwen3.

## Prerequisites

- Hardware: [Mac mini M4 24GB](../components/hardware/apple-mac-mini-m4-24gb.md)
- Software: [Ollama](../components/software/ollama.md)
- Environment: [Development](../components/environments/development.md)

## Steps

1. Execute [Ollama + Qwen3 Development snippet](../snippets/01-ollama-qwen3-development.md).
2. Run 3 prompts: summary, extraction, rewrite.
3. Capture latency and quality notes.

## Verification

- Service starts cleanly.
- Model responds to all 3 prompts.
- No crashes during basic session.

## Troubleshooting

- Slow response: reduce prompt length or switch to smaller model.
- Startup failure: confirm Ollama process and local resources.

## Rollback

- Stop local service and remove test model if required.

## Frugal Lens

- **Cost:** low
- **Sovereignty:** high
- **Maintainability:** high for dev, limited for production scale

## References

- [Qwen3-8B Model Card](../components/models/qwen3-8b.md)
- [Ollama + Qwen3 Development snippet](../snippets/01-ollama-qwen3-development.md)
