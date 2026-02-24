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

## Constraints
- External dependency (network + provider availability)
- Data governance and cost controls are required

## Minimal setup notes
- Runtime requirements: API key + outbound internet
- Typical hardware: any machine with network access
- Basic verification check: successful test completion via simple chat request

## Recommended model class
- Start with efficient instruction models for development and iteration

## References (linked artifacts)
- Environment tier: `components/environments/development.md`
- Snippet(s): `snippets/04-openrouter-quickcheck.md`
- Guide(s): `guides/01-offline-chatgpt-service.md`
