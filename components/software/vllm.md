# Inference Stack: vLLM

## Best fit by environment

- Development: ✅
- Pilot: ✅
- Production: ✅

## Primary role

High-throughput API-oriented model serving for pilot and production workloads.

## Strengths

- High-throughput API serving with continuous batching
- Better production scaling profile than local desktop runtimes
- OpenAI-compatible API endpoint out of the box

## Constraints

- More setup/ops complexity than Ollama/LM Studio
- Requires GPU-aware deployment discipline
- Not as quick for ad-hoc local testing

## Minimal setup notes

- Runtime requirements: Python + CUDA-capable GPU (or ROCm)
- Typical hardware: DGX-class or equivalent GPU server
- Basic verification command: `python -m vllm.entrypoints.openai.api_server --model <model-name> --port 8000`

## Recommended model class

- 7B–70B depending on GPU VRAM availability

## References (linked artifacts)

- Hardware profile: [NVIDIA DGX Spark Equivalent](../hardware/nvidia-dgx-spark-equivalent.md)
- Environment tier: [Pilot](../environments/pilot.md), [Production](../environments/production.md)
- Guide(s): [Offline ChatGPT Service](../../guides/01-offline-chatgpt-service.md)
