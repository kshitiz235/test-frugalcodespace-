---
name: gen-model-card
description: >
  Generate structured AI model cards for the Frugal AI documentation repository.
  Use this skill whenever a user provides a Hugging Face model URL, an official model
  page link, or a model identifier and asks to document it, add it to the repo,
  create a model card, or generate deployment/contributor docs. Also trigger when the
  user says things like "document this model", "add [model] to the registry", "write
  a card for [model]", or "create docs for [model]". Always use this skill if a
  Hugging Face URL or model family + size is mentioned alongside any documentation intent.
---

# gen-model-card

Generates a fully-filled, contributor-ready model card for the Frugal AI repository.
No placeholders. No TBDs. Every field must contain real, sourced information.

---

## Inputs

| Field | Required | Notes |
|---|---|---|
| Model URL | ✅ | Hugging Face page or official model page |
| Target hardware class | ✅ | `8GB` / `16GB` / `24GB` / `48GB+` |
| Benchmark notes | ❌ | User-supplied strings, e.g. "scores 72 on MMLU" |

If the URL is missing, ask the user for it before proceeding.

---

## Workflow

### Step 1 — Parse Model Identity

From the URL, extract:
- **Model family** — e.g. `qwen`, `llama`, `mistral`, `gemma`
- **Parameter size** — e.g. `7b`, `8b`, `72b`
- **Variant** — e.g. `instruct`, `chat`, `base`, `vision`
- **Organization** — e.g. `Qwen`, `meta-llama`, `mistralai`

Derive the output filename:
```
components/models/[family]-[size]-[variant].md
```
Examples:
- `Qwen/Qwen2.5-7B-Instruct` → `components/models/qwen-2.5-7b-instruct.md`
- `meta-llama/Llama-3.1-8B-Instruct` → `components/models/llama-3.1-8b-instruct.md`
- `mistralai/Mistral-7B-v0.3` → `components/models/mistral-7b-v0.3.md`

### Step 2 — Fetch Core Metadata

Use web search to retrieve the following from the model page and any associated paper or blog:

| Field | Where to find it |
|---|---|
| Parameter count | Model card title, README, config.json |
| Context window | README, model config, architecture section |
| License | HF "License" tag or README license section |
| Modality | README (text/vision/multimodal) |
| Release date | HF "Last modified" or associated blog post |
| Runtime compatibility | README, community posts, GGUF availability |
| Quantization recommendations | README, TheBloke/bartowski quant notes |

**If a field cannot be confirmed via search**, make a well-reasoned inference based on the model family and size, and mark it clearly:
```
- **Context window:** 32K *(inferred from Qwen2.5 architecture)*
```

### Step 3 — Compute Frugal Rating

Assign a rating based on minimum VRAM requirement:

| Rating | When to use |
|---|---|
| 🟢 Low | Runs on ≤8 GB VRAM (Q4 quant, consumer GPU or Apple Silicon) |
| 🟡 Medium | Requires 12–20 GB VRAM (RTX 3090/4090, M2 Pro/Max) |
| 🔴 Heavy | Requires 24+ GB VRAM or multi-GPU |

The "Why" field must be a single direct sentence, e.g.:
> "Runs Q4_K_M on a single 8 GB consumer GPU with room to spare."

### Step 4 — Select Best Runtime

Match the model to its best runtime based on format availability and hardware class:

| Runtime | Best for |
|---|---|
| **Ollama** | Quick local use, consumer hardware, GGUF models |
| **vLLM** | Production serving, CUDA, high throughput |
| **SGLang** | Structured generation, reasoning models |
| **MLX** | Apple Silicon, MX chips |
| **LM Studio** | Desktop GUI, Windows/Mac, GGUF |

For multimodal models, also note vision runtime support explicitly.

### Step 5 — Write Quick-Start Commands

Always write real, copy-pasteable commands. No pseudocode.

**Ollama example:**
```bash
ollama pull qwen2.5:7b-instruct-q4_K_M
ollama run qwen2.5:7b-instruct-q4_K_M "Summarize this paragraph: ..."
```

**vLLM example:**
```bash
pip install vllm
python -m vllm.entrypoints.openai.api_server \
  --model Qwen/Qwen2.5-7B-Instruct \
  --dtype auto --max-model-len 32768
```

**MLX example (Apple Silicon):**
```bash
pip install mlx-lm
python -m mlx_lm.generate \
  --model mlx-community/Qwen2.5-7B-Instruct-4bit \
  --prompt "Hello, how are you?"
```

