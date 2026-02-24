# Technology Pattern: RAG

## Purpose

Ground model responses with controlled knowledge sources to improve accuracy and reduce hallucination.

## Where it fits

- Development: ✅
- Pilot: ✅
- Production: ✅

## Core building blocks

- Document ingestion and chunking pipeline
- Embedding model (e.g., [BGE-M3](../models/bge-m3-embedding.md))
- Vector store (e.g., ChromaDB, Qdrant, FAISS)
- Retrieval + generation orchestration

## Benefits

- Reduces hallucination by grounding responses in source documents
- Enables domain-specific answers without fine-tuning

## Risks / Constraints

- Retrieval quality strongly depends on chunking and indexing strategy
- Data freshness and permission boundaries must be explicit
- Poor retrieval can degrade output quality more than no retrieval

## Minimal implementation path

1. Prepare document corpus and chunk strategy
2. Generate embeddings and store in vector DB
3. Wire retrieval into prompt pipeline with inference stack

## Verification

- Validate retrieval relevance with test queries
- Compare grounded vs ungrounded output quality

## Linked artifacts

- Stack: [Ollama](ollama.md)
- Model: [BGE-M3 Embedding](../models/bge-m3-embedding.md), [BGE Reranker v2 M3](../models/bge-reranker-v2-m3.md)
- Snippet: [RAG Local Minimal](../../snippets/03-rag-local-minimal.md)
- Guide: [RAG on Mac Mini](../../guides/02-rag-on-mac-mini.md)
