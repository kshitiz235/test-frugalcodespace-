# Quick Start Package v1

This is the deliverables hub for the minimal modular documentation package.

## Key docs
- Navigation map: `packages/quickstart-v1/NAVIGATION.md`
- Start here: `packages/quickstart-v1/START_HERE.md`
- Implementation plan: `packages/quickstart-v1/PLAN_4_WEEKS.md`

## Package Goal
Prove the documentation hierarchy end-to-end:

`components -> guides -> playbooks`

Optional helper layer: `snippets` (only when needed).

## Required Deliverables (baseline now in repo)

### Components
- [x] `components/environments/development.md`
- [x] `components/software/ollama.md`
- [x] `components/models/qwen3-8b.md`
- [x] `components/hardware/apple-mac-mini-m4-24gb.md`

### Optional snippets (use when needed)
- [x] `snippets/01-ollama-qwen3-development.md`
- [x] `snippets/02-stack-selection-matrix.md`

### Delivery scripts
- [x] `packages/quickstart-v1/deploy/docker-compose/open-webui-ollama.yml`

### Guides
- [x] `guides/01-offline-chatgpt-service.md`
- [x] `guides/02-rag-on-mac-mini.md`

### Playbooks
- [x] `playbooks/01-open-webui-local-deploy.md`
- [x] `playbooks/03-promote-development-to-pilot.md`

## Contribution targets (next)
- Improve one existing artifact for clarity/verification quality
- Add one new artifact that follows hierarchy and links correctly
- Pass all done criteria below

## Done Criteria
- [ ] All links resolve
- [ ] No placeholders (`TBD`, `...`)
- [ ] Guides include verification + rollback
- [ ] Playbooks include trigger/escalation/rollback
- [ ] Constraints documented (hardware + environment fit)

## Owner / Review
- **Owner:** Frugal AI Docs Team
- **Reviewer:** Ricky
