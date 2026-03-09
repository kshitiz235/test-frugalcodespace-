# Technology Pattern: Agentic Frameworks

## Purpose
Provides the orchestration layer that enables LLMs to autonomously decompose multi-step goals into tool calls, memory retrievals, and branching decision paths — coordinating execution across multiple turns without per-step human instruction.

## Where it fits

| Tier | Fit |
|---|---|
| Development | ⚠️ Suitable for local prototyping with mocked tools and short task horizons; non-deterministic loop behaviour makes local debugging expensive without structured trace logging |
| Pilot | ✅ |
| Production | ⚠️ Requires human-in-the-loop checkpoints for high-risk actions, hard loop iteration limits, full LLMOps observability (traces, token cost, latency), and rollback procedures for failed multi-step workflows |

## Core building blocks

- **Agent Orchestrator** (e.g., LangGraph, CrewAI, AutoGen, custom ReAct loop) — drives the plan-act-observe cycle, manages agent state, and determines when a task is complete or requires escalation
- **Tool Registry** — the set of callable functions or MCP-connected servers available to the agent; each tool has a name, description, and typed input schema used by the LLM for selection
- **Short-term Memory / Scratchpad** — the in-context working state for the current task: prior tool results, intermediate reasoning, and accumulated observations passed forward in the conversation
- **Long-term Memory Store** (e.g., vector store, key-value cache) — persists facts, user preferences, or prior task outcomes across sessions; retrieved at task start to seed agent context
- **Planner** — either a dedicated LLM call that produces a structured task plan (e.g., chain-of-thought or ReAct `Thought:` step) or an implicit reasoning pass embedded in the main agent turn
- **Guardrail Layer** — input/output validators, loop-count limits, cost caps, and action-confirmation hooks that constrain agent autonomy and prevent runaway or harmful execution

## Benefits

- Enables complex, multi-step workflows that cannot be expressed as a single LLM prompt — tasks spanning search, computation, file I/O, and API calls execute as a coherent unit
- Agent reasoning is auditable: structured trace logs capture every tool call, its inputs, its outputs, and the LLM's next-step decision, making failure diagnosis tractable
- Tool and memory components are composable — the same orchestrator can front different tool registries for different task domains without rewriting agent logic
- Reduces prompt engineering surface area for complex tasks: the planner handles task decomposition, so callers only need to express the goal, not the execution sequence

## Risks / Constraints

- Agents in open-ended loops can exceed token budgets and cost ceilings without explicit iteration and cost caps — a task that stalls on a failing tool call will re-invoke indefinitely unless a `max_iterations` limit is enforced at the orchestrator level
- Non-determinism compounds across turns: a slightly off plan in step 1 can result in a completely wrong tool selection by step 4, with no signal to the caller until final output is wrong — requires mid-loop self-evaluation or human checkpoint steps for high-stakes workflows
- Long-term memory retrieval quality directly bounds agent reliability: stale, low-precision, or missing memories cause the agent to repeat work, contradict prior context, or hallucinate past decisions
- Tool side effects are not automatically reversible — agents that write to databases, send messages, or trigger external APIs during a failed run require explicit compensation logic or idempotency guarantees on every write-path tool

## Minimal implementation path

1. Choose an orchestrator and install it: `pip install langgraph` (or `autogen`, `crewai`) — scaffold a minimal `StateGraph` with a single `agent` node that calls your LLM and a `tools` node that dispatches tool calls
2. Define your tool registry as a list of Python functions decorated with `@tool` (LangGraph) or equivalent; each function must have a docstring and typed signature — this becomes the schema the LLM uses for tool selection
3. Bind the tool registry to your LLM call: `llm.bind_tools(tools)` and wire the output into a conditional edge that routes `tool_use` responses to the `tools` node and `end` responses to `END`
4. Add a short-term memory pass: carry `{"messages": state["messages"], "scratchpad": state["scratchpad"]}` forward on every graph node so the agent accumulates observations without losing prior tool results
5. Enforce a hard loop limit in the graph state: increment a `steps` counter on each cycle and route to a `fallback` node that returns a structured error if `steps > MAX_STEPS` (start with 10; tune per task type)
6. Instrument the agent with LangSmith, Langfuse, or equivalent: set `LANGCHAIN_TRACING_V2=true` and `LANGCHAIN_API_KEY` in `.env` — every run should emit a trace capturing each node, LLM input/output, tool name, and latency before the pattern is considered production-ready

## Verification

- [ ] Run a multi-step task that requires at least two sequential tool calls; inspect the trace and confirm each tool call's inputs and outputs appear as distinct steps with the correct values — no tool should be called with hallucinated parameters
- [ ] Deliberately trigger the loop limit by giving the agent an unsatisfiable goal; confirm the orchestrator exits via the `fallback` node and returns a structured error rather than running indefinitely or throwing an unhandled exception
- [ ] Submit a task whose answer depends on a fact stored in long-term memory from a prior session; confirm the retrieved memory appears in the agent's scratchpad at turn 1 and is referenced in the final response
- [ ] Check the LLMOps dashboard (LangSmith / Langfuse) after three test runs and confirm traces are present with token counts, per-node latency, and tool call counts — if traces are missing, the observability config is not active and the pattern is not production-ready

## Linked artifacts

- Stack: `components/software/agentic-frameworks.md`
- Snippet: `snippets/agentic-frameworks-example.md`
- Guide: `guides/agentic-frameworks-setup.md`
- Playbook: `playbooks/agentic-frameworks-ops.md`
