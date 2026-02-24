# Playbook: Promote Local Inference from Development to Pilot

## Purpose

Move a working local inference setup into a controlled pilot safely.

## Environment Profile

- **Hardware:** Mac mini / GPU workstation
- **Runtime:** Ollama (small pilot) or vLLM/SGLang (recommended if multi-user)
- **Network mode:** LAN
- **Risk level:** Medium

## Preconditions (hard checks)

- [ ] Development guide completed successfully
- [ ] Basic verification logs captured
- [ ] Pilot owner assigned
- [ ] Rollback path agreed

## 15-Minute Fast Path

1. Select target stack using [Stack Selection Matrix](../snippets/02-stack-selection-matrix.md).
2. Deploy minimal pilot endpoint and test with 3 representative prompts.
3. Share pilot access to limited users and collect first feedback.

## Validation Gates

- **Gate A (Service up):** endpoint responds consistently
- **Gate B (Model responds):** output quality acceptable for pilot scenarios
- **Gate C (Access control):** pilot access restricted to approved users
- **Gate D (Rollback tested):** service can be reverted in one step

## Failure Branches (Top 5)

- High latency → likely undersized hardware → move to smaller model or stronger host
- Frequent timeouts → likely stack mismatch → move from local runtime to API serving stack
- Inconsistent outputs → likely prompt/process drift → standardize prompts and test cases
- Access confusion → likely weak pilot boundaries → document allowed users and support channel
- Recovery unclear → likely missing rollback rehearsal → execute rollback drill before wider pilot

## Escalate If

- Pilot blocks critical workflow for >30 minutes → pilot owner + infra owner
- Security/privacy concern appears → security owner immediately

## Rollback

- Disable pilot endpoint
- Revert to prior stable local setup and known-good model version

## Security & Ops Notes

- Avoid exposing pilot service publicly by default
- Keep credentials out of docs and prompts
- Log only non-sensitive test prompts/results

## Extension Path (next 1-2 steps)

- Add monitoring dashboard for latency/error rate
- Decide production candidate stack (vLLM/SGLang)

## Notes (Frugal Lens)

- **Cost impact:** moderate increase from dev to pilot
- **Sovereignty impact:** still high if hosted locally/privately
- **Maintainability impact:** increases as user count grows
