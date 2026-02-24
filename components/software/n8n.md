# Technology Pattern: n8n

## Purpose

Automate cross-tool workflows and integrations with visual node-based orchestration.

## Where it fits

- Development: ✅
- Pilot: ✅
- Production: ✅ (if governance and credentials are managed)

## Core building blocks

- Visual workflow editor with extensive connector library
- Webhook triggers and scheduled execution
- Credential management system
- Error handling and retry logic

## Benefits

- Broad integration ecosystem for connecting services
- Self-hostable for data sovereignty

## Risks / Constraints

- Connector sprawl can increase maintenance cost
- Secret management must be handled carefully
- Complex workflows can become hard to debug

## Minimal implementation path

1. Deploy n8n (Docker or npm)
2. Configure credentials for target services
3. Build first automation workflow with error handling

## Verification

- Trigger workflow and confirm end-to-end execution
- Validate credential isolation and secret handling

## Linked artifacts

- Stack: [Ollama](ollama.md)
- Guide: [Offline ChatGPT Service](../../guides/01-offline-chatgpt-service.md)
