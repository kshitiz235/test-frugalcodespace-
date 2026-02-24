# Inference Stack: Ollama (Example)

## Best fit by environment
- Development: ✅
- Pilot: ✅
- Production: ⚠️

## Primary role
Fast local inference runtime for development and small pilot workflows.

## Strengths
- Quick local setup and low friction
- Good fit for iterative prompt/model testing

## Constraints
- Limited controls for high-concurrency production serving
- Large models may hit memory/latency limits on smaller hardware

## Minimal setup notes
- Runtime requirements: local Ollama service
- Typical hardware: Mac mini / MacBook Pro / small GPU workstation
- Basic verification command/check: `ollama run qwen3:8b "hello"`

## Recommended model class
- 7B–14B quantized

## References (linked artifacts)
- Hardware profile: `components/hardware/apple-mac-mini-m4-24gb.md`
- Environment tier: `components/environments/development.md`
- Snippet(s): `snippets/01-ollama-qwen3-development.md`
- Guide(s): `guides/01-offline-chatgpt-service.md`
