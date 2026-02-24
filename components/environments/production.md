# Environment Tier: Production

## Purpose
Serve business-critical workflows reliably and safely.

## Required
- Capacity planning
- Security controls and secret management
- Monitoring, alerting, and incident runbooks
- Versioned change management

## Preferred runtime patterns
- API-oriented serving stacks (vLLM / SGLang)
- Reproducible deployment process

## Constraints
- Low tolerance for manual operations
- Strict rollback and recovery targets

## Operational requirement
Each production guide/playbook must include measurable verification and rollback tests.
