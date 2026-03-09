# Inference Stack: Ollama

## Best fit by environment

| Environment | Fit |
|---|---|
| Development | ✅ |
| Pilot       | ⚠️ |
| Production  | ❌ |

## Primary role

Ollama is a local-first inference runtime that packages open-weight models for one-command download and execution, exposing an OpenAI-compatible REST API and CLI for fast developer iteration on a single machine.

## Strengths

- Zero-dependency install with automatic GPU detection (Apple Metal, CUDA, CPU fallback) — no Python environment or container required
- OpenAI-compatible `/api/chat` and `/api/generate` endpoints enable drop-in integration with existing tooling and SDKs
- One-command model lifecycle management (`ollama pull`, `ollama run`, `ollama list`, `ollama rm`) lowers onboarding friction to near zero
- Broad model library support including Llama, Mistral, Qwen, Phi, Gemma, and custom GGUF imports via `Modelfile`

## Constraints

- Single-node only — no horizontal scaling, load balancing, or multi-instance coordination
- No built-in authentication, TLS termination, or access control on the API server; unsuitable for multi-tenant or internet-exposed deployments without a reverse proxy
- Concurrency is limited; simultaneous requests queue rather than parallelise, making it unsuitable for high-throughput or latency-sensitive production workloads
- Model context window and quantisation choices are fixed at pull time, offering less runtime tunability than production-grade servers like vLLM or SGLang

## Minimal setup notes

- **Runtime requirements:** macOS 13+ (Apple Silicon or Intel), Linux (glibc 2.17+, kernel 4.x+), or Windows 10/11 with WSL2; no Python required; CUDA 11.8+ for Nvidia GPU acceleration or Apple Metal for M-series chips
- **Typical hardware:** 8 GB RAM minimum for 7B models; 16–32 GB recommended for 13B–14B models; Apple Silicon M1/M2/M3 or Nvidia RTX 3060+ preferred for acceptable token throughput
- **Basic verification command:**

```bash
ollama list
```

Expected output: a table of locally installed models with their name, ID, size, and modification date. An empty table (with headers) confirms the daemon is running correctly even if no models have been pulled yet.

## Recommended model class

- 7B–14B quantized GGUF models (Q4_K_M or Q5_K_M) for the best balance of quality, speed, and RAM headroom on 16–32 GB consumer hardware

## References (linked artifacts)

- Hardware profile: `components/hardware/mac-mini-24gb.md`
- Environment tier: `components/environments/development.md`
- Snippet(s): `snippets/ollama-rest-api.md`
- Guide(s): `guides/01-install-ollama.md`
