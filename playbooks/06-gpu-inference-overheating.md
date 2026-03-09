# Playbook: GPU Inference Server Overheating

> **Trigger Conditions:** GPU temperature ≥ 85°C for ≥ 3 consecutive minutes, GPU temperature ≥ 95°C (immediate), NVIDIA DCGM thermal alert fires, inference pod crash due to SIGKILL from thermal throttle, manual declaration by on-call engineer  
> **Risk Level:** CRITICAL  
> **Last Updated:** 2026-03-08  
> **Owner:** Infrastructure Ops

---

## Purpose

Safely reduce GPU temperature and restore full inference capacity within 30 minutes, with success defined as all GPUs sustaining < 80°C under load and inference error rate returning to below 0.5%.

---

## Environment Profile

| Dimension | Value |
|---|---|
| Hardware | NVIDIA A100 / H100 GPU nodes; server-grade chassis with active cooling |
| Runtime | Docker 24, CUDA 12.x, NVIDIA drivers 525+, K8s 1.28 |
| Network Mode | VPC-isolated; inference endpoint via internal ALB |
| Risk Level | CRITICAL |

---

## Preconditions (Hard Checks)

Before starting, verify ALL of the following:

- [ ] SSH access to affected GPU host is available: `ssh ops@<gpu-host>`
- [ ] Required ports available: 22 (SSH), 9400 (DCGM metrics), 8080 (inference API)
- [ ] Disk space ≥ 5GB on `/var/log` for thermal diagnostics
- [ ] Required credentials present: `GPU_HOST_SSH_KEY`, `DCGM_API_TOKEN`, `K8S_KUBECONFIG`
- [ ] `nvidia-smi` is accessible on the affected host: `ssh ops@<gpu-host> nvidia-smi`
- [ ] Current GPU temperatures are readable: `nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader`

⛔ **Do not proceed if any precondition fails.** Escalate immediately.

---

## 15-Minute Fast Path

> **Goal:** Reduce GPU temperature below 80°C and stabilize inference within 15 minutes.

1. Acknowledge in PagerDuty and post in `#incidents`: "Investigating GPU overheating on `<host>` — [your name] responding"
2. Check current GPU temperatures across all GPUs: `nvidia-smi --query-gpu=index,temperature.gpu,utilization.gpu,power.draw --format=csv`
3. Immediately drain inference traffic from the affected node: `kubectl cordon <node-name> && kubectl drain <node-name> --ignore-daemonsets --delete-emptydir-data`
4. Check which pods are consuming GPU on the affected host: `kubectl get pods -A -o wide | grep <node-name>`
5. Force-stop the highest GPU utilisation workloads: `kubectl delete pod <pod-name> -n <namespace> --grace-period=0`
6. Monitor temperature descent every 30 seconds: `watch -n 30 nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader`
7. While cooling: check fan speed remotely — `nvidia-smi --query-gpu=fan.speed --format=csv,noheader`
8. If temperature does not drop below 85°C within 8 minutes, restart the NVIDIA persistence daemon: `sudo systemctl stop nvidia-persistenced && sleep 10 && sudo systemctl start nvidia-persistenced`
9. Once temperature is stable at ≤ 80°C, uncordon the node: `kubectl uncordon <node-name>`
10. Gradually reschedule inference pods and observe temperature for 3 minutes before declaring safe
11. Post update in `#incidents`: "GPU temps stable at `<temp>°C`, inference restoring — monitoring for 5 min"

---

## Validation Gates

| Gate | Check | Pass Criterion | Fail Action |
|---|---|---|---|
| **A — Service Up** | `kubectl get pods -n ml-serving -o wide \| grep <node-name>` | All inference pods in `Running` state, no restarts in last 5 min | Keep node cordoned, escalate to Infra Ops Team Lead |
| **B — System Responds** | `nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader` | All GPUs reporting ≤ 80°C under active load | Do not reschedule workloads; escalate for physical inspection |
| **C — UI/API Reachable** | `curl -sf http://alb-internal/v1/infer/health` | HTTP 200 within 2s, no 5xx errors | Check ALB target group health, verify pod endpoints registered |
| **D — Sample Task Works** | POST `{"input":"thermal test"}` to `/v1/infer` with `$MODEL_API_KEY` | Valid JSON response with `output` field, latency < 1s | Check GPU memory allocation, verify CUDA context is healthy |

---

## Failure Branches (Top 5)

| # | Symptom | Likely Cause | Fix |
|---|---|---|---|
| 1 | Temperature does not drop after draining workloads | Cooling fan failure or blocked airflow in chassis | Check fan RPM: `nvidia-smi --query-gpu=fan.speed --format=csv`; if < 30% at high temp, escalate for physical datacenter inspection immediately |
| 2 | GPU immediately re-heats when pods reschedule | Power delivery issue — GPU drawing over TDP due to misconfigured power limit | Set power cap: `sudo nvidia-smi -pl 300` (adjust to card spec); verify with `nvidia-smi --query-gpu=power.limit --format=csv` |
| 3 | Inference pods crash on reschedule with `SIGKILL` | Thermal throttle still active — CUDA context being killed by driver | Wait additional 5 min for full thermal recovery; verify with `nvidia-smi -q | grep Throttle` showing `No` |
| 4 | Temperature reads normal but inference errors persist | GPU memory corruption from thermal event | Run `nvidia-smi --query-gpu=ecc.errors.uncorrected.volatile.total --format=csv`; if > 0, reset: `sudo nvidia-smi --gpu-reset` or reboot node |
| 5 | Multiple GPU nodes overheating simultaneously | Datacenter cooling failure (CRAC unit, raised floor, ambient temp spike) | Escalate to Datacenter Ops immediately; begin emergency workload migration to alternate region or cluster |

