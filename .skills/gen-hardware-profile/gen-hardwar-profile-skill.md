---
name: gen-hardware-profile
description: Generate structured hardware profile cards for devices used in AI deployment environments. Use this skill whenever a user mentions documenting hardware, wants a profile for a device (GPU server, Mac mini, edge device, workstation, etc.), asks about what models a device can run, wants to capture hardware specs for AI deployment, or needs to produce any hardware documentation card. Trigger even if they say "document this device", "create a hardware card", "what can this machine run", or "add this hardware to our docs". Always use this skill when hardware specs and AI workloads are mentioned together.
---

# gen-hardware-profile

Generates structured hardware profile cards for devices used in AI deployment environments. Profiles document hardware capabilities and operational constraints so contributors can quickly understand what workloads and models a given device can support.

---

## Inputs

Collect as much of the following as possible from the user's prompt. Infer reasonable values from well-known hardware specs where information is missing — **never leave placeholders like "TBD"**.

| Field | Required | Notes |
|---|---|---|
| Device name and model | ✅ | e.g. "Apple Mac mini M4", "NVIDIA DGX Spark" |
| CPU / GPU | ✅ | Infer from known specs if not given |
| RAM / VRAM | ✅ | Include unified memory where applicable |
| Storage | ✅ | Type + capacity |
| Environment tiers | ✅ | Development / Pilot / Production — infer if not given |
| Benchmark observations | ⬜ | Optional: token/s, latency notes, real-world load |
| Operational notes | ⬜ | Optional: thermal issues, power draw, quirks |

---

## Workflow

Work through these steps in order:

### 1. Parse device identity and specs
Extract or infer all hardware specs. For well-known devices (Mac mini M4, DGX Spark, etc.), use your knowledge to fill gaps. Round RAM/VRAM to standard values. Identify the chip architecture (Apple Silicon, x86, ARM, etc.).

### 2. Determine environment fit
Rate each tier using this rubric:

| Rating | Meaning |
|---|---|
| ✅ | Well-suited; recommended for this tier |
| ⚠️ | Usable with caveats (e.g. limited concurrency, thermal risk) |
| ❌ | Not recommended; likely to underperform or fail |

**Tier guidance:**
- **Development**: Any device capable of running at least a 7B model locally qualifies. Prioritise ease of setup.
- **Pilot**: Needs to sustain multi-user or multi-session workloads, or handle models ≥13B reliably.
- **Production**: Requires sustained throughput, thermal stability, redundancy capability, and support for large model classes (≥30B or multi-model).

### 3. Identify practical hardware limits
Determine:
- **Max practical model class**: Largest model (by parameter count or quantization level) that runs without swapping or degrading significantly. Use RAM/VRAM as the primary signal. General rule: 4-bit quantized models require ~0.5–0.6 GB per billion parameters.
- **Concurrency expectation**: Estimated simultaneous sessions or requests before latency degrades.
- **Thermal/power considerations**: Note sustained vs. burst performance, fan behaviour, TDP, or passively-cooled limits.

### 4. Suggest recommended inference stacks
Choose stacks appropriate for the hardware architecture. Examples:

| Architecture | Common stacks |
|---|---|
| Apple Silicon | Ollama + llama.cpp (Metal), MLX |
| NVIDIA GPU | vLLM, TGI (Text Generation Inference), Triton |
| AMD GPU | ROCm + vLLM, Ollama |
| CPU-only / Edge | llama.cpp (CPU), Ollama |
| Multi-GPU | vLLM (tensor parallel), DeepSpeed |

List a **Primary stack** (best fit) and **Alternate stack** (viable alternative).

### 5. Write the verification baseline
Describe what a correctly functioning system looks like:
- **Expected basic response behaviour**: What a test prompt should produce (e.g. "7B Q4 model returns first token in <2s on a single session").
- **Known bottleneck to watch**: The most likely failure mode under load (e.g. memory pressure, thermal throttle, I/O bandwidth).

### 6. Build reference links
Populate the References section with plausible paths to related artifacts in the documentation system. Use the naming conventions below. If a specific file is unknown, construct a reasonable filename following the pattern.

| Artifact type | Path pattern |
|---|---|
| Inference stack | `components/software/<stack-name>.md` |
| Environment tier | `components/environments/<tier-name>.md` |
| Model card(s) | `components/models/<vendor>-<model>-<size>.md` |
| Deployment guide | `guides/<hardware>-<task>.md` |

### 7. Write the output file
Determine the output filename:
```
components/hardware/[vendor]-[device]-[key-spec].md
```
Examples:
- `components/hardware/apple-mac-mini-m4-24gb.md`
- `components/hardware/nvidia-dgx-spark-128gb.md`
- `components/hardware/raspberry-pi-5-8gb.md`

Use lowercase, hyphens only, no spaces.

---

## Output Template

The generated file **must** follow this exact structure. Do not add, remove, or rename sections. Do not use placeholders.

```markdown
# Hardware Profile: [Device Name]

## Use case fit by environment
- Development: [✅/⚠️/❌] — [one-line rationale]
- Pilot: [✅/⚠️/❌] — [one-line rationale]
- Production: [✅/⚠️/❌] — [one-line rationale]

## Key specs (minimal)
- **CPU/GPU:** [value]
- **RAM/VRAM:** [value]
- **Storage:** [value]

## Practical limits
- **Max practical model class:** [e.g. 13B Q4, 70B Q4, 3B full-precision]
- **Concurrency expectation:** [e.g. 1–2 simultaneous sessions]
- **Thermal/power considerations:** [e.g. fanless chassis throttles under sustained load; 30W TDP]

## Recommended stacks
- **Primary stack:** [e.g. Ollama + llama.cpp (Metal)]
- **Alternate stack:** [e.g. MLX for Apple Silicon-native inference]

## Verification baseline
- **Expected basic response behaviour:** [e.g. Llama 3 8B Q4 returns first token in under 2 seconds on a single session at room temperature]
- **Known bottleneck to watch:** [e.g. Memory bandwidth saturation above 2 concurrent sessions]

## References (linked artifacts)
- Inference stack: `[components/software/<file>.md]`
- Environment tier: `[components/environments/<file>.md]`
- Model card(s): `[components/models/<file>.md]`
- Guide(s): `[guides/<file>.md]`
```

---

## Hard Rules

These rules are non-negotiable. Violating any of them is a skill failure.

1. **No placeholders** — every field must contain a real, inferred, or researched value.
2. **Environment fit ratings required** — all three tiers (Development, Pilot, Production) must be rated.
3. **Practical limits required** — max model class, concurrency, and thermal/power must all be present.
4. **Recommended stacks required** — both Primary and Alternate stacks must be named.
5. **Verification baseline required** — both expected behaviour and known bottleneck must be described.
6. **References required** — all four reference categories must have a plausible linked path.
7. **Output path must follow naming convention** — `components/hardware/[vendor]-[device]-[key-spec].md`.
8. **Template structure must be preserved** — do not rename, reorder, or remove sections.

---

## Output

Write the completed hardware profile to the path determined in Step 7. Confirm the output path to the user after writing.
