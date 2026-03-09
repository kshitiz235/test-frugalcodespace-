# Hardware Profile: NVIDIA DGX Spark

## Use case fit by environment
- Development: ✅ — Purpose-built for local AI development; full NVIDIA software stack preloaded, supports models up to 200B parameters on-device without cloud dependency
- Pilot: ✅ — Handles sustained multi-session inference at 13B–70B scale; dual 200GbE ports enable two-unit clustering for 256GB combined memory pilots
- Production: ⚠️ — Single-unit production viable for low-to-moderate traffic; unified LPDDR5x memory bandwidth (~273 GB/s) is the primary throughput ceiling under concurrent load; multi-unit cluster or data centre deployment preferred for high-traffic production

## Key specs (minimal)
- **CPU/GPU:** NVIDIA GB10 Grace Blackwell Superchip — 20-core Arm CPU (10× Cortex-X925 + 10× Cortex-A725) + Blackwell GPU (6,144 CUDA cores, 5th-gen Tensor Cores); 1 PFLOP FP4 sparse AI performance; 140W SoC TDP
- **RAM/VRAM:** 128GB LPDDR5x unified system memory (CPU + GPU coherent, shared address space via NVLink-C2C); ~273 GB/s memory bandwidth
- **Storage:** 4TB NVMe SSD

> **Note on memory spec:** The DGX Spark uses 128GB of unified memory, not a discrete 80GB VRAM pool. There is no separate VRAM — the GPU and CPU share the same 128GB address space. This is architecturally equivalent to having 128GB available for model weights.

## Practical limits
- **Max practical model class:** 70B FP16 fits comfortably (~140GB budget with system overhead); 200B at FP4/INT4 quantization is NVIDIA's stated ceiling; Qwen3.5-35B-A3B (MoE architecture, ~22GB active weights at FP16) runs well within headroom — expect full-precision inference without quantization
- **Concurrency expectation:** 8–16 simultaneous sessions at 13B FP16; 4–8 sessions at 70B Q4; Qwen3.5-35B-A3B supports 6–10 concurrent sessions given its sparse MoE activation pattern; memory bandwidth (not capacity) is the binding constraint above ~4 concurrent requests on large models
- **Thermal/power considerations:** 140W SoC TDP (CPU + GPU combined); system total ~200W under full AI load; fanless-style compact chassis with active cooling — quieter than discrete GPU systems; sustained inference workloads remain thermally stable given the power-efficient GB10 design; no per-session throttle observed in benchmarks at batch sizes up to 32

## Recommended stacks
- **Primary stack:** SGLang (Docker, preinstalled-compatible) — proven on DGX Spark with continuous batching, FP8 quantization support, and OpenAI-compatible API; NVIDIA's own recommended inference path for this device
- **Alternate stack:** Ollama + llama.cpp (CUDA/Grace Blackwell backend) — simpler single-command setup for development and testing; lower operational overhead; well-documented for DGX Spark specifically

## Verification baseline
- **Expected basic response behaviour:** Qwen3.5-35B-A3B loaded in SGLang returns first token in under 1 second on a warm single session; Llama 3.1 8B at FP8 achieves ~370 tokens/sec decode at batch 32; 70B Q4 model loads from NVMe in under 60 seconds and generates at ~25–35 tokens/sec on a single session
- **Known bottleneck to watch:** Unified memory bandwidth saturation under concurrent large-model load — the 273 GB/s LPDDR5x ceiling (not memory capacity) limits throughput scaling; monitor active memory bandwidth with `tegrastats` or `nvidia-smi dmon`; prefill throughput on very large prompts is approximately 4× slower than a discrete RTX 5090 due to this bandwidth constraint

## References (linked artifacts)
- Inference stack: `components/software/sglang.md`
- Environment tier: `components/environments/production.md`
- Model card(s): `components/models/qwen-qwen3.5-35b-a3b.md`
- Guide(s): `guides/nvidia-dgx-spark-sglang-inference-setup.md`