---

## Escalate If

| Condition | Escalate To | Channel | SLA |
|---|---|---|---|
| Temperature not dropping after 8 min of workload drain | Infra Ops On-Call | PagerDuty + `#incidents` | Immediate |
| Physical fan failure suspected or confirmed | Datacenter / Hardware Ops Team | `#incidents` + phone call | Immediate |
| Service unrestored after 30 min | Infrastructure Ops Team Lead | `#incidents` + direct Slack DM | 30 min |
| Multiple nodes affected simultaneously | VP Infrastructure + Datacenter Ops | `#exec-incidents` + phone | Immediate |
| GPU ECC uncorrected errors detected | ML Platform Lead + Hardware Ops | `#incidents` + `#hardware-alerts` | 15 min |

---

## Rollback

> **Estimated Restore Time:** 10–15 minutes

1. Keep the affected node cordoned: `kubectl cordon <node-name>` — do not uncordon until fully validated
2. Redirect all inference traffic to healthy nodes by verifying ALB target group excludes the affected host
3. Restore previous GPU power limit: `sudo nvidia-smi -pl <original-wattage>` (check `/etc/infra/gpu-power-limits.conf`)
4. Restart NVIDIA persistence daemon to clear driver state: `sudo systemctl restart nvidia-persistenced`
5. Verify clean thermal state: `nvidia-smi --query-gpu=temperature.gpu,ecc.errors.uncorrected.volatile.total --format=csv` — temp ≤ 75°C and ECC errors = 0
6. Re-run Validation Gates A–D before rescheduling any workloads
7. Notify stakeholders in `#incidents`: "Node `<n>` isolated — inference running on healthy nodes"

---

## Security & Ops Notes

- **Data handling:** Inference requests in-flight during the thermal event may have been dropped; no PII is persisted by the inference server. Verify client retry logic to confirm no duplicate processing.
- **Port exposure:** SSH (22) to GPU hosts must be restricted to the ops bastion host only — never expose directly to internet. DCGM metrics (9400) are internal VPC only.
- **Secrets location:** `GPU_HOST_SSH_KEY` in Vault at `secret/infra/gpu-hosts/ssh-key`; `DCGM_API_TOKEN` in K8s secret `dcgm-credentials` in `monitoring` namespace.
- **Audit logging:** All `nvidia-smi` power limit changes and node cordon/drain events logged to CloudWatch Logs group `/infra/gpu-ops`. Retain 90 days.
- **Compliance:** Any hardware incident causing > 15 min of service degradation requires an incident report for SOC 2 evidence collection within 24 hours.

---

## Extension Path

Next operational improvements to consider:
1. **Automated thermal circuit breaker:** Configure DCGM + K8s to automatically cordon a node when GPU temp exceeds 85°C for 2 minutes — eliminating the manual drain step entirely
2. **Predictive temperature alerting:** Add a Grafana warning alert at 75°C before the critical 85°C threshold fires, giving a 5–10 min lead time to pre-emptively drain the node
3. **Datacenter companion playbook:** Create a physical-access runbook for datacenter engineers covering fan replacement, airflow inspection, and CRAC unit checks

---

## Notes (Frugal Lens)

| Dimension | Analysis |
|---|---|
| **Cost impact** | Draining a GPU node during peak inference shifts load to remaining nodes, increasing their power draw — expect 15–20% higher inference cost per request during the incident window. A permanent warm-spare node reduces blast radius but adds ~$2–6/hr baseline cost. Evaluate spot/preemptible GPU nodes for non-critical inference to lower that baseline. |
| **Sovereignty impact** | GPU hardware is datacenter-resident with no cloud vendor dependency at the hardware layer. However, if workloads fail over to a cloud GPU cluster (AWS p4d, GCP A3), inference data crosses into cloud provider infrastructure — verify failover targets comply with your data residency requirements before activating. DCGM is open-source with no SaaS dependency. |
| **Maintainability impact** | Thermal incidents require on-call engineers with both K8s and Linux/NVIDIA driver knowledge — a relatively rare skill combination. Cross-train at least 2 engineers per team on `nvidia-smi`, DCGM, and K8s node management. The manual fan-speed check (Step 7) is a gap — automate with IPMI/BMC polling if your hardware supports it. |

---

## Postmortem Checklist

To be completed within 48 hours of incident resolution:

- [ ] Timeline documented: alert time, acknowledgement time, drain start, temperature stabilisation, service restore
- [ ] Root cause identified and verified (fan failure? power limit misconfiguration? ambient cooling failure? workload spike?)
- [ ] Customer / stakeholder impact quantified: inference requests dropped, latency degradation duration, any SLA breaches
- [ ] Corrective actions assigned with named owners and due dates (e.g., "add 75°C warning alert — Infra Ops — due YYYY-MM-DD")
- [ ] This playbook updated based on lessons learned
- [ ] Retrospective meeting scheduled within 5 business days
- [ ] Metrics reviewed against KPIs/SLOs: service restored within 30 min, all GPUs < 80°C under load, inference error rate < 0.5%
