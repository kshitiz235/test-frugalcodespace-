# Quick Start Package Plan (4 Weeks)

Goal: deliver a minimal but complete modular documentation system that proves the hierarchy:

`components -> guides -> playbooks`

Optional helper layer: `snippets` (only when command reuse is needed).

## Progress Overview

> | Week | Focus | Status |
> |---|---|---|
> | **Week 1** | Foundation Freeze | ✅ Complete |
> | **Week 2** | First Runnable Chain | ✅ Complete |
> | **Week 3** | Constraint Hardening | 🔄 In Progress |
> | **Week 4** | Quality + Validation | ⬚ Not Started |

## Minimal Package v1 (9 artifacts)

### Components (4)

1. Hardware profile: Mac mini
2. Software stack: Ollama
3. Model card: Qwen3 text model
4. Environment tier: Development

### Snippets (2)

5. Install + run Ollama + Qwen3
2. Verification snippet (prompt + expected behavior)

### Guides (2)

7. Offline ChatGPT-style local setup
2. Minimal local RAG setup

### Playbooks (1)

9. Promote Development -> Pilot with rollback

---

## Quality Gates (must pass)

- No placeholders (`TBD`, `...`, empty bullets)
- Every guide includes verification + rollback
- Every playbook includes trigger + escalation + rollback
- Commands should link to components/snippets (avoid drift)
- Each artifact states environment fit (Development/Pilot/Production)

---

## Constraint Rules (must be explicit)

- Hardware limits gate model choices (RAM/VRAM)
- Stack suitability by environment:
  - Ollama: Development/Pilot-first
  - vLLM/SGLang: Production-oriented serving
- Model cards must include minimum viable hardware

---

## Week-by-Week Workplan

## Week 1 — Foundation Freeze ✅

- [x] Freeze template structure for model/guide/playbook
- [x] Ship 4 core components + 2 snippets
- [x] Add and align Definition of Done checklist

**Exit criteria:** first guide can be drafted without structural ambiguity. ✅

## Week 2 — First Runnable Chain ✅

- [x] Ship Guide #1 (offline local service)
- [x] Ship Playbook #1 (Development -> Pilot)
- [x] Run one real validation pass on local hardware

**Exit criteria:** one end-to-end chain works in practice. ✅

## Week 3 — Constraint Hardening 🔄

- [x] Review and harden existing Pilot/Production environment cards
- [x] Review and harden existing vLLM + SGLang stack cards
- [x] Publish/update stack-selection matrix by environment tier
- [ ] Expand environment tier docs for Pilot and Production

**Exit criteria:** clear migration path beyond Ollama.

## Week 4 — Quality + Validation Hardening ⬚

- [x] Add lightweight artifact validation script/checklist
- [ ] Run one full review cycle on existing artifacts and fix weak spots
- [ ] Optional (only if core is stable early): add one workflow guide example (Dify or n8n)

**Exit criteria:** contributors can draft and merge core artifacts with low confusion and consistent quality.

---

## Minimum Resources to Participate

> | Resource | Requirement |
> |---|---|
> | **Hardware** | Mac mini M4 24GB or equivalent (16GB+ RAM) |
> | **Software** | Git, Ollama, text editor |
> | **Time** | ~2 hours/week |
> | **Access** | GitHub repo write access |

→ See [START_HERE.md](START_HERE.md) for Week 1 step-by-step instructions.

---

## Out-of-Scope for now

- Final publishing platform decision (GitBook/Starlight/other)
- Expanding template types beyond model/guide/playbook
- Full production architecture before pilot documentation is stable
