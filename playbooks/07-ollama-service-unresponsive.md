# Playbook: Ollama Inference Service Unresponsive

> **Trigger Conditions:** `/api/tags` health check returns non-200 for ≥ 2 consecutive minutes, model generate request times out after 30s, Ollama process not found in `systemctl status ollama`, response latency p95 > 3s sustained for ≥ 5 minutes, manual declaration by on-call engineer  
> **Risk Level:** HIGH  
> **Last Updated:** 2026-03-08  
> **Owner:** AI Platform Team

---

## Purpose

Restore the Ollama inference service to a healthy, responding state within 15 minutes, with success defined as all health checks passing and model response latency consistently below 3 seconds.

---

## Environment Profile

| Dimension | Value |
|---|---|
| Hardware | GPU node (NVIDIA) or high-RAM CPU host (≥ 32GB RAM for 7B models, ≥ 64GB for 13B+) |
| Runtime | Ollama v0.1.x, Linux (Ubuntu 22.04+), systemd service, NVIDIA drivers 525+ if GPU |
| Network Mode | VPC-isolated or localhost; Ollama API on port 11434; optionally fronted by reverse proxy |
| Risk Level | HIGH |

---

## Preconditions (Hard Checks)

Before starting, verify ALL of the following:

- [ ] Host is reachable: `ping <ollama-host>` or `ssh ops@<ollama-host>`
- [ ] Required ports: 11434 (Ollama API), 22 (SSH access)
- [ ] Disk space ≥ 10GB on `/usr/share/ollama` or model storage path (models can be 4–70GB)
- [ ] Required credentials present: `OLLAMA_HOST_SSH_KEY`, `OLLAMA_API_URL` env var
- [ ] systemd is accessible: `ssh ops@<ollama-host> systemctl status ollama`
- [ ] Model files are present: `ls ~/.ollama/models/` or `ollama list` returns at least one model

⛔ **Do not proceed if any precondition fails.** Escalate immediately.

---

## 15-Minute Fast Path

> **Goal:** Restore Ollama to a healthy, responding state within 15 minutes.

1. Acknowledge alert in PagerDuty and post in `#incidents`: "Investigating Ollama service down on `<host>` — [your name] responding"
2. Check current service status: `systemctl status ollama`
3. Inspect the last 50 log lines for the root cause: `journalctl -u ollama -n 50 --no-pager`
4. Attempt a clean service restart: `sudo systemctl restart ollama`
5. Wait 15 seconds, then verify service came up: `systemctl is-active ollama` — should return `active`
6. Hit the health endpoint directly: `curl -sf http://localhost:11434/api/tags` — expect HTTP 200 with a JSON model list
7. If health check still fails after restart, check for port conflicts: `sudo ss -tlnp | grep 11434`
8. If another process is holding port 11434, identify and kill it: `sudo fuser -k 11434/tcp` then restart Ollama: `sudo systemctl start ollama`
9. Run a quick model smoke test: `curl -X POST http://localhost:11434/api/generate -d '{"model":"<your-model>","prompt":"ping","stream":false}'`
10. Confirm response arrives within 3 seconds; measure with: `time curl -X POST http://localhost:11434/api/generate -d '{"model":"<your-model>","prompt":"ping","stream":false}'`
11. Post update in `#incidents`: "Ollama restored on `<host>` — health check passing, latency `<Xs>` — monitoring for 5 min"

---

## Validation Gates

| Gate | Check | Pass Criterion | Fail Action |
|---|---|---|---|
| **A — Service Up** | `systemctl is-active ollama` | Returns `active` with no failed units | Force-stop and restart: `sudo systemctl stop ollama && sleep 5 && sudo systemctl start ollama` |
| **B — System Responds** | `curl -sf http://localhost:11434/api/tags` | HTTP 200 with JSON body listing at least one model within 2s | Check logs: `journalctl -u ollama -n 100`; look for model load errors or OOM kills |
| **C — UI/API Reachable** | Hit Ollama via reverse proxy or configured `OLLAMA_API_URL`: `curl -sf $OLLAMA_API_URL/api/tags` | HTTP 200 through the proxy/load balancer within 2s | Check nginx/caddy proxy config; verify upstream points to correct host:11434 |
| **D — Sample Task Works** | `curl -X POST http://localhost:11434/api/generate -d '{"model":"<model>","prompt":"respond with ok","stream":false}'` | JSON response with `response` field populated, total round-trip < 3s | Check GPU/CPU availability; model may need reload: `ollama run <model> ""` |

---

## Failure Branches (Top 5)

| # | Symptom | Likely Cause | Fix |
|---|---|---|---|
| 1 | `systemctl restart ollama` succeeds but `/api/tags` still returns 503 | Model failed to load into memory — OOM during startup | Check available RAM/VRAM: `free -h` and `nvidia-smi`; if insufficient, stop competing processes or switch to a smaller quantised model: `ollama pull <model>:q4_0` |
| 2 | Ollama process running but responses timeout consistently | Model context window exhausted or inference thread deadlocked | Restart service to clear state: `sudo systemctl restart ollama`; if recurring, check for stuck requests in logs with `journalctl -u ollama | grep "context length"` |
| 3 | Port 11434 in use by another process after Ollama crash | Previous Ollama process left a zombie or another service claimed the port | Identify: `sudo ss -tlnp | grep 11434`; kill the conflicting PID: `sudo kill -9 <pid>`; then: `sudo systemctl start ollama` |
| 4 | Service starts but `ollama list` returns empty — no models found | Model files missing or corrupted, or `OLLAMA_MODELS` env var pointing to wrong path | Verify path: `echo $OLLAMA_MODELS` or default `~/.ollama/models/`; re-pull the required model: `ollama pull <model-name>` |
| 5 | Latency consistently > 3s even after service restart | CPU-only inference on undersized host, or GPU not being utilised | Check if GPU is detected: `ollama run <model> "" 2>&1 | grep -i gpu`; if CPU fallback, verify CUDA drivers: `nvidia-smi`; if host is undersized, escalate to Infrastructure team for hardware review |

