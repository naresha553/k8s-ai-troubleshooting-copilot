"""Local embedding model — free, runs on CPU, no API key required."""

from functools import lru_cache

from sentence_transformers import SentenceTransformer

# 384-dimensional vectors; small and fast for local labs
MODEL_NAME = "all-MiniLM-L6-v2"
EMBEDDING_DIMENSION = 384


@lru_cache(maxsize=1)
def get_model() -> SentenceTransformer:
    """Load the sentence-transformer model once and reuse it."""
    return SentenceTransformer(MODEL_NAME)


def embed_text(text: str) -> list[float]:
    """Convert a single string into a normalized embedding vector."""
    model = get_model()
    vector = model.encode(text, normalize_embeddings=True)
    return vector.tolist()


def embed_texts(texts: list[str]) -> list[list[float]]:
    """Batch-embed multiple strings (used when indexing docs)."""
    model = get_model()
    vectors = model.encode(texts, normalize_embeddings=True)
    return [v.tolist() for v in vectors]
