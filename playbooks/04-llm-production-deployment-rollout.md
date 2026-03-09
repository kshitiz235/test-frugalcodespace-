# Playbook: LLM Production Model Deployment Rollout

> **Trigger Conditions:** Model version receives final sign-off in the model registry (status set to `approved`), CI/CD pipeline promotion gate passes all pre-production evaluations, MLOps lead manually triggers deployment via deployment tool, scheduled maintenance window opens for a pre-planned model swap  
> **Risk Level:** HIGH  
> **Last Updated:** 2026-03-08  
> **Owner:** MLOps Team

---

## Purpose

Deploy an approved LLM model version to production using a zero-downtime canary rollout strategy, with success defined as the new model serving 100% of traffic, all validation gates passing, and no error rate increase above baseline within the deployment window.

---

## Environment Profile

| Dimension | Value |
|---|---|
| Hardware | GPU nodes (NVIDIA A100 / H100) for inference; CPU nodes for routing and orchestration |
| Runtime | Docker 24, K8s 1.28, Helm 3.x, model served via Ollama or vLLM; Python 3.11 for eval scripts |
| Network Mode | VPC-isolated; inference endpoint via internal ALB; canary split managed by Istio or NGINX ingress |
| Risk Level | HIGH |

---

## Preconditions (Hard Checks)

Before starting the rollout, verify ALL of the following:

- [ ] Model version is marked `approved` in the model registry: `mlops registry status <model-name>:<version>`
- [ ] Pre-production evaluation report is attached to the deployment ticket (accuracy, latency benchmarks, safety evals)
- [ ] Required ports available: 8080 (inference API), 9090 (metrics), 6443 (K8s API)
- [ ] Disk space ≥ 50GB on model storage path for new model weights: `df -h /var/lib/model-weights`
- [ ] Required credentials present: `REGISTRY_TOKEN`, `K8S_KUBECONFIG`, `MODEL_SIGNING_KEY`, `MLFLOW_TRACKING_URI`
- [ ] Previous stable model version tag is recorded in deployment ticket (needed for rollback)
- [ ] On-call engineers from both MLOps and AI Platform are available and acknowledged
- [ ] Deployment window is confirmed: low-traffic period, no other infra changes in flight

⛔ **Do not proceed if any precondition fails.** Escalate to MLOps Team Lead immediately.

---

## 15-Minute Fast Path

> **Goal:** Complete canary deployment and begin traffic shifting within 15 minutes of starting.

1. Post in `#deployments`: "Starting LLM rollout — model `<name>:<version>` — [your name] deploying — estimated completion 30 min"
2. Pull and verify the new model image from the registry: `docker pull <registry>/<model-image>:<version> && docker inspect <registry>/<model-image>:<version> | grep -i digest`
3. Verify model weight integrity using the signing key: `mlops verify --model <name> --version <version> --key $MODEL_SIGNING_KEY`
4. Deploy the new model version as a canary (5% traffic): `helm upgrade <release-name> ./charts/llm-serving --set model.version=<version> --set canary.weight=5 -n ml-serving`
5. Monitor canary pod startup: `kubectl rollout status deployment/<release-name>-canary -n ml-serving`
6. Watch error rate on canary for 3 minutes: open Grafana dashboard `https://grafana.internal/d/llm-canary` — error rate must stay below 1%
7. If canary is healthy, shift traffic to 50%: `helm upgrade <release-name> ./charts/llm-serving --set canary.weight=50 -n ml-serving`
8. Monitor for 3 minutes at 50% traffic — confirm latency p95 stays under 3s and error rate below 0.5%
9. Promote to 100% traffic: `helm upgrade <release-name> ./charts/llm-serving --set canary.weight=100 -n ml-serving`
10. Decommission the old model pods: `kubectl delete deployment/<release-name>-stable -n ml-serving`
11. Run full validation gates (A–D) against the new model
12. Post in `#deployments`: "LLM rollout complete — `<name>:<version>` at 100% traffic — all gates passing"

---

## Validation Gates

