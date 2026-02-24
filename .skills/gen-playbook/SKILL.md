---
name: gen-playbook
description: Generate operational playbooks for recurring scenarios (incident response, rollout governance, compliance) using a strict template.
---

# gen-playbook

## Input
- scenario
- trigger conditions
- escalation owners
- KPIs/SLOs

## Output
- Write to `playbooks/[NN]-[scenario].md`
- Must follow `templates/playbook-template.md`

## Hard rules
- Include explicit trigger and escalation matrix
- Include postmortem checklist
- Include Frugal Lens
