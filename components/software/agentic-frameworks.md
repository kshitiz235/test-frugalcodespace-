# Technology Pattern: Agentic Frameworks

## Purpose

Coordinate multi-step reasoning and tool execution for complex AI workflows.

## Where it fits

- Development: ✅
- Pilot: ✅
- Production: ⚠️ (requires strict verification and guardrails)

## Core building blocks

- Agent runtime (e.g., Claude Code, OpenCode, LangGraph)
- Tool registry and permission controls
- Human-in-the-loop review gates
- Logging and audit trail

## Benefits

- Accelerates draft generation and multi-step workflows
- Enables autonomous exploration within defined boundaries

## Risks / Constraints

- Draft quality can look good but still be wrong without verification
- Must enforce human review before operational adoption
- Agent drift can occur on longer multi-step chains

## Minimal implementation path

1. Select agent runtime and define tool scope
2. Configure human review gates for critical outputs
3. Test with representative tasks and validate outputs

## Verification

- Run agent on known test cases and compare to expected results
- Confirm human review gates trigger correctly

## Linked artifacts

- Stack: [Ollama](ollama.md), [vLLM](vllm.md)
- Guide: [Offline ChatGPT Service](../../guides/01-offline-chatgpt-service.md)
