# Hardware Profile: DGX Spark Equivalent (GPU workstation class)

## Use case fit by environment

- Development: ✅
- Pilot: ✅
- Production: ✅ (if security and ops controls are in place)

## Key specs (minimal)

- CPU/GPU: NVIDIA GPU(s) with dedicated VRAM (e.g., A100, H100, or equivalent)
- RAM/VRAM: 40GB+ VRAM (varies by GPU configuration)
- Storage: NVMe SSD (model storage + fast I/O)

## Practical limits

- Max practical model class: mid-to-large models including 30B–70B+ for pilot/production serving
- Concurrency expectation: moderate-to-high (10+ concurrent requests with proper serving stack)
- Thermal/power considerations: requires datacenter or dedicated GPU workstation cooling

## Recommended stacks

- Primary stack: [vLLM](../software/vllm.md) or [SGLang](../software/sglang.md) (production serving)
- Alternate stack: [Ollama](../software/ollama.md) (quick model testing only)

## Verification baseline

- Expected basic response behavior: API endpoint returns responses under load
- Known bottleneck to watch: GPU memory fragmentation under multi-model or large-context serving

## References (linked artifacts)

- Inference stack: [vLLM](../software/vllm.md), [SGLang](../software/sglang.md)
- Environment tier: [Pilot](../environments/pilot.md), [Production](../environments/production.md)
- Model card(s): [Qwen3-8B](../models/qwen3-8b.md), [Qwen3-VL-8B-Instruct](../models/qwen3-vl-8b-instruct.md)
- Guide(s): [Offline ChatGPT Service](../../guides/01-offline-chatgpt-service.md)