If the model is multimodal, include a vision invocation:
```bash
ollama run llava:13b "Describe this image" --image /path/to/image.jpg
```

### Step 6 — Good For (Use Cases)

List 3–5 concrete, specific use cases based on the model's architecture, instruction tuning, and benchmarks. Avoid vague terms like "general purpose" or "chat". Be specific:
- ✅ "Structured JSON extraction from legal documents"
- ❌ "General text generation"

### Step 7 — Retrieval Support

If the model is likely used in RAG pipelines (instruction-tuned, long context):
- Recommend a lightweight embedding model (e.g., `nomic-embed-text`, `mxbai-embed-large`)
- Recommend a reranker if warranted (e.g., `BAAI/bge-reranker-v2-m3`)
- Write 1–2 lines explaining the pairing rationale

If the model is not a good RAG candidate (base model, code-only, vision-only), write `N/A` and explain briefly.

### Step 8 — Limitations

Write 2–3 real limitations from:
- Known benchmark weaknesses (math, multilingual, etc.)
- Context degradation behavior
- Quantization quality drop
- Vision resolution constraints (for multimodal)
- Fine-tuning instability

Do not write generic disclaimers like "may hallucinate." Be specific.

### Step 9 — Extension Notes

Fill all three sub-fields:
- **Compatible tools/frameworks:** List known integrations (LangChain, LlamaIndex, Instructor, Outlines, etc.)
- **Fine-tune/adaptation path:** Note LoRA/QLoRA support, recommended base model for fine-tuning, dataset format
- **Vision notes:** Only include if multimodal. Note resolution limits, supported image formats, and how to pass images

### Step 10 — Write the File

Write the completed card to `components/models/[family]-[size]-[variant].md` using the exact template below.

---

## Output Template (strict — do not alter structure)

```markdown
# Model Card: [Model Name]

## Identity
- **Model ID:** [e.g., Qwen/Qwen2.5-7B-Instruct]
- **Source URL:** [Hugging Face or official page]
- **Modality:** [Text / Vision / Multimodal]
- **Release date:** [YYYY-MM-DD]

## ⚡ Frugal Rating
- **Score:** [🟢 Low / 🟡 Medium / 🔴 Heavy]
- **Why:** [1-2 lines]

## 📋 Core Specs
- **Parameters:** [e.g., 7B]
- **Context window:** [e.g., 128K]
- **Recommended quant:** [e.g., Q4_K_M]
- **Minimum VRAM:** [e.g., 8 GB]
- **Best runtime:** [Ollama / vLLM / SGLang / MLX]

## ✅ Quick Start (copy/paste)
```bash
# [runtime] — [hardware class]
[real command 1]
[real command 2]
```

## 🎯 Good For
- [Specific use case 1]
- [Specific use case 2]
- [Specific use case 3]

## Retrieval Support (if used in RAG)
- **Embedding model recommendation:** [model-id or N/A]
- **Reranking model recommendation:** [model-id or N/A]
- **Suggested pairing rationale:** [1-2 lines]

## ⚠️ Limitations
- [Specific known weakness 1]
- [Specific known weakness 2]

## 🧩 Extension Notes
- **Compatible tools/frameworks:** [list]
- **Fine-tune/adaptation path:** [LoRA/QLoRA details]
- **Vision notes (if applicable):** [resolution, format, invocation]

## 📜 License
- [License name + link]
```

---

## Hard Rules (enforced at every generation)

1. **No placeholders.** Every field must contain real content. If data is inferred, mark it as `*(inferred)*`.
2. **Source URL is mandatory.** Always include the full HF or official URL.
3. **Minimum VRAM is mandatory.** Must be a specific number (e.g., `8 GB`), not a range or vague description.
4. **Recommended runtime is mandatory.** Must name one primary runtime.
5. **Quick-start commands must be real.** No `[your-model-here]` substitutions — use the actual Ollama tag or HF model ID.
6. **Multimodal models must include:** explicit input constraints (image resolution, format) AND a vision sample invocation in Quick Start.
7. **No generic use cases.** "General purpose" is not a use case.
8. **License must include a link** to the license text (e.g., Apache 2.0 → `https://www.apache.org/licenses/LICENSE-2.0`).

---

## Output path convention

```
components/models/[family]-[size]-[variant].md
```

Write the file using the `create_file` tool. Confirm the path to the user after writing.
