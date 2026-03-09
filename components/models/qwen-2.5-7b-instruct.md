# Model Card: Qwen2.5-7B-Instruct

## Identity
- **Model ID:** Qwen/Qwen2.5-7B-Instruct
- **Source URL:** https://huggingface.co/Qwen/Qwen2.5-7B-Instruct
- **Modality:** Text
- **Release date:** 2024-09-18

## ⚡ Frugal Rating
- **Score:** 🟢 Low
- **Why:** Runs Q4_K_M comfortably on a single 8 GB VRAM GPU (e.g., RTX 3070) with headroom for 32K context.

## 📋 Core Specs
- **Parameters:** 7.6B
- **Context window:** 128K
- **Recommended quant:** Q4_K_M
- **Minimum VRAM:** 6 GB (Q4_K_M), 8 GB recommended for 32K+ context
- **Best runtime:** Ollama

## ✅ Quick Start (copy/paste)
```bash
# Ollama — 8 GB GPU or Apple Silicon
ollama pull qwen2.5:7b-instruct-q4_K_M
ollama run qwen2.5:7b-instruct-q4_K_M "Explain the difference between RAG and fine-tuning."
```

## 🎯 Good For
- Structured JSON extraction from unstructured text
- Instruction-following pipelines with long document input (up to 128K tokens)
- Agentic task decomposition with tool-calling support
- Multilingual summarization (29 languages supported)
- Code generation and debugging in Python, JavaScript, and SQL

## Retrieval Support (if used in RAG)
- **Embedding model recommendation:** nomic-embed-text (Ollama) or Qwen/Qwen2.5-1.5B for same-family embeddings
- **Reranking model recommendation:** BAAI/bge-reranker-v2-m3
- **Suggested pairing rationale:** Qwen2.5-7B-Instruct handles long retrieved chunks well due to its 128K context; nomic-embed-text is lightweight and runs alongside it on the same 8 GB GPU.

## ⚠️ Limitations
- Math reasoning degrades noticeably compared to Qwen2.5-Math variants; avoid using for symbolic computation tasks.
- Instruction adherence weakens beyond ~60K tokens in practice despite 128K nominal context.
- Q4_K_M quantization introduces ~2–3% quality loss on coding benchmarks vs BF16.

## 🧩 Extension Notes
- **Compatible tools/frameworks:** LangChain, LlamaIndex, Instructor (structured outputs), Ollama OpenAI-compatible API, vLLM, LM Studio
- **Fine-tune/adaptation path:** Supports QLoRA fine-tuning via Unsloth or HuggingFace TRL; recommended base: `Qwen/Qwen2.5-7B` (base, not instruct); use ChatML prompt format
- **Vision notes (if applicable):** N/A — text-only model; use Qwen2.5-VL-7B-Instruct for vision tasks

## 📜 License
- Apache 2.0 — https://www.apache.org/licenses/LICENSE-2.0
