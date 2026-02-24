# Inference Stack: Ollama

## Best fit by environment

- Development: ✅
- Pilot: ✅ (small, internal)
- Production: ⚠️ limited scale use cases

## Primary role

Fast local inference runtime for development and small pilot workflows.

## Strengths

- Fast local setup with minimal configuration
- Great for model testing and developer workflows
- Built-in model management (`ollama pull`, `ollama list`)

## Constraints

- Not ideal for high-concurrency production serving
- Advanced serving controls are limited vs dedicated API stacks
- No native multi-GPU distribution

## Minimal setup notes

- Runtime requirements: local Ollama service (macOS, Linux, Windows)
- Typical hardware: Mac mini / MacBook Pro / small GPU workstation
- Basic verification command: `ollama run qwen3:8b "hello"`

## Recommended model class

- 7B–14B quantized for stable local iteration

## References (linked artifacts)

- Hardware profile: [Mac mini M4 24GB](../hardware/apple-mac-mini-m4-24gb.md)
- Environment tier: [Development](../environments/development.md)
- Snippet(s): [Ollama + Qwen3 Development](../../snippets/01-ollama-qwen3-development.md)
- Guide(s): [Offline ChatGPT Service](../../guides/01-offline-chatgpt-service.md)
