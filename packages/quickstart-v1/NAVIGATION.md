# Navigation Map (Canonical)

Use this file as the single source of truth for **what is required now** vs **what is optional**.

## Required Now (Baseline)
Focus here for first contribution:
1. [packages/quickstart-v1/START_HERE.md](START_HERE.md)
2. [packages/quickstart-v1/README.md](README.md)
3. [packages/quickstart-v1/PLAN_4_WEEKS.md](PLAN_4_WEEKS.md)

Core hierarchy to follow:
- `components/` → facts + constraints
- `guides/` → implementation
- `playbooks/` → operations

`snippets/` is optional helper material (use when command duplication appears).

## Optional / Extended (Not required for first PR)
Use only after baseline is stable:
- Stage-3 workflow/platform references (Dify, n8n, RAG/MCP pattern extensions)
- Additional templates beyond core quick-start flow
- Advanced deployment expansion beyond baseline compose starter

## Reader Paths
### Contributor (first week)
- Read: `START_HERE.md` → `README.md` → `CONTRIBUTING.md`
- Goal: 1 small PR that passes quick-start done criteria.

### Operator (running systems)
- Read: package `README.md` + relevant `guides/` and `playbooks/`
- Goal: deploy and validate with rollback available.

### Architect (design/roadmap)
- Read: package `PLAN_4_WEEKS.md` + root `README.md` + `REPO_DECISIONS.md`
- Goal: adjust scope without breaking first-contribution path clarity.
