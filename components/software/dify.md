# Technology Pattern: Dify

## Purpose

Build and orchestrate LLM workflows with node-based visual composition.

## Where it fits

- Development: ✅
- Pilot: ✅
- Production: ✅ (with proper ops controls)

## Core building blocks

- Visual workflow editor (node-based)
- LLM connectors (local or API-based models)
- Variable contracts and validation nodes
- Dataset and knowledge base integration

## Benefits

- Low-code workflow creation for non-developers
- Quick prototyping and iteration of LLM-powered pipelines

## Risks / Constraints

- Prompt/node quality determines output reliability
- Requires clear variable contracts and validation checks
- Self-hosted deployment adds infrastructure ops burden

## Minimal implementation path

1. Deploy Dify (Docker or cloud)
2. Connect model runtime (e.g., Ollama or API provider)
3. Build first workflow with validation gates

## Verification

- Run workflow end-to-end with test inputs
- Validate output quality and error handling

## Linked artifacts

- Stack: [Ollama](ollama.md)
- Playbook: [Dify Workflow Bootstrap](../../playbooks/02-dify-workflow-bootstrap.md)
