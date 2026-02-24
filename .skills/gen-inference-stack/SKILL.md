---
name: gen-inference-stack
description: Generate inference stack cards from runtime/framework documentation and usage context. Output follows the inference-stack-template and is immediately usable.
---

# gen-inference-stack

## Preferred input

- Stack name (e.g., Ollama, vLLM, SGLang, LM Studio)
- Official documentation URL or key reference
- Target environment tiers (Development / Pilot / Production)
- Optional deployment notes or known constraints

## Workflow

1. Parse stack identity and primary role from input.
2. Determine environment fit (Development / Pilot / Production).
3. Fill `templates/inference-stack-template.md`.
4. Add minimal setup notes and verification command.
5. Link to related artifacts (hardware profiles, environment tiers, snippets, guides).

## Output

- Write to `components/software/[stack-name].md`
- Must be complete enough for a contributor to understand stack fit and constraints without extra research.

## Hard rules

- No placeholders (`TBD`, `...`).
- Must include environment fit ratings.
- Must include strengths and constraints.
- Must include minimal setup notes with verification command.
- Must include linked artifacts section.
