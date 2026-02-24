# Inference Stack: SGLang

## Best fit by environment

- Development: ✅
- Pilot: ✅
- Production: ✅

## Primary role

High-performance model serving optimized for structured generation and agentic/tool workloads.

## Strengths

- Strong performance for model serving and agentic/tool workloads
- Optimized structured output generation (JSON, constrained decoding)
- Good fit for production API-oriented deployment

## Constraints

- Steeper ops learning curve for new contributors
- Requires careful configuration and runtime tuning
- Fewer community examples than vLLM for general use cases

## Minimal setup notes

- Runtime requirements: Python + CUDA-capable GPU
- Typical hardware: GPU server environments with production-grade serving expectations
- Basic verification command: `python -m sglang.launch_server --model-path <model-name> --port 8000`

## Recommended model class

- 7B–70B depending on GPU VRAM availability

## References (linked artifacts)

- Hardware profile: [NVIDIA DGX Spark Equivalent](../hardware/nvidia-dgx-spark-equivalent.md)
- Environment tier: [Pilot](../environments/pilot.md), [Production](../environments/production.md)
- Guide(s): [Offline ChatGPT Service](../../guides/01-offline-chatgpt-service.md)