| Gate | Check | Pass Criterion | Fail Action |
|---|---|---|---|
| **A — Service Up** | `kubectl get pods -n ml-serving -l model-version=<version>` | All pods in `Running` state, 0 restarts in last 10 min, replica count matches spec | Halt traffic shift immediately; investigate pod logs: `kubectl logs -n ml-serving <pod> --tail=50` |
| **B — System Responds** | `curl -sf http://alb-internal/v1/health` | HTTP 200 with `{"status":"ok","model":"<name>:<version>"}` within 2s | Verify model loaded correctly; check `kubectl describe pod` for OOM or image pull errors |
| **C — UI/API Reachable** | Send test request through ALB: `curl -X POST http://alb-internal/v1/generate -d '{"prompt":"hello","max_tokens":10}'` | HTTP 200, JSON response with `output` field, round-trip < 3s | Check ALB target group registration; verify new pods are registered as healthy targets |
| **D — Sample Task Works** | Run the standard eval script: `python scripts/smoke_eval.py --model <name>:<version> --suite production` | All 10 smoke eval assertions pass, average response quality score ≥ 0.85, p95 latency < 3s | Halt rollout, do not promote to 100%; escalate to AI Platform Team Lead for model quality review |

---

## Failure Branches (Top 5)

| # | Symptom | Likely Cause | Fix |
|---|---|---|---|
| 1 | Canary pods crash immediately after deploy (CrashLoopBackOff) | Incompatible model format, missing dependency, or wrong image tag | Check logs: `kubectl logs -n ml-serving <canary-pod> --previous`; roll back canary: `helm rollback <release-name> -n ml-serving`; verify image tag matches registry |
| 2 | Canary error rate spikes above 1% during traffic shift | Model regression — new version producing malformed outputs or inference errors | Immediately shift traffic back to 0% on canary: `helm upgrade <release-name> ./charts/llm-serving --set canary.weight=0 -n ml-serving`; escalate to AI Platform Team for model quality investigation |
| 3 | Latency p95 exceeds 3s after promotion to 50% or 100% | New model is larger or less optimised than previous version; insufficient GPU allocation | Check GPU utilisation: `nvidia-smi`; verify model quantisation matches deployment spec; scale up replicas: `kubectl scale deployment/<release-name> --replicas=<n> -n ml-serving` |
| 4 | Model weight verification fails (`mlops verify` returns non-zero) | Corrupt download, tampered weights, or wrong signing key used | Do not proceed with deployment; re-pull weights from the registry: `mlops pull --model <name> --version <version> --force`; if re-verification fails, escalate to MLOps Team Lead as a potential supply chain issue |
| 5 | Old model pods fail to terminate after 100% traffic shift | Graceful shutdown timeout — existing long-running inference requests blocking pod deletion | Increase termination grace period: `kubectl patch deployment/<release-name>-stable -p '{"spec":{"template":{"spec":{"terminationGracePeriodSeconds":120}}}}'`; if still stuck after 2 min, force delete: `kubectl delete pod <pod> --grace-period=0 -n ml-serving` |

---

## Escalate If

| Condition | Escalate To | Channel | SLA |
|---|---|---|---|
| Canary error rate > 1% at any traffic level | MLOps On-Call | PagerDuty + `#deployments` | Immediate — halt rollout |
| Gate D (smoke eval) fails at any stage | AI Platform Team Lead | `#deployments` + direct Slack DM | Immediate — halt rollout |
| Rollout not complete within 30 min of start | MLOps Team Lead | `#deployments` + direct Slack DM | 30 min |
| Model weight verification fails | MLOps Team Lead + Security Team | `#deployments` + `#security-alerts` | Immediate — do not deploy |
| Production error rate rises above baseline after 100% promotion | AI Platform On-Call + MLOps Team Lead | PagerDuty + `#incidents` | Immediate — initiate rollback |
| Multiple deployment failures across model versions | VP AI Platform + MLOps Team Lead | `#exec-deployments` + phone | Immediate |

---

## Rollback

> **Estimated Restore Time:** 8–12 minutes

1. Immediately halt all traffic to the new model: `helm upgrade <release-name> ./charts/llm-serving --set canary.weight=0 -n ml-serving`
2. Redeploy the previous stable model version: `helm upgrade <release-name> ./charts/llm-serving --set model.version=<prev-version> --set canary.weight=100 -n ml-serving`
3. Monitor rollback pod startup: `kubectl rollout status deployment/<release-name> -n ml-serving`
4. Verify the previous version is serving traffic: `curl http://alb-internal/v1/health` — confirm `"model":"<name>:<prev-version>"` in response
5. Re-run Validation Gates A–D against the restored previous version before declaring service stable
6. Mark the failed version as `rejected` in the model registry: `mlops registry tag <model-name>:<version> --status rejected --reason "production rollback"`
7. Notify stakeholders in `#deployments`: "Rollback complete — `<name>:<prev-version>` restored at 100% traffic — incident ticket opened"

---

## Security & Ops Notes

