---
name: gen-technology-pattern
description: Generate structured technology pattern documentation for architectural patterns used in AI systems (e.g., RAG, MCP, Agentic Frameworks, vector stores, embedding pipelines, orchestration layers). Use this skill whenever a user asks to document, define, or write up a technology pattern, architectural component, or AI system building block — even if they just say "document how X works in our stack" or "write a pattern for Y". Always trigger for requests involving pattern documentation, architecture docs, or contributor-facing component references.
---

# gen-technology-pattern

Generates standardized technology pattern documentation for architectural patterns used in AI systems. Each output is a contributor-ready reference that captures purpose, environment fit, building blocks, risks, and a minimal implementation path.

---

## Inputs

Collect the following before generating. If any are missing, infer from context or ask:

| Input | Required | Notes |
|---|---|---|
| Pattern name | ✅ | e.g. RAG, MCP, Agentic Frameworks |
| Purpose / role in stack | ✅ | One-sentence why-it-exists |
| Core building blocks | ✅ | 3–6 components or dependencies |
| Environment fit | ✅ | Dev / Pilot / Production ratings |
| Implementation notes or constraints | Optional | Any known gotchas, infra requirements |

---

## Workflow

Follow these steps in order. Do not skip any.

### 1. Parse pattern identity
- Extract the pattern name and write a single, precise purpose sentence.
- Purpose must answer: *why does this pattern exist in the stack?*

### 2. Determine environment fit
Rate each tier using exactly these symbols — no other values allowed:

| Symbol | Meaning |
|---|---|
| ✅ | Suitable / recommended |
| ⚠️ | Suitable with caveats — add a one-line note |
| ❌ | Not suitable for this tier |

Ratings must reflect operational reality (e.g., a stateful orchestration layer is ⚠️ in Dev if it requires cloud infra).

### 3. Identify core building blocks
List 3–6 concrete components. These should be actionable (tools, services, libraries, protocols) — not abstract concepts.

### 4. Write benefits and risks/constraints
- **Benefits**: 2–4 items. Focus on what the pattern enables architecturally.
- **Risks / Constraints**: 2–4 items. Be specific — latency, cost, complexity, failure modes. No vague warnings.

### 5. Write the minimal implementation path
- 3–6 numbered steps.
- Each step should be a concrete action, not a category.
- Steps must form a working end-to-end path, not a checklist of concerns.
- Example: "Deploy a vector store (e.g., Qdrant or pgvector) and configure the connection string in `.env`" — not "Set up storage."

### 6. Write verification steps
- 2–4 checks that confirm the pattern is functioning correctly.
- Each check should be observable/testable (a command, a log output, a response shape).

### 7. Link related artifacts
Always include all four artifact types. Derive paths from the pattern name using the conventions below. Do not write "TBD" — if the artifact doesn't exist yet, write the path it *should* have when created.

```
Stack:    components/software/<pattern-slug>.md
Snippet:  snippets/<pattern-slug>-example.md
Guide:    guides/<pattern-slug>-setup.md
Playbook: playbooks/<pattern-slug>-ops.md
```

### 8. Write the output file
Output path: `components/software/<pattern-slug>.md`

Where `<pattern-slug>` is the lowercased, hyphenated pattern name (e.g., `rag`, `mcp`, `agentic-frameworks`).

---

## Output Template

Fill every field. No placeholders. No "TBD". No skipped sections.

```markdown
# Technology Pattern: [Name]

## Purpose
[One sentence on why this technology exists in the stack.]

## Where it fits

| Tier | Fit |
|---|---|
| Development | [✅ / ⚠️ note / ❌] |
| Pilot | [✅ / ⚠️ note / ❌] |
| Production | [✅ / ⚠️ note / ❌] |

## Core building blocks
- [Block 1 — concrete tool, service, or library]
- [Block 2]
- [Block 3]

## Benefits
- [Benefit 1]
- [Benefit 2]

## Risks / Constraints
- [Risk 1 — specific, not generic]
- [Risk 2]

## Minimal implementation path
1. [Step 1 — concrete action]
2. [Step 2]
3. [Step 3]

## Verification
- [ ] [Check 1 — observable/testable]
- [ ] [Check 2]

## Linked artifacts
- Stack: `components/software/<pattern-slug>.md`
- Snippet: `snippets/<pattern-slug>-example.md`
- Guide: `guides/<pattern-slug>-setup.md`
- Playbook: `playbooks/<pattern-slug>-ops.md`
```

---

## Hard rules

These are non-negotiable. If you cannot satisfy a rule, state why — do not silently omit the section.

1. **No placeholders.** Every field must have real content. "TBD", "N/A", "Coming soon", or blank fields are failures.
2. **Environment fit is mandatory.** All three tiers (Development, Pilot, Production) must be rated.
3. **Benefits AND risks are mandatory.** Neither section may be omitted or merged.
4. **Minimal implementation path must be actionable.** Steps must describe concrete actions, not categories or areas of concern.
5. **Verification checks must be observable.** Each check must describe something a contributor can actually confirm.
6. **Linked artifacts must include all four types.** Stack, Snippet, Guide, and Playbook — all four, with real paths.
7. **Output must be written to the correct path.** `components/software/<pattern-slug>.md`

---

## Examples of good vs. weak content

### Implementation steps
| ❌ Weak | ✅ Strong |
|---|---|
| "Set up a vector database" | "Deploy Qdrant locally via Docker (`docker run -p 6333:6333 qdrant/qdrant`) and set `VECTOR_STORE_URL=http://localhost:6333` in `.env`" |
| "Configure the LLM" | "Wire the retrieval context into the prompt template as `{context}` before the user query" |

### Verification checks
| ❌ Weak | ✅ Strong |
|---|---|
| "Check that it works" | "Run a test query and confirm the response references content from the retrieved chunks (visible in `DEBUG` logs)" |
| "Verify the connection" | "Call `GET /collections` on the vector store and confirm your index appears in the response" |

### Risks
| ❌ Weak | ✅ Strong |
|---|---|
| "Can be complex" | "Retrieval quality degrades significantly if chunk size is mismatched to query length — requires tuning per corpus" |
| "Security concerns" | "MCP server credentials must be rotated separately from application secrets; no built-in secret management" |
