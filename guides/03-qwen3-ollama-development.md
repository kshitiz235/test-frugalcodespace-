# Guide: Qwen3 Local Inference on Ollama (Development)

## Metadata
- **Audience:** Developer / Contributor
- **Difficulty:** Beginner
- **Time Estimate:** 20 minutes
- **Owner:** Frugal AI Docs Team

## Objective
Get Qwen3 running locally with Ollama for development testing.

## Prerequisites
- Hardware: `components/hardware/apple-mac-mini-m4-24gb.md` (or equivalent)
- Software: `components/software/ollama.md`
- Environment: `components/environments/development.md`

## Steps
1. Follow `snippets/01-ollama-qwen3-development.md` commands.
2. Run two different prompts (summary + extraction) and capture outcomes.
3. Record any performance constraints in your PR notes.

## Verification
- `ollama list` includes `qwen3:8b`
- Both prompts return valid responses
- No service crash during run

## Troubleshooting
- If model pull fails, verify network and retry.
- If responses are slow, reduce prompt length and confirm local resources are not saturated.

## Rollback
- Stop local Ollama process.
- Remove test model if needed: `ollama rm qwen3:8b`

## Frugal Lens
- **Cost:** low
- **Sovereignty:** strong local control
- **Maintainability:** simple for development; not ideal for production scaling

## References
- `components/models/qwen3-8b.md`
- `snippets/01-ollama-qwen3-development.md`
- `snippets/02-stack-selection-matrix.md`
