# Inference Stack: LM Studio

## Best fit by environment

- Development: ✅
- Pilot: ✅ (demo/workbench)
- Production: ⚠️ usually not primary serving stack

## Primary role

Desktop GUI for local model experimentation and rapid model comparison.

## Strengths

- Friendly UI for local experimentation and model evaluation
- Useful for rapid model comparison and prompt iteration
- Built-in model search and download from Hugging Face

## Constraints

- Operational automation is weaker than server-first stacks
- Team reproducibility depends on disciplined configuration sharing
- No native API serving for production workloads

## Minimal setup notes

- Runtime requirements: LM Studio desktop app (macOS, Windows, Linux)
- Typical hardware: local workstation with 8GB+ RAM
- Basic verification command: launch app → load model → send test prompt via UI

## Recommended model class

- 7B–14B quantized for comfortable local iteration

## References (linked artifacts)

- Hardware profile: [Mac mini M4 24GB](../hardware/apple-mac-mini-m4-24gb.md), [MacBook Pro M4 Pro 24GB](../hardware/apple-macbook-pro-m4-pro-24gb.md)
- Environment tier: [Development](../environments/development.md)
- Guide(s): [Offline ChatGPT Service](../../guides/01-offline-chatgpt-service.md)
