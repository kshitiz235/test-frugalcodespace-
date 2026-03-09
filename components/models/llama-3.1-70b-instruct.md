# Model Card: Llama-3.1-70B-Instruct

## Identity
- **Model ID:** meta-llama/Llama-3.1-70B-Instruct
- **Source URL:** https://huggingface.co/meta-llama/Llama-3.1-70B-Instruct
- **Modality:** Text
- **Release date:** 2024-07-23

## ⚡ Frugal Rating
- **Score:** 🔴 Heavy
- **Why:** Even at Q4_K_M, the 70B model requires ~40 GB VRAM, demanding dual RTX 3090/4090 or a single A100/H100.

## 📋 Core Specs
- **Parameters:** 70.6B
- **Context window:** 128K
- **Recommended quant:** Q4_K_M (GGUF via llama.cpp) or AWQ INT4 (for vLLM)
- **Minimum VRAM:** 40 GB (Q4_K_M across two 24 GB GPUs) / 80 GB (BF16 single GPU)
- **Best runtime:** vLLM (multi-GPU), Ollama (single high-VRAM GPU or CPU offload)

## ✅ Quick Start (copy/paste)
```bash
# vLLM — multi-GPU (2× A100 80GB or 4× RTX 4090)
pip install vllm
python -m vllm.entrypoints.openai.api_server \
  --model meta-llama/Llama-3.1-70B-Instruct \
  --tensor-parallel-size 2 \
  --dtype auto \
  --max-model-len 32768

# Ollama — single GPU with CPU offload (slower, needs 24+ GB VRAM + 32 GB RAM)
ollama pull llama3.1:70b-instruct-q4_K_M
ollama run llama3.1:70b-instruct-q4_K_M "Write a comprehensive analysis of transformer attention mechanisms."
```

## 🎯 Good For
- Long-document legal and contract analysis requiring nuanced reasoning
- Complex multi-step code generation and refactoring (Python, Rust, C++)
- High-quality instruction following for automated pipeline orchestration
- Multilingual translation and localization (8 languages with strong quality)
- Research summarization across 128K token inputs

## Retrieval Support (if used in RAG)
- **Embedding model recommendation:** mxbai-embed-large or BAAI/bge-large-en-v1.5
- **Reranking model recommendation:** BAAI/bge-reranker-v2-m3
- **Suggested pairing rationale:** At 70B, the model excels at synthesis over long retrieved contexts; pair with a high-quality embedder and reranker to maximize precision before passing chunks, keeping retrieved context under 32K for best latency.

## ⚠️ Limitations
- Requires multi-GPU or high-VRAM server setup; not practical for consumer hardware without heavy CPU offload (50+ tokens/sec drops to 3–5 tokens/sec).
- Tool-calling reliability is lower than GPT-4 class models on complex nested function schemas.
- Response latency at full context (128K) is high even on A100; plan for chunking in latency-sensitive applications.

## 🧩 Extension Notes
- **Compatible tools/frameworks:** vLLM (OpenAI-compatible API), LangChain, LlamaIndex, Instructor, Ollama, SGLang (structured generation), HuggingFace TGI
- **Fine-tune/adaptation path:** Supports QLoRA fine-tuning via HuggingFace TRL with DeepSpeed ZeRO-3; minimum 4× 80 GB GPUs for full fine-tune; LoRA rank 16–64 recommended; gated model — requires HF access token and Meta license acceptance
- **Vision notes (if applicable):** N/A — text-only; use Llama-3.2-11B-Vision-Instruct for multimodal tasks in the Llama 3 family

## 📜 License
- Llama 3.1 Community License (custom, non-OSI) — https://llama.meta.com/llama3_1/license/
