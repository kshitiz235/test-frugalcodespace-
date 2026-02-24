# Frugal AI Playbook

Modular docs for building **local-first AI systems**.

> **At a glance:** compose docs by swapping components.
> `components → guides → playbooks` (`snippets` optional)

## Start Here

1. [packages/quickstart-v1/NAVIGATION.md](packages/quickstart-v1/NAVIGATION.md) (required vs optional map)
2. [packages/quickstart-v1/START_HERE.md](packages/quickstart-v1/START_HERE.md)
3. [packages/quickstart-v1/README.md](packages/quickstart-v1/README.md) (required deliverables)
4. [packages/quickstart-v1/PLAN_4_WEEKS.md](packages/quickstart-v1/PLAN_4_WEEKS.md) (implementation plan)
5. Open one small PR.

## How modular works

1. Pick components (hardware + stack + model + environment)
2. Assemble a guide from those components
3. Operate with a playbook

**Swap example:**

- Variant A: `Mac mini + Ollama + Qwen3`
- Variant B: `DGX + vLLM + Qwen3-VL`
- Same structure, different component choices.

---

## System Design (simplified hierarchy)

```text
components (facts + constraints)
    ↓
guides (how to implement)
    ↓
playbooks (how to operate/respond)
```

- Update facts in `components` first.
- Build implementation in `guides`.
- Build operations/incident handling in `playbooks`.

### Where do snippets fit?

`snippets/` is optional support material. Use it only when command blocks are duplicated across multiple guides/playbooks.

## Guide vs Playbook

- **Guide** = build/run something step-by-step (setup, verification, rollback)
- **Playbook** = runbook for operations/incidents (triggers, escalation, rollback)

---

## Scope

### Stage 1 (required)

- Model cards
- Guides
- Playbooks
- Core templates:
  - `templates/model-card-template.md`
  - `templates/guide-template.md`
  - `templates/playbook-template.md`

### Stage 2 (implemented)

Constraint-aware components exist for:

- Inference stacks (Ollama, LM Studio, vLLM, SGLang, OpenRouter fallback)
- Hardware (Mac mini, MacBook Pro, DGX-equivalent)
- Environments (Development, Pilot, Production)

### Stage 3 (optional, references already present)

- Dify / n8n
- RAG / MCP patterns
- Agentic framework packs

---

## Compatibility snapshot (quick read)

| Environment | Preferred stack | Notes |
|---|---|---|
| Development | Ollama / LM Studio | fastest local start |
| Pilot | Ollama (small) or vLLM/SGLang | move to API stack as load grows |
| Production | vLLM / SGLang / OpenRouter fallback | stricter ops + governance required |

---

## Rules

1. No placeholders (`TBD`, `...`, empty bullets).
2. Guides must include verification + rollback.
3. Playbooks must include trigger + escalation + rollback.
4. Document constraints (hardware + environment fit).
5. Skill output is draft-only until human-verified.

---

## Navigation

- `components/` factual source-of-truth cards
- `snippets/` optional reusable command/config blocks
- `guides/` implementation docs
- `playbooks/` runbooks
- `templates/` artifact schemas + examples
- `packages/` deliverables hubs, plans, and deployment starters

## Skills (Agentic Drafting)

This repo includes **agentic skills** that generate first-draft artifacts from templates.
The workflow is: **skill generates draft → human reviews → merge**.

| Skill | Template | Output |
|---|---|---|
| `gen-model-card` | `templates/model-card-template.md` | `components/models/` |
| `gen-guide` | `templates/guide-template.md` | `guides/` |
| `gen-playbook` | `templates/playbook-template.md` | `playbooks/` |
| `gen-hardware-profile` | `templates/hardware-profile-template.md` | `components/hardware/` |
| `gen-inference-stack` | `templates/inference-stack-template.md` | `components/software/` |
| `gen-technology-pattern` | `templates/technology-pattern-template.md` | `components/software/` |

> Skills live in `.skills/`. Output is **draft-only** until human-verified.
> See [.skills/README.md](.skills/README.md) for usage rules.

## [REQUIRED] Deliverables Hub

- [packages/quickstart-v1/README.md](packages/quickstart-v1/README.md)

## [OPTIONAL] Starter Examples

- [components/models/qwen3-8b.md](components/models/qwen3-8b.md)
- [components/models/qwen3-vl-8b-instruct.md](components/models/qwen3-vl-8b-instruct.md)
- [guides/01-offline-chatgpt-service.md](guides/01-offline-chatgpt-service.md)
- [guides/02-rag-on-mac-mini.md](guides/02-rag-on-mac-mini.md)
- [playbooks/01-open-webui-local-deploy.md](playbooks/01-open-webui-local-deploy.md)

## Hierarchy Demo Path

1. [components/environments/development.md](components/environments/development.md)
2. [components/software/ollama.md](components/software/ollama.md)
3. [components/models/qwen3-8b.md](components/models/qwen3-8b.md)
4. [guides/01-offline-chatgpt-service.md](guides/01-offline-chatgpt-service.md)
5. [playbooks/03-promote-development-to-pilot.md](playbooks/03-promote-development-to-pilot.md)

Optional helper link:

- [snippets/01-ollama-qwen3-development.md](snippets/01-ollama-qwen3-development.md)

Publishing platform stays open (GitBook/Starlight/other).
