---
name: gen-inference-stack
description: Generate structured inference stack cards that document AI runtime frameworks (e.g., Ollama, vLLM, SGLang, LM Studio, llama.cpp, TGI). Use this skill whenever the user wants to document, compare, or create reference cards for inference runtimes, model serving frameworks, or local/cloud AI execution environments. Trigger on phrases like "create a stack card", "document this runtime", "inference stack for X", "which runtime should I use", or any mention of Ollama, vLLM, SGLang, LM Studio, TGI, llama.cpp in a documentation context. Always use this skill when the output will be a components/software/*.md file.
---

# Inference Stack Card Generator

## Purpose

Generate structured, opinionated inference stack cards that help contributors understand:
- Which runtime framework fits which environment tier
- What the stack's strengths and constraints are
- How to set it up minimally and verify it works
- Which related documentation artifacts to link

Output is always a Markdown file saved to `components/software/[stack-name].md`.

---

## Input

Collect the following before generating. If the user has omitted any, infer from context or official docs — **never leave a field blank or write "TBD"**.

| Field | Required | Notes |
|---|---|---|
| Stack name | ✅ | e.g., Ollama, vLLM, SGLang |
| Official docs URL | ✅ | Used to verify claims |
| Target environment tiers | ✅ | Development / Pilot / Production |
| Deployment notes or constraints | Optional | Any known limitations |

---

## Generation Process

Follow these steps in order.

### 1. Parse Stack Identity
Identify the stack's primary role in one sentence. Ask: is it a local inference tool, a production-grade serving framework, a developer-first GUI tool, or a distributed cluster runtime?

### 2. Rate Environment Fit
Assign one of three ratings for each tier based on real-world suitability:

| Rating | Meaning |
|---|---|
| ✅ | Well-suited — recommended for this tier |
| ⚠️ | Usable with caveats — know the tradeoffs |
| ❌ | Not recommended — serious limitations in this tier |

Base ratings on: installation complexity, production stability, scalability, GPU/CPU support, API compatibility, and community maturity.

### 3. Identify Strengths and Constraints
List 2–4 of each. Be specific and honest. Avoid marketing language. Constraints should reflect real operational pain points (e.g., no multi-node support, Windows-only GUI, no streaming by default).

### 4. Write Minimal Setup Notes
Include:
- **Runtime requirements**: OS, Python version, CUDA/Metal/CPU requirements
- **Typical hardware**: Minimum and recommended specs for useful inference
- **Basic verification command**: A single shell command or API call that confirms the stack is running correctly

### 5. Recommend Model Class
Based on the stack's architecture and typical hardware profile, recommend a model size range (e.g., "7B–14B quantized GGUF", "34B+ with multi-GPU", "any ONNX-compatible model").

### 6. Link Related Artifacts
Always populate all four reference types below. Infer reasonable paths based on the documentation system conventions if the user hasn't specified them:

```
components/hardware/<profile>.md       ← hardware this stack typically runs on
components/environments/<tier>.md      ← environment tier doc (dev/pilot/prod)
snippets/<stack>-<use-case>.md         ← usage snippet or API call example
guides/<NN>-<stack>-setup>.md          ← setup or deployment guide
```

---

## Template

Generate the output **exactly** in this format. Do not add, remove, or rename sections.

```markdown
# Inference Stack: [Name]

## Best fit by environment

| Environment | Fit |
|---|---|
| Development | [✅/⚠️/❌] |
| Pilot       | [✅/⚠️/❌] |
| Production  | [✅/⚠️/❌] |

## Primary role

[One sentence describing what this stack is best at.]

## Strengths

- [Strength 1]
- [Strength 2]
- [Strength 3 if applicable]

## Constraints

- [Constraint 1]
- [Constraint 2]
- [Constraint 3 if applicable]

## Minimal setup notes

- **Runtime requirements:** [OS, Python version, CUDA/Metal/CPU]
- **Typical hardware:** [Min and recommended specs]
- **Basic verification command:**

```bash
[single command or curl/API call that confirms the stack is live]
```

## Recommended model class

- [e.g., 7B–14B quantized GGUF models for local inference]

## References (linked artifacts)

- Hardware profile: `components/hardware/<file>.md`
- Environment tier: `components/environments/<file>.md`
- Snippet(s): `snippets/<file>.md`
- Guide(s): `guides/<file>.md`
```

---

## Hard Rules

These rules are non-negotiable. Violating any one makes the card invalid.

1. **No placeholders.** Every field must be filled with real, specific content. Never write "TBD", "N/A", or leave a section empty.
2. **Environment fit ratings are mandatory.** All three tiers (Development, Pilot, Production) must have a rating.
3. **Strengths and constraints are mandatory.** Minimum 2 of each.
4. **Minimal setup notes are mandatory.** Must include all three sub-fields: runtime requirements, typical hardware, and a verification command.
5. **All four reference link types must be present.** Hardware profile, environment tier, snippet(s), and guide(s).
6. **Output file path must follow the convention:** `components/software/[stack-name-lowercase].md`
7. **Primary role is exactly one sentence.** No multi-sentence descriptions.

---

## Output

Save the generated card to:

```
components/software/[stack-name-lowercase-hyphenated].md
```

Examples:
- `components/software/ollama.md`
- `components/software/vllm.md`
- `components/software/lm-studio.md`
- `components/software/sglang.md`

---

## Example Request and Expected Output

**User prompt:**
> Generate an inference stack card for Ollama. Docs: https://ollama.com/docs. Target: Development and Pilot.

**Expected output file:** `components/software/ollama.md`

**Expected content (abbreviated):**

```markdown
# Inference Stack: Ollama

## Best fit by environment

| Environment | Fit |
|---|---|
| Development | ✅ |
| Pilot       | ⚠️ |
| Production  | ❌ |

## Primary role

Ollama is a local-first inference runtime that makes it simple to download, run, and manage open-weight models on a developer's machine via a CLI and OpenAI-compatible REST API.

## Strengths

- One-command model download and execution (`ollama run <model>`)
- OpenAI-compatible `/api/chat` and `/api/generate` endpoints for drop-in integration
- Native Metal (Apple Silicon) and CUDA acceleration with automatic detection

## Constraints

- Not designed for multi-user or high-concurrency production workloads
- No built-in authentication or access control on the API server
- Limited horizontal scaling — single-node only

## Minimal setup notes

- **Runtime requirements:** macOS 12+, Linux (glibc 2.17+), or Windows WSL2; no Python required; CUDA 11.8+ or Apple Metal for GPU acceleration
- **Typical hardware:** 8GB RAM minimum for 7B models; 16–32GB recommended for 13B–14B models; Apple Silicon M1/M2/M3 or Nvidia GPU preferred
- **Basic verification command:**

```bash
ollama run llama3.2 "respond with: ok"
```

## Recommended model class

- 7B–14B quantized GGUF models (Q4_K_M or Q5_K_M) for balanced speed and quality on consumer hardware

## References (linked artifacts)

- Hardware profile: `components/hardware/mac-mini-24gb.md`
- Environment tier: `components/environments/development.md`
- Snippet(s): `snippets/ollama-chat-api.md`
- Guide(s): `guides/01-install-ollama.md`
```

---

## Skill Trigger Phrases

Use this skill when the user says any of the following (or close variants):

- "create a stack card for X"
- "document the X runtime"
- "generate an inference stack card"
- "which inference runtime should I use"
- "add X to the software components"
- "write a card for Ollama / vLLM / SGLang / LM Studio / TGI / llama.cpp"