- **Data handling:** Prompts and completions processed during the deployment window must not be logged to persistent storage unless required by your data policy. Canary traffic may contain live user data — do not use production canary as a debugging tool. Retain deployment logs for 90 days for audit purposes.
- **Port exposure:** Inference API (8080) is internal ALB only — never exposed directly to the internet. K8s API (6443) access is restricted to the ops bastion and CI/CD service account. Registry access (port 443) is outbound only from the cluster.
- **Secrets location:** `REGISTRY_TOKEN` in Vault at `secret/mlops/registry-token`; `MODEL_SIGNING_KEY` in Vault at `secret/mlops/model-signing-key`; `K8S_KUBECONFIG` provisioned via CI/CD service account with least-privilege RBAC — never stored in plaintext.
- **Audit logging:** All Helm deployments, `kubectl` commands, and model registry status changes are logged to CloudTrail and the K8s audit log. Log the full deployment run to `/var/log/deployments/<name>-<version>-<date>.log` for postmortem use. Retain 1 year for SOC 2 compliance.
- **Compliance:** Every production model deployment must have a linked deployment ticket with the pre-production evaluation report attached before proceeding. Model weight signing (`mlops verify`) is mandatory — unsigned models must never reach production. For regulated environments (HIPAA, GDPR), confirm the new model version has completed a privacy impact assessment before rollout.

---

## Extension Path

Next operational improvements to consider:
1. **Automated canary promotion:** Integrate Argo Rollouts with a Prometheus-backed analysis template that auto-promotes the canary from 5% → 50% → 100% only when error rate < 0.5% and p95 latency < 3s — removing the manual traffic-shifting steps entirely
2. **Pre-deploy eval gate in CI/CD:** Add the `smoke_eval.py` suite as a mandatory CI/CD step that blocks promotion to production if Gate D thresholds are not met — catching regressions before the deployment playbook is ever triggered
3. **Model registry integration:** Connect the deployment pipeline to auto-populate the deployment ticket with the evaluation report, previous version tag, and approval chain — reducing the manual precondition verification burden on the deploying engineer

---

## Notes (Frugal Lens)

| Dimension | Analysis |
|---|---|
| **Cost impact** | Running a canary alongside the stable version temporarily doubles GPU node utilisation during the traffic-shift window (typically 10–20 min), adding ~$5–20 in compute cost per deployment depending on model size. This is an acceptable cost for zero-downtime assurance. Automated promotion (see Extension Path) shortens the dual-running window and reduces this overhead. Avoid deploying larger models without first benchmarking token throughput — a 2x model size increase can require 4x GPU allocation due to KV-cache scaling. |
| **Sovereignty impact** | Model weights must be sourced from your internal model registry — never pulled directly from HuggingFace or external registries in production. The `mlops verify` signing step enforces this by rejecting unsigned weights. Deployment tooling (Helm, Argo) is open-source with no SaaS dependency. If using a cloud-hosted container registry (ECR, GCR, ACR), ensure registry access does not create a cross-border data transfer for model weights in regulated environments. |
| **Maintainability impact** | This playbook requires engineers familiar with Helm, K8s, and the internal `mlops` CLI — document the `mlops` CLI reference at `docs/mlops-cli.md` if not already done. The canary weight management via Helm flags is fragile if multiple engineers deploy simultaneously; consider adding a deployment lock mechanism (e.g., a K8s ConfigMap mutex) to prevent concurrent rollouts. Run a dry-run of this playbook every quarter with the full MLOps + AI Platform rotation to keep the team sharp on the procedure. |

---

## Postmortem Checklist

> Complete within 48 hours for any deployment that triggered a rollback, escalation, or SLO breach. For clean deployments, file a brief deployment summary instead.

- [ ] Timeline documented: approval time, deploy start, canary promotion steps, full-traffic time, any rollback events
- [ ] Root cause identified for any failure: model regression? infrastructure issue? process gap? signing failure?
- [ ] Customer / stakeholder impact quantified: requests affected during any error spike, latency SLO adherence, any visible degradation
- [ ] Corrective actions assigned with named owners and due dates (e.g., "add automated canary gate — MLOps — due YYYY-MM-DD")
- [ ] Model registry updated: failed version tagged `rejected`, successful version tagged `production` with deployment timestamp
- [ ] This playbook updated based on lessons learned
- [ ] Retrospective meeting scheduled within 5 business days for any rollback event
- [ ] Metrics reviewed against KPIs/SLOs: zero downtime confirmed (0 dropped requests during cutover), all 4 validation gates passed, error rate stayed below 0.5% throughout, p95 latency < 3s post-deployment
