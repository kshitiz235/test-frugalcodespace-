# Docker Compose Starters

Minimal starter stacks for quick-start package delivery.

## Files
- `open-webui-ollama.yml` — local chat stack for development/pilot

## Usage
```bash
cd packages/quickstart-v1/deploy/docker-compose
docker compose -f open-webui-ollama.yml up -d
```

## Notes
- These are starter scripts; adapt ports/volumes/security before production use.
- For production-oriented serving, prefer vLLM/SGLang architecture and stricter ops controls.
