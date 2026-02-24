# Guide: RAG on Mac mini (Development)

## Metadata

- **Audience:** Developer / Contributor
- **Difficulty:** Intermediate
- **Time Estimate:** 45 minutes
- **Owner:** Frugal AI Docs Team

## Objective

Run a minimal RAG workflow on Mac mini to ground responses, with an optional Dify workflow path.

## Prerequisites

- Hardware: [Mac mini M4 24GB](../components/hardware/apple-mac-mini-m4-24gb.md)
- Software: [RAG Pattern](../components/software/rag-pattern.md)
- Workflow option: [Dify](../components/software/dify.md)
- Environment: [Development](../components/environments/development.md)

## Steps

1. Prepare a small local dataset.
2. Follow [RAG Local Minimal snippet](../snippets/03-rag-local-minimal.md) for baseline retrieval flow.
3. Optional: build equivalent node flow in Dify ([Dify Workflow Bootstrap playbook](../playbooks/02-dify-workflow-bootstrap.md)).
4. Test retrieval quality with 5 known-answer questions.

## Verification

- Retrieval returns relevant chunks for test questions.
- Final answers reference retrieved material.
- End-to-end flow is repeatable.

## Troubleshooting

- Weak answers: improve chunking and retrieval parameters.
- High latency: reduce index size or model size.

## Rollback

- Remove temporary index and revert to known-good config.

## Frugal Lens

- **Cost:** low-medium
- **Sovereignty:** high (local corpus)
- **Maintainability:** medium; retrieval tuning required

## References

- [RAG Pattern](../components/software/rag-pattern.md)
- [Dify](../components/software/dify.md)
- [RAG Local Minimal snippet](../snippets/03-rag-local-minimal.md)
- [Dify Workflow Bootstrap playbook](../playbooks/02-dify-workflow-bootstrap.md)
