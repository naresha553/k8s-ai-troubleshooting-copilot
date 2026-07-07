"""Create the k8s-docs vector index in OpenSearch if it does not exist."""

import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from retriever.opensearch_client import DOCS_INDEX, get_client

INDEX_MAPPING = (
    Path(__file__).resolve().parent.parent.parent / "local" / "opensearch" / "k8s-docs-index.json"
)


def main() -> None:
    client = get_client()
    if client.indices.exists(index=DOCS_INDEX):
        print(f"Index '{DOCS_INDEX}' already exists")
        return
    mapping = json.loads(INDEX_MAPPING.read_text(encoding="utf-8"))
    client.indices.create(index=DOCS_INDEX, body=mapping)
    print(f"Created index: {DOCS_INDEX}")


if __name__ == "__main__":
    main()
