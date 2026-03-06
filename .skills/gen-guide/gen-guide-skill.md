---
name: gen-guide
description: Generate structured implementation guides and deployment tutorials using the internal documentation template. Use this whenever the user asks for setup instructions, deployment guides, tutorials, or technical documentation for tools, systems, or AI models.
---

# Guide Generator Skill

## Purpose

Generate structured implementation guides that help users deploy or configure systems step-by-step.

Guides must be:

- reproducible
- operational
- verifiable
- safe to roll back

---

# Default Environment

# Default Environment

Choose the default model based on hardware capacity.

Hardware Tier 1 (Standard Local Setup)
Hardware
- Mac Mini
- 24GB RAM minimum

Runtime
- Ollama

Default Model
- Qwen3.5 9B

Use this configuration for lightweight local AI deployments.


Hardware Tier 2 (High Performance Setup)

Hardware
- Mac Mini with 64GB RAM
OR
- Nvidia DGX Spark

Runtime
- Ollama or compatible inference runtime

Default Model
- Qwen3.5-35B-A3B

Use this configuration for larger models and higher performance workloads.

---

# Guide Generation Rules

1. Always follow the guide template provided below.
2. Do not skip required sections.
3. Provide real commands where relevant.
4. Ensure steps are reproducible.
5. Include verification and rollback instructions.

---

# Guide Template

Use this exact structure when generating guides.

Guide: [Title]
Metadata

Audience: [IT Admin / Faculty / DevOps / Analyst]

Difficulty: [Beginner / Intermediate / Advanced]

Time Estimate: [e.g., 45 mins]

Owner: [Name/Team]

Objective

Explain what the guide achieves and what success looks like.

Prerequisites

Hardware

Mac Mini (24GB RAM minimum)

Software

Ollama installed

Qwen3.5 9B model

Access/Permissions

Terminal access

Internet connection

Steps

Step-by-step instructions

Include commands where needed

Explain configuration clearly

Verification

Commands to confirm installation worked.

Example:


ollama list


Expected output example:

Qwen3.5 model appears in installed models

Acceptance criteria:

System runs model successfully

Troubleshooting

Example format:

Symptom → Likely cause → Fix

Example:

Model fails to start → insufficient memory → close other applications or restart system

Rollback

Explain how to undo the setup safely.

Example:


ollama remove qwen3


Remove configuration files if needed.

Frugal Lens

Cost

minimal (local inference)

Sovereignty

fully local model execution

Maintainability

low operational overhead

References

Components

Ollama documentation

Related guides

Local LLM setup

Mac Mini AI environment


---

# Output Format

Generated guides should look like:


guides/[NN]-[topic].md


Example:


guides/01-install-ollama.md
guides/02-run-qwen-local.md


---

# Example Request

User prompt:


Create a guide for installing Ollama on Mac Mini.


Expected result:

A complete structured guide following the template above.

---

# Skill Trigger

Use this skill whenever the user asks for:

- deployment guides
- setup documentation
- technical tutorials
- AI tool installation guides
- markdown documentation for systems