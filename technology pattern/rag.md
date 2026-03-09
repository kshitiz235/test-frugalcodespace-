# Technology Pattern: RAG (Retrieval Augmented Generation)

## Purpose
Enables AI models to answer queries grounded in external knowledge by retrieving semantically relevant document chunks at inference time, instead of relying solely on parametric memory.

## Where it fits

| Tier | Fit |
|---|---|
| Development | ✅ |
| Pilot | ✅ |
| Production | ⚠️ Requires SLA-backed vector store, latency budgeting, and embedding pipeline monitoring |

## Core building blocks
- **Embedding model** (e.g., `text-embedding-3-small`, `bge-m3`) — converts text to dense vectors
- **Vector store** (e.g., Qdrant, pgvector, Weaviate) — indexes and retrieves embeddings by similarity
- **Document chunker** — splits source docs into retrieval-sized segments (typically 256–512 tokens)
- **Retrieval layer** — executes ANN search and returns top-k chunks
- **Prompt template** — injects retrieved context into the LLM prompt before the user query
- **LLM** (e.g., Claude, GPT-4o) — generates the final response conditioned on retrieved context

## Benefits
- Reduces hallucination by grounding responses in verifiable source documents
- Allows knowledge to be updated without retraining the model — ingest new docs into the vector store
- Enables citation and provenance tracking by preserving source metadata on chunks
- Scales to large corpora that cannot fit in a context window

## Risks / Constraints
- Retrieval quality degrades significantly if chunk size is mismatched to query length — requires corpus-specific tuning
- Embedding model must stay consistent across ingestion and query time; swapping models invalidates the entire index
- Top-k retrieval adds 50–200ms of latency per query depending on index size and infrastructure
- Sensitive documents ingested into a shared vector store may surface in unexpected query contexts if access controls are not applied at retrieval time

## Minimal implementation path
1. Stand up a vector store: `docker run -p 6333:6333 qdrant/qdrant` and set `VECTOR_STORE_URL=http://localhost:6333` in `.env`
2. Chunk your source documents into 400-token segments with 50-token overlap using `langchain.text_splitter.RecursiveCharacterTextSplitter`
3. Embed each chunk with your chosen model and upsert to the vector store, preserving `source`, `page`, and `doc_id` as payload metadata
4. At query time, embed the user query with the same model, run `search(query_vector, top_k=5)` against the collection, and concatenate the returned chunks as `context`
5. Inject `context` into your prompt template: `"Answer based on the following context:\n{context}\n\nQuestion: {question}"` and send to the LLM

## Verification
- [ ] Run `GET http://localhost:6333/collections` and confirm your collection name appears with a non-zero `vectors_count`
- [ ] Submit a test query whose answer appears verbatim in a source document and confirm the LLM response matches — enable `DEBUG` logging to verify the correct chunks were retrieved
- [ ] Swap in a query with no relevant source document and confirm the LLM responds with an appropriate "I don't have information on that" rather than hallucinating

## Linked artifacts
- Stack: `components/software/rag.md`
- Snippet: `snippets/rag-example.md`
- Guide: `guides/rag-setup.md`
- Playbook: `playbooks/rag-ops.md`
