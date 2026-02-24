---
name: gen-model-card
description: Generate Frugal AI model cards from a Hugging Face (or official) model link + benchmark notes. Output should be immediately usable and easy to extend.
---

# gen-model-card

## Preferred input
- Hugging Face URL (or official model URL)
- target hardware class (8GB / 16GB / 24GB / GPU)
- optional benchmark notes

## Workflow
1. Parse model identity from URL.
2. Extract core metadata (modality, params, context, license, runtime compatibility).
3. Fill `templates/model-card-template.md`.
4. Add working quick-start commands where possible.
5. Add extension notes (tooling, fine-tune path, vision handling if relevant).

## Output
- Write to `components/models/[family]-[size]-[variant].md`
- Must be complete enough for a new contributor to run first test without extra research.

## Hard rules
- No placeholders (`TBD`, `...`).
- Must include source URL.
- Must include minimum VRAM + recommended runtime.
- If model is vision/multimodal, include explicit input constraints and sample invocation.
