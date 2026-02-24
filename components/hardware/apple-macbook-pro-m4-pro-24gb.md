# Hardware Profile: MacBook Pro (M4 Pro, 24GB)

## Use case fit by environment

- Development: ✅
- Pilot: ✅ (team demos / mobile setups)
- Production: ⚠️ limited, not ideal for sustained serving

## Key specs (minimal)

- CPU/GPU: Apple M4 Pro (12-core CPU, 16-core GPU)
- RAM/VRAM: 24GB unified memory
- Storage: SSD (local model/cache dependent)

## Practical limits

- Max practical model class: 7B–14B quantized, short-to-medium context workloads
- Concurrency expectation: low (1–3 concurrent requests)
- Thermal/power considerations: thermal and battery profile varies by sustained load

## Recommended stacks

- Primary stack: [Ollama](../software/ollama.md) (development/pilot)
- Alternate stack: [LM Studio](../software/lm-studio.md) (portable demos and evaluation)

## Verification baseline

- Expected basic response behavior: prompt returns within practical local latency
- Known bottleneck to watch: thermal throttling under sustained inference

## References (linked artifacts)

- Inference stack: [Ollama](../software/ollama.md)
- Environment tier: [Development](../environments/development.md)
- Model card(s): [Qwen3-8B](../models/qwen3-8b.md)
- Guide(s): [Offline ChatGPT Service](../../guides/01-offline-chatgpt-service.md)
