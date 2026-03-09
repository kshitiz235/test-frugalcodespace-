# Inference Stack: vLLM

## Best fit by environment

| Environment | Fit |
|---|---|
| Development | ⚠️ |
| Pilot       | ✅ |
| Production  | ✅ |

## Primary role

vLLM is a high-throughput, memory-efficient GPU inference server built for production serving of large language models, using PagedAttention to maximise GPU utilisation under concurrent request loads.

## Strengths

- PagedAttention memory management eliminates GPU memory fragmentation, enabling significantly higher concurrent request throughput compared to naive KV-cache implementations
- OpenAI-compatible `/v1/completions` and `/v1/chat/completions` endpoints allow drop-in replacement of OpenAI API calls with no client-side changes
- Continuous batching dynamically groups incoming requests mid-flight, preventing GPU idle time between fixed batch boundaries
- Tensor parallelism support across multiple GPUs (`--tensor-parallel-size N`) allows serving models that exceed single-GPU VRAM without quality degradation

## Constraints

- Requires Linux with Nvidia CUDA — no Apple Metal, AMD ROCm (limited/experimental), or CPU-only inference path for production use
- Python environment and CUDA toolkit must be precisely version-matched; dependency conflicts are a common setup friction point
- Cold-start time is high — loading a 13B+ model into GPU memory takes 30–120 seconds, making it unsuitable for autoscaling-to-zero patterns without careful warm-pool management
- No built-in authentication or multi-tenancy; a reverse proxy (e.g., Nginx, Traefik) with token validation must be added before internet-facing deployment

## Minimal setup notes

- **Runtime requirements:** Linux (Ubuntu 20.04+ recommended); Python 3.9–3.12; CUDA 11.8 or 12.1+; Nvidia GPU with compute capability 7.0+ (Volta or newer, e.g., V100, A100, H100, RTX 3090+)
- **Typical hardware:** Single Nvidia A10G (24 GB VRAM) for 7B–13B models at moderate throughput; A100 80 GB or multi-GPU tensor-parallel setup for 34B–70B models; NVLink recommended for multi-GPU configurations
- **Basic verification command:**

```bash
python -m vllm.entrypoints.api_server --model mistralai/Mistral-7B-Instruct-v0.2 --port 8000
```

Confirm the server is live by querying the health endpoint in a second terminal:

```bash
curl http://localhost:8000/health
```

Expected response: `{}` with HTTP 200, confirming the model is loaded and the server is accepting requests.

## Recommended model class

- 7B–34B models in bfloat16 or float16 on single high-VRAM GPU (A100 80 GB); 70B+ models with tensor parallelism across 2–8 GPUs; AWQ or GPTQ quantised variants where VRAM is constrained

## References (linked artifacts)

- Hardware profile: `components/hardware/nvidia-a100-80gb.md`
- Environment tier: `components/environments/production.md`
- Snippet(s): `snippets/vllm-openai-chat.md`
- Guide(s): `guides/02-deploy-vllm-gpu-server.md`
