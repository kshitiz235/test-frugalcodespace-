# Inference Stack: SGLang

## Best fit by environment

| Environment | Fit |
|---|---|
| Development | ✅ |
| Pilot       | ✅ |
| Production  | ⚠️ |

## Primary role

SGLang is a structured generation runtime that accelerates LLM inference and multi-call agent workflows through RadixAttention KV-cache reuse and a Python-native programming interface for composing constrained, multi-turn generation pipelines.

## Strengths

- RadixAttention automatically reuses shared KV-cache prefixes across requests, delivering substantial throughput gains for workflows with repeated system prompts or few-shot examples
- First-class structured output support — JSON schema enforcement, regex constraints, and grammar-guided generation are built into the runtime, not bolted on via post-processing
- Python-native `sgl.function` programming model lets developers express multi-call, branching, and parallel generation pipelines as readable Python code rather than raw prompt strings
- OpenAI-compatible REST API (`/v1/chat/completions`) and a native SGLang client both available, supporting gradual adoption without full rewrite of existing integrations

## Constraints

- Production hardening lags behind vLLM — observability tooling, graceful degradation under load, and long-term stability at high concurrency are less battle-tested
- Requires Nvidia CUDA (Linux); no Apple Metal or CPU fallback, limiting local development to machines with a CUDA-capable GPU
- The `sgl.function` programming model introduces a framework-specific abstraction layer; teams must learn SGLang's execution model to get full benefit, adding ramp-up time
- Multi-node tensor parallelism support is newer and less documented than vLLM's equivalent, requiring more operational caution for very large model deployments

## Minimal setup notes

- **Runtime requirements:** Linux (Ubuntu 20.04+ recommended); Python 3.9–3.12; CUDA 11.8 or 12.1+; Nvidia GPU with compute capability 7.0+ (Volta or newer); install via `pip install sglang[all]`
- **Typical hardware:** Nvidia RTX 3090 / A10G (24 GB VRAM) for 7B–13B models; A100 40/80 GB for 34B models or high-concurrency pilot workloads; NVLink beneficial but not required for single-node multi-GPU setups
- **Basic verification command:**

```bash
python -m sglang.launch_server --model-path mistralai/Mistral-7B-Instruct-v0.2 --port 30000
```

Confirm the server is ready by polling the health endpoint in a second terminal:

```bash
curl http://localhost:30000/health
```

Expected response: HTTP 200, confirming the model is loaded and structured generation endpoints are live.

## Recommended model class

- 7B–14B instruction-tuned models in bfloat16 or float16 for structured generation and agent pipeline development; AWQ quantised variants for VRAM-constrained pilot environments; 34B models with single A100 80 GB for higher reasoning quality in pilot

## References (linked artifacts)

- Hardware profile: `components/hardware/nvidia-a10g-24gb.md`
- Environment tier: `components/environments/pilot.md`
- Snippet(s): `snippets/sglang-structured-output.md`
- Guide(s): `guides/03-deploy-sglang-server.md`