---

## Escalate If

| Condition | Escalate To | Channel | SLA |
|---|---|---|---|
| Service not restored within 8 min of restart attempt | AI Platform On-Call | PagerDuty + `#incidents` | Immediate |
| OOM or hardware resource exhaustion confirmed | Infrastructure Team On-Call | `#incidents` + direct Slack DM | Immediate |
| Service unrestored after 15 min | AI Platform Team Lead | `#incidents` + direct Slack DM | 15 min |
| Latency SLO (< 3s) not met after full service restoration | AI Platform Team Lead + Infrastructure Team | `#incidents` | 15 min |
| Multiple Ollama hosts affected simultaneously | VP AI Platform + Infrastructure Team Lead | `#exec-incidents` + phone | Immediate |

---

## Rollback

> **Estimated Restore Time:** 5–8 minutes

1. Stop the current Ollama service: `sudo systemctl stop ollama`
2. Restore the last known-good Ollama binary if a version update caused the failure: `sudo cp /usr/local/bin/ollama.bak /usr/local/bin/ollama`
3. Restore the previous service configuration if it was changed: `sudo cp /etc/systemd/system/ollama.service.bak /etc/systemd/system/ollama.service && sudo systemctl daemon-reload`
4. Verify model files are intact at the expected path: `ls -lh ~/.ollama/models/manifests/`
5. Start the service on the restored binary: `sudo systemctl start ollama`
6. Re-run Validation Gates A–D before declaring service restored
7. Notify stakeholders in `#incidents`: "Ollama rolled back to previous version — health checks passing"

---

## Security & Ops Notes

- **Data handling:** Ollama processes inference requests locally — prompts and responses are not sent to external APIs. However, if any requests contain user PII, ensure logs (`journalctl`) are not retained longer than your data policy requires. Default log retention: 30 days.
- **Port exposure:** Port 11434 must never be exposed to the public internet — it has no authentication by default. Bind Ollama to localhost only (`OLLAMA_HOST=127.0.0.1`) and front with an authenticated reverse proxy if external access is needed.
- **Secrets location:** No API keys are required for local Ollama operation. If using a reverse proxy with auth tokens, store those in Vault at `secret/ai-platform/ollama-proxy-token`. The `OLLAMA_API_URL` env var is set in `/etc/systemd/system/ollama.service.d/override.conf`.
- **Audit logging:** All service start/stop/restart events are captured by systemd journal. Forward to your central log aggregator (e.g., Loki, CloudWatch) for retention. Log `journalctl -u ollama` output to `/var/log/ollama-incident-<date>.log` during any incident for postmortem use.
- **Compliance:** Ollama runs models entirely on-premises — no data leaves the host. This satisfies air-gapped and data-residency requirements. Confirm model weights were sourced from approved registries and have not been tampered with: `ollama show <model> --modelfile` to inspect provenance.

---

## Extension Path

Next operational improvements to consider:
1. **Automated health check + self-heal:** Configure a systemd watchdog (`WatchdogSec=30`) in the Ollama service unit so systemd automatically restarts the process if it stops responding — eliminating most manual restarts
2. **Latency alerting in Prometheus:** Instrument Ollama response time via a lightweight sidecar scraper and alert in Grafana when p95 > 2s (warning) and > 3s (critical) — giving a lead-time window before SLO breach
3. **Model pre-load verification:** Add a post-start systemd `ExecStartPost` hook that runs the Gate D smoke test automatically after every service start, so failed model loads are caught immediately rather than during live traffic

---

## Notes (Frugal Lens)

| Dimension | Analysis |
|---|---|
| **Cost impact** | Ollama is fully open-source with zero licensing cost — a core advantage over hosted inference APIs. Infrastructure cost is the host itself (GPU or high-RAM CPU). Downtime cost is opportunity cost only: no per-token billing means no direct spend during outages. Adding a warm standby host doubles hardware cost but cuts RTO significantly; evaluate based on incident frequency. |
| **Sovereignty impact** | Ollama is a best-in-class sovereignty choice — all inference runs locally, no data crosses to external vendors, and model weights are self-hosted. Maintain a local model registry mirror (e.g., using `ollama pull` from an internal Artifactory or Nexus proxy) to avoid dependency on `ollama.com` or HuggingFace during incidents. The binary itself is open-source (MIT licence). |
| **Maintainability impact** | Ollama's systemd integration is simple to operate, but model management (pulling, updating, switching quantisations) requires team familiarity. Ensure at least 2 engineers per team know how to use `ollama pull`, `ollama list`, `ollama rm`, and how to read `journalctl` output. Document which model names and tags are approved for production in a central model registry to avoid version drift across hosts. |

---

## Postmortem Checklist

To be completed within 48 hours of incident resolution:

- [ ] Timeline documented: alert time, acknowledgement time, restart attempt time, service restore time
- [ ] Root cause identified and verified (OOM? port conflict? model corruption? version regression? deadlock?)
- [ ] Customer / stakeholder impact quantified: requests failed or timed out, downstream services affected, duration of degradation
- [ ] Corrective actions assigned with named owners and due dates (e.g., "add systemd watchdog — AI Platform — due YYYY-MM-DD")
- [ ] This playbook updated based on lessons learned
- [ ] Retrospective meeting scheduled within 5 business days
- [ ] Metrics reviewed against KPIs/SLOs: service restored within 15 min, response latency p95 < 3s, health check passing continuously for ≥ 10 min post-restore
