# Templates

## Core quick-start templates

1. `model-card-template.md`
2. `guide-template.md`
3. `playbook-template.md`

## Stage-2 starter templates (minimal)

4. `inference-stack-template.md`
2. `hardware-profile-template.md`
3. `technology-pattern-template.md`
4. `environment-template.md`

## Meta template

8. `skill-template.md` — use this to create new skills in `.skills/`

These templates are intentionally simple for quick start. Feel free to evolve them as real usage reveals better structure.

## Template → Skill mapping

| Template | Skill | Output Directory |
| --- | --- | --- |
| `model-card-template.md` | `.skills/gen-model-card` | `components/models/` |
| `guide-template.md` | `.skills/gen-guide` | `guides/` |
| `playbook-template.md` | `.skills/gen-playbook` | `playbooks/` |
| `hardware-profile-template.md` | `.skills/gen-hardware-profile` | `components/hardware/` |
| `inference-stack-template.md` | `.skills/gen-inference-stack` | `components/software/` |
| `technology-pattern-template.md` | `.skills/gen-technology-pattern` | `components/software/` |
| `environment-template.md` | *(no skill yet)* | `components/environments/` |
| `skill-template.md` | *(meta — for creating skills)* | `.skills/` |

## Linking rule

Yes — references should link to related artifacts using repo-relative paths, for example:

- `components/hardware/apple-mac-mini-m4-24gb.md`
- `components/software/ollama.md`
- `components/environments/development.md`
- `snippets/01-ollama-qwen3-development.md`
- `guides/01-offline-chatgpt-service.md`

## Example artifacts from new templates

- Inference stack example: `templates/examples/inference-stack-example-ollama.md`
- Hardware profile example: `templates/examples/hardware-profile-example-mac-mini.md`
