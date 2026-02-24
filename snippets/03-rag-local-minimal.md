# Snippet: Minimal Local RAG Loop

## Purpose

Demonstrate a simple retrieval-then-generate loop for development.

## Steps

1. Prepare a small local document set (5-20 files).
2. Build embeddings and an index with your chosen tool.
3. Retrieve top-k chunks and pass them to the model prompt.

## Verification

- Retrieved context includes expected source chunk.
- Final answer cites at least one retrieved source.

## Linked components

- [RAG Pattern](../components/software/rag-pattern.md)
- [Development](../components/environments/development.md)
