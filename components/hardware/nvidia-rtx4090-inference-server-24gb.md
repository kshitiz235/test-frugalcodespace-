# Hardware Profile: NVIDIA RTX 4090 GPU Inference Server

## Use case fit by environment
- Development: ✅ — Excellent local inference server; 24GB VRAM handles 13B–34B models with room for experimentation and fast iteration
- Pilot: ✅ — Sustains moderate concurrent API workloads with vLLM; well-suited for multi-user pilot deployments at small-to-medium scale
- Production: ⚠️ — Single-GPU architecture limits fault tolerance and peak concurrency; viable for low-traffic production with careful load management, but multi-GPU or clustered setup preferred

## Key specs (minimal)
- **CPU/GPU:** AMD Ryzen (host) + NVIDIA RTX 4090 (Ada Lovelace, 16,384 CUDA cores, 82 TFLOPS FP16)
- **RAM/VRAM:** 24GB GDDR6X VRAM / 64GB DDR5 system RAM
- **Storage:** 1TB NVMe SSD

## Practical limits
- **Max practical model class:** 34B Q4 (fits within 24GB VRAM at ~20GB loaded); 13B full-precision (FP16) fits comfortably at ~26GB — use Q8 variant; 70B requires offloading and is not recommended
- **Concurrency expectation:** 4–8 simultaneous inference sessions at 13B Q4 before latency degrades; 2–4 sessions at 13B FP16; drop to 1–2 for 34B Q4
- **Thermal/power considerations:** 450W TDP at peak; requires robust case airflow or dedicated cooling; sustained inference loads drive GPU to 85–90°C without active cooling management; power draw from full system (CPU + GPU) typically 550–650W under load — ensure PSU headroom ≥850W

## Recommended stacks
- **Primary stack:** vLLM — production-grade OpenAI-compatible inference server with continuous batching and CUDA kernel optimisations; confirmed working per benchmark observations
- **Alternate stack:** Ollama + llama.cpp (CUDA backend) — lighter weight, easier setup for development and single-user testing scenarios

## Verification baseline
- **Expected basic response behaviour:** Llama 3.1 13B Q4_K_M loaded in vLLM returns first token in under 500ms on a warm single session; sustained generation at ~80–120 tokens/sec; model load time under 30 seconds from NVMe
- **Known bottleneck to watch:** VRAM ceiling — running multiple concurrent sessions against a 13B+ model will exhaust 24GB and trigger OOM errors without proper vLLM max-model-len and gpu-memory-utilization tuning; monitor with `nvidia-smi dmon` under load

## References (linked artifacts)
- Inference stack: `components/software/vllm.md`
- Environment tier: `components/environments/pilot.md`
- Model card(s): `components/models/meta-llama-3.1-13b.md`
- Guide(s): `guides/nvidia-rtx4090-vllm-inference-setup.md`
