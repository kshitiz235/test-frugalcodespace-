---
name: gen-playbook
description: >
  Generate structured operational playbooks for recurring operational scenarios such as incident
  response, deployment rollouts, governance checks, and compliance procedures. Use this skill
  whenever the user mentions: playbook, runbook, incident response, deployment procedure, escalation
  guide, operational checklist, SLO/SLA response, rollback plan, on-call procedure, DR drill, or
  compliance workflow. Trigger even when the user says things like "write me a procedure for X",
  "how should we handle Y incidents", "create a response guide for Z", or "document our rollout
  process". Always use this skill for any operational documentation that involves step-by-step
  procedures, escalation paths, or failure handling — even if the word "playbook" is never used.
---

# gen-playbook

Generate complete, operator-ready playbooks for recurring operational scenarios. The output is a
structured Markdown file that operators can follow quickly during real incidents or operational tasks.

---

## Inputs (collect before generating)

| Input | Required | Description |
|---|---|---|
| `scenario` | ✅ | The operational event being documented (e.g., "model deployment failure", "data pipeline incident") |
| `trigger_conditions` | ✅ | What activates this playbook (alerts, thresholds, manual triggers) |
| `escalation_owners` | ✅ | Named teams or roles (e.g., "Platform SRE", "Data Engineering Lead") |
| `kpis_slos` | ✅ | Measurable targets that define success/failure (e.g., "p99 < 200ms", "uptime > 99.9%") |
| `environment` | ⚠️ optional | Hardware, runtime, network context — infer reasonable defaults if not provided |
| `risk_level` | ⚠️ optional | LOW / MEDIUM / HIGH / CRITICAL — infer from scenario if not stated |

If any required input is missing, ask the user to supply it before proceeding. Do not generate
with placeholders for required fields.

---

## Generation Workflow

Follow these steps **in order** for every playbook:

### 1. Interpret the Scenario
- Identify the operational domain: incident response, deployment, governance, compliance, DR, etc.
- Determine blast radius and who is affected
- Infer risk level if not explicitly provided

### 2. Identify Trigger Conditions
- List specific, observable conditions that activate this playbook
- Include: alert names, metric thresholds, manual triggers, scheduled checks
- Minimum 2 trigger conditions; aim for 3–5

### 3. Generate Step-by-Step Procedures (15-Minute Fast Path)
- Write as numbered imperative commands: "Run X", "Check Y", "Restart Z"
- Each step must be completable in under 2 minutes
- 6–12 steps total — enough to stabilize, not a full runbook
- Include exact commands, file paths, or dashboard links where possible

### 4. Define Validation Gates
- Exactly 4 gates: A (service up), B (model/system responds), C (UI/API reachable), D (sample task works)
- Each gate must have a pass/fail criterion (not just "check if it works")

### 5. Document Failure Branches
- Identify the top 5 most likely failure modes
- Format: **Symptom → Likely Cause → Fix**
- Fixes must be actionable (not "contact vendor")

### 6. Build Escalation Matrix
- Map conditions to specific owners/teams
- Include: time-based escalation (e.g., "if unresolved after 15min → escalate to X")
- At minimum: L1 on-call, L2 team lead, L3 executive/stakeholder

### 7. Write Rollback Instructions
- Specific steps to undo or revert — not just "restore backup"
- Cover: stop services, restore config, verify clean state
- Include expected time to restore

### 8. Add Security & Ops Notes
- Data sensitivity and handling requirements
- Port/network exposure risks
- Where secrets are stored and who has access
- Any audit/compliance logging requirements

### 9. Apply Frugal Lens Analysis
Always include all three dimensions:
- **Cost impact**: infrastructure cost change, licensing, observability overhead
- **Sovereignty impact**: data residency, vendor lock-in risk, open-source alternatives
- **Maintainability impact**: operational complexity, documentation burden, team skill requirements

### 10. Write Postmortem Checklist
Always append a postmortem checklist with at minimum:
- [ ] Timeline documented
- [ ] Root cause identified
- [ ] Customer/stakeholder impact quantified
- [ ] Corrective actions assigned with owners and due dates
- [ ] Playbook updated based on lessons learned
- [ ] Retrospective meeting scheduled

---

## Output Template (STRICT — do not deviate from this structure)

