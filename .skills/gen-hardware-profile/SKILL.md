---
name: gen-hardware-profile
description: Generate hardware profile cards from device specs and benchmark observations. Output follows the hardware-profile-template and is immediately usable.
---

# gen-hardware-profile

## Preferred input

- Device name and model (e.g., Apple Mac mini M4, NVIDIA DGX Spark)
- Key specs: CPU/GPU, RAM/VRAM, storage
- Target environment tiers (Development / Pilot / Production)
- Optional benchmark or usage observations

## Workflow

1. Parse device identity and specs from input.
2. Determine environment fit (Development / Pilot / Production).
3. Fill `templates/hardware-profile-template.md`.
4. Add practical limits and recommended stacks based on constraints.
5. Link to related artifacts (inference stacks, environment tiers, model cards, guides).

## Output

- Write to `components/hardware/[vendor]-[device]-[key-spec].md`
- Must be complete enough for a contributor to understand hardware constraints without extra research.

## Hard rules

- No placeholders (`TBD`, `...`).
- Must include environment fit ratings.
- Must include practical limits (max model class, concurrency, thermal).
- Must include verification baseline and linked artifacts.
