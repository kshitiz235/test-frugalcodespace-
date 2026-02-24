# Hardware Profile: Mac mini (Example)

## Use case fit by environment
- Development: ✅
- Pilot: ✅
- Production: ⚠️

## Key specs (minimal)
- CPU/GPU: Apple Silicon (M-series)
- RAM/VRAM: Unified memory (example: 24GB)
- Storage: SSD (local model/cache dependent)

## Practical limits
- Max practical model class: small-to-mid quantized models (commonly 7B–14B)
- Concurrency expectation: low-to-moderate
- Thermal/power considerations: sustained workloads may reduce responsiveness

## Recommended stacks
- Primary stack: Ollama (development/pilot)
- Alternate stack: vLLM/SGLang (when moving to production-oriented serving)

## Verification baseline
- Expected basic response behavior: prompt returns within practical local latency
- Known bottleneck to watch: memory pressure under large context/model workloads

## References (linked artifacts)
- Inference stack: `components/software/ollama.md`
- Environment tier: `components/environments/development.md`
- Model card(s): `components/models/qwen3-8b.md`
- Guide(s): `guides/01-offline-chatgpt-service.md`
