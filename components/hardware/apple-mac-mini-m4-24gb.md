# Hardware Profile: Apple Mac mini (M4, 24GB)

## Use case fit by environment

- Development: ✅
- Pilot: ✅ (small scope)
- Production: ⚠️ only for low-concurrency internal workloads

## Key specs (minimal)

- CPU/GPU: Apple M4 (10-core CPU, 10-core GPU)
- RAM/VRAM: 24GB unified memory
- Storage: SSD (local model/cache dependent)

## Practical limits

- Max practical model class: 7B–14B quantized for stable local iteration
- Concurrency expectation: low (1–3 concurrent requests)
- Thermal/power considerations: sustained inference workloads may reduce responsiveness

## Recommended stacks

- Primary stack: [Ollama](../software/ollama.md) (development/pilot)
- Alternate stack: [LM Studio](../software/lm-studio.md) (model evaluation)

## Verification baseline

- Expected basic response behavior: prompt returns within practical local latency (<5s for short input)
- Known bottleneck to watch: memory pressure under large context/model workloads

## References (linked artifacts)

- Inference stack: [Ollama](../software/ollama.md)
- Environment tier: [Development](../environments/development.md)
- Model card(s): [Qwen3-8B](../models/qwen3-8b.md)
- Guide(s): [Offline ChatGPT Service](../../guides/01-offline-chatgpt-service.md)
