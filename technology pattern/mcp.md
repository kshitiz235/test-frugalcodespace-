# Technology Pattern: MCP (Model Context Protocol)

## Purpose
Provides a standardized JSON-RPC protocol layer that decouples LLMs from the implementation details of external tools and APIs, allowing any compliant agent or framework to discover and invoke capabilities without bespoke integration code.

## Where it fits

| Tier | Fit |
|---|---|
| Development | ✅ |
| Pilot | ✅ |
| Production | ⚠️ Requires transport hardening (auth tokens, TLS), rate limiting on MCP servers, and observability instrumentation before serving live traffic |

## Core building blocks

- **MCP Server** — a lightweight process that exposes tools, resources, and prompts over JSON-RPC 2.0; one server per capability domain (e.g., `mcp-server-filesystem`, `mcp-server-postgres`, custom API wrappers)
- **MCP Client** — embedded in the host application or agent framework; discovers available tools via `tools/list` and invokes them via `tools/call`
- **Tool Schema Registry** — JSON Schema definitions (`inputSchema`) declared by each MCP server that the LLM uses to understand what each tool accepts and returns
- **Context Adapter** — maps raw tool results back into LLM-consumable `tool_result` message blocks, preserving type and error structure
- **Transport Layer** — `stdio` for local/dev processes; HTTP+SSE for networked or multi-tenant deployments
- **Agent Framework** (e.g., Claude API tool use, LangGraph, Autogen) — the orchestration layer that decides when to call tools and how to sequence multi-step interactions

## Benefits

- Eliminates N×M integration sprawl — each tool is written once as an MCP server and consumed by any MCP-compatible client or LLM host
- Tool schemas are introspectable at runtime, enabling the LLM to self-adapt to available capabilities without prompt hard-coding
- Stdio transport runs entirely in-process during development with zero network infrastructure requirements
- Separates capability authoring (MCP server authors) from orchestration logic (agent framework authors), enabling parallel team development

## Risks / Constraints

- MCP server credentials and API keys must be managed and rotated independently — there is no built-in secret manager; exposure in environment variables is a common misconfiguration in containerized deployments
- `stdio` transport is not suitable for Production: it spawns a subprocess per session, cannot be load-balanced, and has no authentication surface — switching to HTTP+SSE requires non-trivial transport reconfiguration
- Tool result size is unbounded by default; a poorly scoped tool (e.g., returning an entire database dump) will silently consume context window budget and degrade response quality
- Schema drift between MCP server versions and LLM prompt assumptions causes silent tool-call failures — no built-in versioning or backward-compatibility enforcement in the protocol

## Minimal implementation path

1. Install the MCP SDK for your language: `npm install @modelcontextprotocol/sdk` (Node) or `pip install mcp --break-system-packages` (Python), then scaffold a server with one tool using `server.tool("tool-name", schema, handler)`
2. Register the server in your host config (e.g., `claude_desktop_config.json` or your agent's MCP client init) pointing to the server entry point: `{"command": "node", "args": ["dist/server.js"]}`
3. Verify tool discovery: start the host and call `tools/list` — confirm your tool appears with the correct `inputSchema` before wiring any LLM calls
4. Wire the MCP client into your agent framework's tool execution loop: pass `tools/list` output as the `tools` array to the LLM API, and route `tool_use` blocks back through `tools/call` on the MCP client
5. For Pilot/Production, replace `stdio` transport with HTTP+SSE: configure the server to listen on a port (`MCP_PORT=8080`), add bearer token validation middleware, and update the client transport config to `{"type": "sse", "url": "https://<host>/sse", "headers": {"Authorization": "Bearer $MCP_TOKEN"}}`
6. Add a context adapter to truncate or summarize oversized tool results before returning them to the LLM — enforce a `MAX_TOOL_RESULT_CHARS` limit (recommended: 8000) to prevent context bleed

## Verification

- [ ] Run `tools/list` against your MCP server and confirm all expected tools are present with complete `inputSchema` definitions — any tool missing its schema will be invisible to the LLM
- [ ] Trigger a tool call end-to-end through the agent framework and inspect the raw `tool_result` message block in `DEBUG` logs to confirm the result payload is correctly shaped and within size limits
- [ ] Simulate a credential rotation by updating the API key in the server's environment and restarting — confirm the server reconnects cleanly and the client resumes tool calls without a full application restart
- [ ] In a Pilot/Production deployment, send a request with a missing or invalid bearer token and confirm the MCP server returns `401` before any tool handler executes

## Linked artifacts

- Stack: `components/software/mcp.md`
- Snippet: `snippets/mcp-example.md`
- Guide: `guides/mcp-setup.md`
- Playbook: `playbooks/mcp-ops.md`
