# Contributing

This repo is optimized for fast, high-quality documentation contributions.

## Contribution flow

1. Choose a task from [packages/quickstart-v1/README.md](packages/quickstart-v1/README.md).
2. Build/update artifact using the matching template **or use a skill** from `.skills/` to generate a first draft.
3. Review and refine the draft (skill output is draft-only).
4. Validate commands, links, and constraints.
5. Open PR with one focused change set.

## Using skills (optional)

Skills in `.skills/` generate first drafts from templates. Use them to start fast, then edit for accuracy.

- `gen-model-card` → model cards
- `gen-guide` → implementation guides
- `gen-playbook` → operational playbooks
- `gen-hardware-profile` → hardware profiles
- `gen-inference-stack` → inference stack cards
- `gen-technology-pattern` → technology pattern docs

## Branch naming

- `docs/<topic>`
- `guide/<topic>`
- `playbook/<topic>`
- `model/<topic>`

## PR title format

- `model-card: <title>`
- `guide: <title>`
- `playbook: <title>`
- `docs: <title>`

## PR checklist (required)

- [ ] No placeholders (`TBD`, `...`)
- [ ] Correct template used
- [ ] Guide includes verification + rollback
- [ ] Playbook includes trigger + escalation + rollback
- [ ] Constraints documented (hardware + environment fit)
- [ ] Links to related artifacts included

## Review expectations

- Keep PRs small and reviewable.
- Human review is mandatory before merge.
- Skill-generated content is draft-only until verified.
