---
name: gen-technology-pattern
description: Generate technology pattern documentation for architectural patterns (RAG, MCP, agentic frameworks) using the technology-pattern-template.
---

# gen-technology-pattern

## Preferred input

- Pattern name (e.g., RAG, MCP, Agentic Frameworks)
- Purpose and role in the stack
- Core building blocks and dependencies
- Target environment tiers (Development / Pilot / Production)
- Optional implementation notes or constraints

## Workflow

1. Parse pattern identity and purpose from input.
2. Determine environment fit (Development / Pilot / Production).
3. Fill `templates/technology-pattern-template.md`.
4. Add minimal implementation path and verification steps.
5. Link to related artifacts (stacks, snippets, guides, playbooks).

## Output

- Write to `components/software/[pattern-name].md`
- Must be complete enough for a contributor to understand the pattern's role and constraints.

## Hard rules

- No placeholders (`TBD`, `...`).
- Must include environment fit ratings.
- Must include benefits and risks/constraints.
- Must include minimal implementation path.
- Must include verification steps and linked artifacts.
