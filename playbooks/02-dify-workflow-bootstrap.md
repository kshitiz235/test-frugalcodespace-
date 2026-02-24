# Playbook: Dify Workflow Bootstrap (Quick-Start style)

## Purpose
Create a working Dify workflow fast using structured inputs, extraction, generation, and validation.

## Environment Profile
- **Hardware:** Any host capable of running Dify (local/cloud)
- **Runtime:** Dify app/workflow runtime
- **Network mode:** internet-enabled (or controlled local deployment)
- **Risk level:** Low–Medium

## Preconditions (hard checks)
- [ ] Dify workspace available
- [ ] LLM provider configured
- [ ] Required file/image inputs enabled if needed
- [ ] Basic prompt guardrails defined

## 15-Minute Fast Path
1. Create new blank workflow.
2. Add User Input node with required variables.
3. Add Parameter Extractor + generator node.
4. Publish draft and test with 3 sample inputs.

## Validation Gates
- **Gate A (Workflow compiles):** no node validation errors
- **Gate B (Extractor quality):** structured output matches expected format
- **Gate C (Generation quality):** output follows format/tone requirements
- **Gate D (Edge case pass):** empty/ambiguous input handled gracefully

## Failure Branches (Top 5)
- **Symptom:** Extractor outputs wrong schema → **Likely cause:** vague instruction → **Fix:** tighten extraction rules + examples
- **Symptom:** Inconsistent outputs → **Likely cause:** weak prompt constraints → **Fix:** add explicit output contract
- **Symptom:** Hallucinated details → **Likely cause:** missing grounding → **Fix:** add retrieval/context guardrails
- **Symptom:** Workflow timeout → **Likely cause:** heavy nodes/long context → **Fix:** trim context and split steps
- **Symptom:** Multilingual drift → **Likely cause:** language setting not enforced → **Fix:** force language variable in system prompt

## Escalate If
- Persistent model/provider failures across retries → Platform owner
- Sensitive data policy concerns → Security/compliance owner

## Rollback
- Revert to previous published version.
- Disable failing nodes and republish minimal viable flow.

## Security & Ops Notes
- Data handling: avoid uploading sensitive docs in early testing.
- Port exposure: N/A for hosted; for self-hosted restrict admin access.
- Secrets location: provider keys in secure settings, not prompts.

## Extension Path (next 1-2 steps)
- Add evaluation dataset for regression testing.
- Add platform-specific output branches and quality scoring node.

## Notes (Frugal Lens)
- **Cost impact:** low for prototype; monitor token burn as flows scale.
- **Sovereignty impact:** depends on deployment and provider configuration.
- **Maintainability impact:** good if node contracts and variable naming stay strict.
