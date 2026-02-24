# Model Card: Qwen3-8B

## Identity
- **Model ID:** `Qwen/Qwen3-8B`
- **Source URL:** https://huggingface.co/Qwen/Qwen3-8B
- **Modality:** Text
- **Release date:** Refer to official model page / Qwen release notes

## ⚡ Frugal Rating
- **Score:** 🟡 Medium
- **Why:** 8B class is practical on prosumer hardware with quantization, but full-precision serving is not lightweight.

## 📋 Core Specs
- **Parameters:** 8.2B (per model overview)
- **Context window:** 32,768 native; up to 131,072 with YaRN (per source page)
- **Recommended quant:** Q4_K_M for local inference
- **Minimum VRAM:** ~8 GB (quantized local baseline)
- **Best runtime:** Ollama for local quick start; vLLM/SGLang for API serving

## ✅ Quick Start (copy/paste)
```bash
# Local (Ollama)
ollama pull qwen3:8b
ollama run qwen3:8b "Give me a 5-bullet summary of local-first AI"
```

## 🎯 Good For
- General assistant tasks and instruction following
- Reasoning-heavy drafting with optional thinking mode

## ⚠️ Limitations
- Not a vision model (text-only workflow)
- Longer contexts and higher throughput are better served with dedicated GPU/API setup

## 🧩 Extension Notes
- Compatible frameworks: Transformers, vLLM, SGLang, Ollama, LM Studio, MLX-LM, llama.cpp
- Fine-tune/adaptation path: LoRA/QLoRA workflow with domain dataset
- Vision notes: Use `Qwen/Qwen3-VL-8B-Instruct` for image/video tasks

## 📜 License
- Apache-2.0 (verify on source page before production use)
