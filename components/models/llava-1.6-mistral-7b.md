# Model Card: LLaVA-1.6-Mistral-7B

## Identity
- **Model ID:** llava-hf/llava-v1.6-mistral-7b-hf
- **Source URL:** https://huggingface.co/llava-hf/llava-v1.6-mistral-7b-hf
- **Modality:** Multimodal (Text + Vision)
- **Release date:** 2024-01-30

## ⚡ Frugal Rating
- **Score:** 🟡 Medium
- **Why:** Vision encoder adds ~3 GB overhead; needs 12–14 GB VRAM for full BF16, or 10 GB with Q4 quant for reliable image + text inference.

## 📋 Core Specs
- **Parameters:** 7B (LLM backbone) + CLIP ViT-L/14 vision encoder
- **Context window:** 4K (text tokens); images consume ~576 tokens per image at standard resolution
- **Recommended quant:** Q4_K_M (LLM backbone; vision encoder runs in FP16)
- **Minimum VRAM:** 10 GB (Q4_K_M + FP16 vision encoder)
- **Best runtime:** Ollama

## ✅ Quick Start (copy/paste)
```bash
# Ollama — 16 GB GPU or M2 Pro/Max
ollama pull llava:7b-v1.6-mistral-q4_K_M

# Text-only inference
ollama run llava:7b-v1.6-mistral-q4_K_M "What is the capital of France?"

# Vision inference — pass a local image
ollama run llava:7b-v1.6-mistral-q4_K_M "Describe what you see in this image." --image /path/to/image.jpg

# Vision via API
curl http://localhost:11434/api/generate -d '{
  "model": "llava:7b-v1.6-mistral-q4_K_M",
  "prompt": "What objects are in this image?",
  "images": ["'$(base64 -w0 /path/to/image.png)'"]
}'
```

**Image input constraints:**
- Supported formats: JPEG, PNG, WebP
- Max recommended resolution: 1344×1344 px (higher resolutions are tiled but increase token usage)
- Single image per prompt in Ollama; multi-image supported via the HF transformers API

## 🎯 Good For
- Document OCR and layout understanding (receipts, invoices, forms)
- Visual question answering over product images or UI screenshots
- Automated image captioning for content pipelines
- Chart and diagram interpretation for report generation
- Comparing images with natural language descriptions

## Retrieval Support (if used in RAG)
- **Embedding model recommendation:** nomic-embed-text for text chunks; N/A for image embeddings at this scale
- **Reranking model recommendation:** N/A
- **Suggested pairing rationale:** LLaVA-1.6 is best used as a generation endpoint in RAG, not a retriever. Pair with a text-only embedding model to index document text, then pass relevant images directly to LLaVA at inference time.

## ⚠️ Limitations
- Context window of 4K tokens is small; long documents require chunking before image+text prompts.
- Image resolution above 1344×1344 triggers tiling which can quadruple token usage and slow inference.
- OCR accuracy on handwritten text is inconsistent; use a dedicated OCR model for handwriting.
- Not fine-tuned for scientific figures (charts with precise numerical labels often misread).

## 🧩 Extension Notes
- **Compatible tools/frameworks:** LlamaIndex (MultiModalVectorStoreIndex), LangChain (LLaVA integration), Ollama OpenAI-compatible vision API, HuggingFace transformers `LlavaNextProcessor`
- **Fine-tune/adaptation path:** Fine-tune the LLM backbone (Mistral-7B) with LoRA via HuggingFace TRL; vision encoder (CLIP) is typically frozen; use LLaVA-Instruct-150K format for instruction tuning data
- **Vision notes:** Single image per turn in Ollama; multiple images supported via `transformers` API with `LlavaNextForConditionalGeneration`; images are resized and tiled at 336×336 px patches; FP16 vision encoder is not quantized

## 📜 License
- Apache 2.0 — https://www.apache.org/licenses/LICENSE-2.0
