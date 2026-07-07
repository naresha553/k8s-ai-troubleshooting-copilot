"""
Index Kubernetes troubleshooting docs into OpenSearch with vector embeddings.

Run from ai-copilot/ directory:
  pip install -r requirements.txt
  python scripts/setup_indices.py
  python scripts/index_docs.py
"""

import json
import re
import sys
from pathlib import Path

# Allow imports from ai-copilot root
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from embeddings.embedder import embed_texts
from retriever.opensearch_client import DOCS_INDEX, get_client

DOCS_DIR = Path(__file__).resolve().parent.parent.parent / "docs" / "k8s-troubleshooting"
INDEX_MAPPING = (
    Path(__file__).resolve().parent.parent.parent / "local" / "opensearch" / "k8s-docs-index.json"
)


def chunk_markdown(path: Path) -> list[dict]:
    """Split a markdown file into sections by ## headings."""
    text = path.read_text(encoding="utf-8")
    topic = path.stem
    title_match = re.search(r"^#\s+(.+)$", text, re.MULTILINE)
    doc_title = title_match.group(1) if title_match else topic

    sections = re.split(r"(?=^## )", text, flags=re.MULTILINE)
    chunks = []
    for i, section in enumerate(sections):
        section = section.strip()
        if len(section) < 40:
            continue
        heading = re.search(r"^##\s+(.+)$", section, re.MULTILINE)
        section_title = heading.group(1) if heading else doc_title
        chunks.append(
            {
                "chunk_id": f"{topic}-{i}",
                "topic": topic,
                "title": f"{doc_title} — {section_title}",
                "content": section,
                "source_file": path.name,
            }
        )
    return chunks


def main() -> None:
    client = get_client()

    if not client.indices.exists(index=DOCS_INDEX):
        mapping = json.loads(INDEX_MAPPING.read_text(encoding="utf-8"))
        client.indices.create(index=DOCS_INDEX, body=mapping)
        print(f"Created index: {DOCS_INDEX}")

    all_chunks: list[dict] = []
    for md_file in sorted(DOCS_DIR.glob("*.md")):
        all_chunks.extend(chunk_markdown(md_file))

    if not all_chunks:
        print(f"No docs found in {DOCS_DIR}")
        sys.exit(1)

    texts = [c["content"] for c in all_chunks]
    print(f"Embedding {len(texts)} chunks...")
    vectors = embed_texts(texts)

    for chunk, vector in zip(all_chunks, vectors):
        chunk["embedding"] = vector
        client.index(index=DOCS_INDEX, id=chunk["chunk_id"], body=chunk, refresh=True)

    print(f"Indexed {len(all_chunks)} chunks into '{DOCS_INDEX}'")


if __name__ == "__main__":
    main()