```markdown
# Playbook: [Scenario Name]

> **Trigger Conditions:** [Comma-separated list of what activates this playbook]  
> **Risk Level:** [LOW / MEDIUM / HIGH / CRITICAL]  
> **Last Updated:** [YYYY-MM-DD]  
> **Owner:** [Primary team or role]

---

## Purpose

[One sentence: what this playbook achieves and what success looks like.]

---

## Environment Profile

| Dimension | Value |
|---|---|
| Hardware | [e.g., GPU nodes, t3.xlarge, edge device] |
| Runtime | [e.g., Docker 24, Python 3.11, K8s 1.28] |
| Network Mode | [e.g., VPC-isolated, public-facing, air-gapped] |
| Risk Level | [LOW / MEDIUM / HIGH / CRITICAL] |

---

## Preconditions (Hard Checks)

Before starting, verify ALL of the following:

- [ ] Device / host is reachable (ping or health endpoint responds)
- [ ] Required ports are available: [list ports]
- [ ] Disk space ≥ [X]GB on [path]
- [ ] Required credentials/tokens present: [list names, not values]
- [ ] [Scenario-specific check 1]
- [ ] [Scenario-specific check 2]

⛔ **Do not proceed if any precondition fails.** Escalate immediately.

---

## 15-Minute Fast Path

> **Goal:** Stabilize the system within 15 minutes of playbook activation.

1. [Imperative action — include exact command or dashboard link if applicable]
2. [Imperative action]
3. [Imperative action]
4. [Imperative action]
5. [Imperative action]
6. [Imperative action]
_[Add steps as needed, max 12]_

---

## Validation Gates

| Gate | Check | Pass Criterion | Fail Action |
|---|---|---|---|
| **A — Service Up** | [How to check] | [Specific pass condition] | [What to do on fail] |
| **B — System Responds** | [How to check] | [Specific pass condition] | [What to do on fail] |
| **C — UI/API Reachable** | [How to check] | [Specific pass condition] | [What to do on fail] |
| **D — Sample Task Works** | [How to check] | [Specific pass condition] | [What to do on fail] |

---

## Failure Branches (Top 5)

| # | Symptom | Likely Cause | Fix |
|---|---|---|---|
| 1 | [Observable symptom] | [Root cause] | [Specific fix] |
| 2 | [Observable symptom] | [Root cause] | [Specific fix] |
| 3 | [Observable symptom] | [Root cause] | [Specific fix] |
| 4 | [Observable symptom] | [Root cause] | [Specific fix] |
| 5 | [Observable symptom] | [Root cause] | [Specific fix] |

---

## Escalate If

| Condition | Escalate To | Channel | SLA |
|---|---|---|---|
| Unresolved after 15 min | [L1 On-Call Name/Role] | [Slack / PagerDuty / Phone] | Immediate |
| Service down > 30 min | [L2 Team Lead] | [Channel] | 30 min |
| Customer impact confirmed | [L3 Executive / Stakeholder] | [Channel] | 30 min |
| [Scenario-specific condition] | [Owner] | [Channel] | [SLA] |

---

## Rollback

> **Estimated Restore Time:** [X minutes]

1. Stop affected services: `[command]`
2. Restore previous configuration: `[command or procedure]`
3. Verify clean state: `[validation command or check]`
4. Re-run Validation Gates A–D before declaring restored
5. Notify stakeholders of rollback completion

---

## Security & Ops Notes

- **Data handling:** [Sensitivity level, PII presence, retention requirements]
- **Port exposure:** [Which ports are opened, to whom, and for how long]
- **Secrets location:** [Vault path, env var names — never actual values]
- **Audit logging:** [What is logged, where, retention period]
- **Compliance:** [Relevant frameworks: SOC2, HIPAA, GDPR, etc.]

---

## Extension Path

Next operational improvements to consider:
1. [Automation opportunity]
2. [Monitoring/alerting improvement]
3. [Documentation or training gap]

---

## Notes (Frugal Lens)

| Dimension | Analysis |
|---|---|
| **Cost impact** | [Infrastructure cost change, licensing delta, observability overhead] |
| **Sovereignty impact** | [Data residency requirements, vendor lock-in risk, open-source alternatives] |
| **Maintainability impact** | [Operational complexity, documentation burden, required team skills] |

---

## Postmortem Checklist

To be completed within 48 hours of incident resolution:

- [ ] Timeline documented from detection to resolution
- [ ] Root cause identified and verified
- [ ] Customer / stakeholder impact quantified (users affected, duration, data loss if any)
- [ ] Corrective actions assigned with named owners and due dates
- [ ] This playbook updated based on lessons learned
- [ ] Retrospective meeting scheduled within 5 business days
- [ ] Metrics reviewed against KPIs/SLOs: [list your KPIs/SLOs here]
```

---

## Output File Naming

Save the playbook to:
```
playbooks/[NN]-[scenario-slug].md
```

Rules:
- `NN` = zero-padded sequence number (01, 02, 03…). Check existing files in `playbooks/` to determine the next number. If the directory doesn't exist, start at `01`.
- `scenario-slug` = lowercase, hyphen-separated, max 5 words (e.g., `model-deployment-incident`, `database-failover`, `api-rate-limit-breach`)

Example: `playbooks/01-model-deployment-incident.md`

Create the `playbooks/` directory if it does not exist.

---

## Hard Rules (enforced for every output)

1. ✅ **Trigger conditions must be explicit** — at least 2 observable, specific conditions
2. ✅ **Escalation matrix must be complete** — minimum 3 levels (L1/L2/L3) with named owners
3. ✅ **Rollback steps must be specific** — numbered, with commands or procedures, not vague
4. ✅ **Postmortem checklist must be present** — minimum 5 items, including KPI/SLO review
5. ✅ **Frugal Lens must cover all 3 dimensions** — cost, sovereignty, maintainability
6. ✅ **All 4 validation gates must be present** — A through D, each with pass criteria
7. ✅ **Top 5 failure branches required** — no fewer than 5 entries in the failure table
8. ✅ **No placeholder text in required fields** — [brackets] are template markers, not acceptable output

---

## Quality Self-Check

Before writing the file, mentally verify:
- [ ] All 8 required inputs accounted for (inferred or provided)
- [ ] 15-minute fast path is actually executable in 15 minutes
- [ ] Every escalation owner is a role or team, not "someone"
- [ ] Rollback includes a verification step
- [ ] Frugal Lens is specific to this scenario, not generic filler
- [ ] Postmortem checklist references the scenario's actual KPIs/SLOs
