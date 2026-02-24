# Inference Stack: OpenRouter

## Best fit by environment

- Development: ✅
- Pilot: ✅
- Production: ✅ (with provider governance)

## Primary role

Cloud-hosted fallback/alternative inference when local hardware is unavailable.

## Strengths

- Fast start without local GPU constraints
- Access to multiple model providers through one API surface
- Useful as fallback when local capacity is exceeded

## Constraints

- External dependency (network + provider availability)
- Data governance and cost controls are required
- Not sovereignty-friendly (data leaves local infrastructure)

## Minimal setup notes

- Runtime requirements: API key + outbound internet
- Typical hardware: any machine with network access
- Basic verification command: `curl https://openrouter.ai/api/v1/chat/completions -H "Authorization: Bearer $API_KEY" -d '{"model":"...","messages":[{"role":"user","content":"hello"}]}'`

## Recommended model class

- Start with efficient instruction models for development and iteration

## References (linked artifacts)

- Environment tier: [Development](../environments/development.md), [Pilot](../environments/pilot.md)
- Snippet(s): [OpenRouter Quickcheck](../../snippets/04-openrouter-quickcheck.md)
- Guide(s): [Offline ChatGPT Service](../../guides/01-offline-chatgpt-service.md)
