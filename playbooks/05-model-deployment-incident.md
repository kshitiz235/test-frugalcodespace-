# Playbook: Model Deployment Incident

> **Trigger Conditions:** Model health check returns non-200 for ≥2 consecutive minutes, inference latency p99 > 2s for ≥5 minutes, error rate > 5% on `/v1/infer` endpoint, on-call engineer manually declares incident  
> **Risk Level:** HIGH  
> **Last Updated:** 2026-03-08  
> **Owner:** Platform SRE

---

## Purpose

Restore a failed or degraded model deployment to a healthy state within 15 minutes, with success defined as all 4 validation gates passing and p99 latency returning below 500ms.

---

## Environment Profile

| Dimension | Value |
|---|---|
| Hardware | GPU nodes (A100 x4), t3.xlarge CPU instances for routing |
| Runtime | Docker 24, Python 3.11, NVIDIA drivers 525, K8s 1.28 |
| Network Mode | VPC-isolated; model endpoint exposed via internal ALB only |
| Risk Level | HIGH |

---

## Preconditions (Hard Checks)

Before starting, verify ALL of the following:

- [ ] Model host is reachable: `curl -sf http://model-host:8080/health`
- [ ] Required ports are available: 8080 (inference), 9090 (metrics), 6379 (cache)
- [ ] Disk space ≥ 20GB on `/var/lib/model-weights`
- [ ] Required credentials present: `MODEL_API_KEY`, `REGISTRY_TOKEN`, `VAULT_TOKEN`
- [ ] K8s namespace `ml-serving` is accessible: `kubectl get ns ml-serving`
- [ ] Previous stable image tag is known and recorded in incident notes

⛔ **Do not proceed if any precondition fails.** Escalate immediately.

---

## 15-Minute Fast Path

> **Goal:** Stabilize the system within 15 minutes of playbook activation.

1. Acknowledge the alert in PagerDuty and post in `#incidents`: "Investigating model deployment incident — [your name] on it"
2. Check pod status: `kubectl get pods -n ml-serving -l app=model-server`
3. Inspect the last 50 log lines of the failing pod: `kubectl logs -n ml-serving <pod-name> --tail=50`
4. Check for OOM or GPU errors: `kubectl describe pod -n ml-serving <pod-name> | grep -A5 Events`
5. If pod is crash-looping, roll back to the previous stable image: `kubectl set image deployment/model-server model-server=<registry>/<image>:<prev-tag> -n ml-serving`
6. If pod is stuck pending, check node GPU availability: `kubectl describe nodes | grep -A5 "Allocatable"`
7. Monitor rollout: `kubectl rollout status deployment/model-server -n ml-serving`
8. Once pods are Running, run the smoke test: `curl -X POST http://model-host:8080/v1/infer -d '{"input": "test"}' -H "Authorization: Bearer $MODEL_API_KEY"`
9. Confirm latency is recovering in Grafana: open `https://grafana.internal/d/model-perf`
10. Post update in `#incidents` with current status and ETA for full resolution

---

## Validation Gates

| Gate | Check | Pass Criterion | Fail Action |
|---|---|---|---|
| **A — Service Up** | `kubectl get pods -n ml-serving` | All pods in `Running` state, restarts < 3 in last 10 min | Restart pod or rollback image |
| **B — System Responds** | `curl http://model-host:8080/health` | HTTP 200 with `{"status":"ok"}` within 2s | Check logs, restart container |
| **C — UI/API Reachable** | Hit ALB endpoint: `curl http://alb-internal/v1/infer` | HTTP 200, no 5xx, response time < 500ms | Check ALB target group health |
| **D — Sample Task Works** | POST `{"input":"ping test"}` to `/v1/infer` | Valid JSON response with `output` field populated | Check model weights, GPU allocation |

---

## Failure Branches (Top 5)

| # | Symptom | Likely Cause | Fix |
|---|---|---|---|
| 1 | Pod CrashLoopBackOff immediately after deploy | Bad image — missing dependency or config error | Roll back: `kubectl rollout undo deployment/model-server -n ml-serving` |
| 2 | Pod stuck in `Pending` indefinitely | No GPU nodes available or node selector mismatch | Scale up GPU node group or fix tolerations: check `kubectl describe pod` for `Insufficient nvidia.com/gpu` |
| 3 | Pod Running but health check returns 503 | Model weights failed to load (corrupt or missing) | `kubectl exec` into pod, check `/var/lib/model-weights/` exists and is non-empty; re-pull weights if needed |
| 4 | p99 latency > 2s with no errors | GPU memory pressure — another workload competing | `kubectl top nodes`, identify noisy neighbour, reschedule or cordon affected node |
| 5 | ALB returns 502 despite healthy pods | K8s service selector mismatch after deploy | Verify `kubectl get endpoints -n ml-serving model-server` shows pod IPs; fix selector label if empty |

