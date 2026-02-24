---
name: gen-guide
description: Generate implementation guides from components + snippets using the guide template. Use for deployment/tutorial documentation.
---

# gen-guide

## Input
- objective
- audience
- required components
- snippets to include

## Output
- Write to `guides/[NN]-[topic].md`
- Must follow `templates/guide-template.md`

## Hard rules
- Must include verification and rollback
- Must include Frugal Lens
- No raw duplicated spec text if component exists
