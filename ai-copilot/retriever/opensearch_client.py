"""OpenSearch client helpers for logs and vector doc search."""

import os
from typing import Any

from opensearchpy import OpenSearch

from embeddings.embedder import embed_text

# Default: local Docker OpenSearch (no TLS, no auth)
OPENSEARCH_HOST = os.getenv("OPENSEARCH_HOST", "localhost")
OPENSEARCH_PORT = int(os.getenv("OPENSEARCH_PORT", "9200"))
DOCS_INDEX = os.getenv("OPENSEARCH_DOCS_INDEX", "k8s-docs")
LOGS_INDEX_PATTERN = os.getenv("OPENSEARCH_LOGS_PATTERN", "k8s-logs-*")


def get_client() -> OpenSearch:
    """Create an OpenSearch client for the local or remote cluster."""
    return OpenSearch(
        hosts=[{"host": OPENSEARCH_HOST, "port": OPENSEARCH_PORT}],
        use_ssl=False,
        verify_certs=False,
    )


def search_docs(client: OpenSearch, question: str, k: int = 3) -> list[dict[str, Any]]:
    """k-NN vector search over indexed troubleshooting documentation."""
    vector = embed_text(question)
    body = {
        "size": k,
        "query": {
            "knn": {
                "embedding": {
                    "vector": vector,
                    "k": k,
                }
            }
        },
        "_source": ["title", "topic", "content", "source_file"],
    }
    response = client.search(index=DOCS_INDEX, body=body)
    return [hit["_source"] for hit in response["hits"]["hits"]]


def search_logs(client: OpenSearch, question: str, k: int = 5) -> list[dict[str, Any]]:
    """Keyword search over Fluent Bit log indices."""
    terms = question.lower().replace("?", "").split()
    should_clauses = [{"match": {"log": term}} for term in terms if len(term) > 3]

    # Exclude Fluent Bit's own logs; prefer application namespaces
    must_not = [{"term": {"kubernetes.namespace_name.keyword": "logging"}}]
    must = []
    if "crashloop" in question.lower():
        must.append({"wildcard": {"kubernetes.pod_name.keyword": "*crashloop*"}})

    body = {
        "size": k,
        "sort": [{"@timestamp": {"order": "desc"}}],
        "query": {
            "bool": {
                "should": should_clauses or [{"match_all": {}}],
                "must": must,
                "must_not": must_not,
                "minimum_should_match": 1 if should_clauses else 0,
            }
        },
        "_source": ["log", "@timestamp", "kubernetes"],
    }
    response = client.search(index=LOGS_INDEX_PATTERN, body=body)
    return [hit["_source"] for hit in response["hits"]["hits"]]
