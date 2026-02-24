# Snippet: OpenRouter Quick Check

## Purpose

Verify OpenRouter is available when local inference hardware is unavailable.

## Commands

```bash
export OPENROUTER_API_KEY="<your-key>"
curl https://openrouter.ai/api/v1/chat/completions \
  -H "Authorization: Bearer $OPENROUTER_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "openai/gpt-4o-mini",
    "messages": [{"role": "user", "content": "Return OK"}]
  }'
```

## Verification

- API returns a valid JSON completion
- No auth/rate-limit errors on baseline call

## Linked components

- [OpenRouter](../components/software/openrouter.md)
- [Development](../components/environments/development.md)
