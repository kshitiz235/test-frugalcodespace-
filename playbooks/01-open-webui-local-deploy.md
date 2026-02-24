# Playbook: Open WebUI Local Deploy (DGX Spark style)

## Purpose
Deploy Open WebUI with local model serving so users can access a browser UI on local infrastructure.

## Environment Profile
- **Hardware:** DGX Spark (or equivalent GPU host)
- **Runtime:** Docker
- **Network mode:** LAN
- **Risk level:** Medium

## Preconditions (hard checks)
- [ ] Device reachable over local network
- [ ] Docker installed and running
- [ ] Sufficient disk for image + model downloads
- [ ] Port policy allows intended UI/model ports

## 15-Minute Fast Path
1. Pull/start Open WebUI stack with integrated model runtime.
2. Confirm container health and logs.
3. Open local browser endpoint and run first prompt.

## Validation Gates
- **Gate A (Service up):** container status = running
- **Gate B (Model responds):** first prompt returns non-error output
- **Gate C (UI reachable):** browser opens local URL
- **Gate D (Sample task works):** "Summarize this paragraph in 3 bullets"

## Failure Branches (Top 5)
- **Symptom:** Container exits immediately → **Likely cause:** bad env vars → **Fix:** review compose/env and restart
- **Symptom:** UI unreachable → **Likely cause:** blocked port/firewall → **Fix:** open port or bind to correct interface
- **Symptom:** Very slow response → **Likely cause:** large model for hardware → **Fix:** switch to smaller/quantized model
- **Symptom:** Download stalls → **Likely cause:** network bottleneck → **Fix:** retry off-peak or pre-download artifacts
- **Symptom:** Permission denied (Docker) → **Likely cause:** user group/session issue → **Fix:** update user permissions + re-login

## Escalate If
- Repeated container crashes after clean config re-apply → Infra owner
- Security concern (unexpected external exposure) → Security owner

## Rollback
- Stop and remove containers.
- Revert to previously known-good compose/env.

## Security & Ops Notes
- Data handling: keep conversation data local unless explicitly exported.
- Port exposure: avoid public bind by default.
- Secrets location: use env files not committed to git.

## Extension Path (next 1-2 steps)
- Add auth/SSO and role controls.
- Add curated model catalog with hardware fit labels.

## Notes (Frugal Lens)
- **Cost impact:** moderate one-time setup; low recurring cloud cost.
- **Sovereignty impact:** strong local control of model + data path.
- **Maintainability impact:** medium; requires basic Docker ops hygiene.
