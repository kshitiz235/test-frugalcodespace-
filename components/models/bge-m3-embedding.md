# Model Card: BGE-M3 Embedding (Example)

## Identity
- **Model ID:** `BAAI/bge-m3`
- **Source URL:** https://huggingface.co/BAAI/bge-m3
- **Modality:** Text Embedding
- **Release date:** See source page

## ⚡ Frugal Rating
- **Score:** 🟡 Medium
- **Why:** Good retrieval quality; moderate resource needs depending on throughput.

## 📋 Core Specs
- **Parameters:** embedding model class
- **Context window:** see source
- **Recommended quant:** optional for local serving
- **Minimum VRAM:** task-dependent
- **Best runtime:** sentence-transformers / TEI / vLLM embeddings path

## ✅ Quick Start (copy/paste)
```bash
# Example with sentence-transformers
pip install sentence-transformers
```

## 🎯 Good For
- Dense retrieval for RAG
- Multilingual retrieval pipelines

## Retrieval Support (if used in RAG)
- **Embedding model recommendation:** `BAAI/bge-m3`
- **Reranking model recommendation:** `BAAI/bge-reranker-v2-m3`
- **Suggested pairing rationale:** same family; good baseline coherence for retrieval + rerank.

## ⚠️ Limitations
- Quality depends on chunking and query formulation.

## 🧩 Extension Notes
- Compatible tools/frameworks: Dify, LangChain, LlamaIndex, custom pipelines
- Fine-tune/adaptation path: domain-tune only if baseline retrieval fails target quality
- Vision notes (if applicable): N/A

## 📜 License
- See model source page