---

## Escalate If

| Condition | Escalate To | Channel | SLA |
|---|---|---|---|
| Unresolved after 15 min | Platform SRE On-Call | PagerDuty + `#incidents` | Immediate |
| Service down > 30 min | ML Platform Team Lead | `#incidents` + direct Slack DM | 30 min |
| Customer-facing API impact confirmed | VP Engineering + Customer Success | `#exec-incidents` + phone | 30 min |
| Data loss or model serving wrong outputs | Data Engineering Lead + Security | `#incidents` + `#security-alerts` | Immediate |

---

## Rollback

> **Estimated Restore Time:** 5–8 minutes

1. Stop the failing deployment: `kubectl scale deployment/model-server --replicas=0 -n ml-serving`
2. Restore the previous stable image: `kubectl set image deployment/model-server model-server=<registry>/<image>:<prev-tag> -n ml-serving`
3. Scale back up: `kubectl scale deployment/model-server --replicas=3 -n ml-serving`
4. Verify rollout: `kubectl rollout status deployment/model-server -n ml-serving`
5. Re-run Validation Gates A–D before declaring restored
6. Notify stakeholders in `#incidents`: "Rollback complete — running on `<prev-tag>`, monitoring for 10 min"

---

## Security & Ops Notes

- **Data handling:** Inference requests may contain user PII; do not log request bodies in production. Logs are retained 30 days in CloudWatch.
- **Port exposure:** 8080 is internal-only (VPC). Never expose directly to internet. ALB terminates TLS.
- **Secrets location:** `MODEL_API_KEY` in Vault at `secret/ml-serving/model-api-key`; `REGISTRY_TOKEN` in K8s secret `registry-credentials` in `ml-serving` namespace.
- **Audit logging:** All pod restarts and image changes are logged to CloudTrail and K8s audit log. Retain 90 days for SOC 2 compliance.
- **Compliance:** SOC 2 Type II — any incident lasting >30 min requires formal incident report within 24 hours.

---

## Extension Path

Next operational improvements to consider:
1. **Automated rollback:** Implement Argo Rollouts with a latency-based analysis template to trigger automatic rollback without manual intervention
2. **Pre-deploy smoke tests:** Add a pre-production canary stage that gates promotion on all 4 validation gates passing automatically
3. **Runbook automation:** Wire this playbook to a Slack bot (`/runbook model-deployment`) that pre-fills pod names and opens Grafana links

---

## Notes (Frugal Lens)

| Dimension | Analysis |
|---|---|
| **Cost impact** | GPU nodes idle during rollback = ~$12–40/hr wasted depending on instance type. Faster rollback (< 8 min) minimizes waste. Consider spot instances for non-prod to reduce baseline cost. |
| **Sovereignty impact** | Model weights stored in S3 (AWS) — creates cloud dependency. Consider mirroring to self-hosted MinIO for air-gapped or sovereign deployments. Container registry should be regional to avoid cross-border data transfer. |
| **Maintainability impact** | Playbook assumes familiarity with `kubectl` — ensure all on-call engineers complete K8s basics training. Image tag tracking (knowing `prev-tag`) is a manual step; automate via deployment annotation `kubernetes.io/change-cause`. |

---

## Postmortem Checklist

To be completed within 48 hours of incident resolution:

- [ ] Timeline documented from detection to resolution (include alert time, acknowledgement time, mitigation time)
- [ ] Root cause identified and verified (bad image? config drift? infrastructure failure?)
- [ ] Customer / stakeholder impact quantified (requests failed, users affected, revenue impact if applicable)
- [ ] Corrective actions assigned with named owners and due dates
- [ ] This playbook updated based on lessons learned
- [ ] Retrospective meeting scheduled within 5 business days
- [ ] Metrics reviewed against KPIs/SLOs: p99 < 500ms, error rate < 0.1%, uptime > 99.9%
