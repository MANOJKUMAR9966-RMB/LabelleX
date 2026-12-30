import math
import re
import time
from collections import Counter, OrderedDict
from dataclasses import dataclass

_TOKEN_RE = re.compile(r"[a-z0-9]+")
_STOPWORDS = {
    "a", "an", "the", "is", "are", "was", "were", "be", "been", "to", "of",
    "in", "on", "at", "for", "with", "about", "and", "or", "how", "what",
    "why", "can", "you", "me", "please", "does", "do", "it", "this", "that",
}


def _vectorize(text: str) -> Counter[str]:
    tokens = [t for t in _TOKEN_RE.findall(text.lower()) if t not in _STOPWORDS]
    if not tokens:
        tokens = _TOKEN_RE.findall(text.lower())
    return Counter(tokens)


def _cosine(v1: Counter[str], v2: Counter[str]) -> float:
    if not v1 or not v2:
        return 0.0
    common = set(v1) & set(v2)
    dot = sum(v1[t] * v2[t] for t in common)
    n1 = math.sqrt(sum(c * c for c in v1.values()))
    n2 = math.sqrt(sum(c * c for c in v2.values()))
    if n1 == 0.0 or n2 == 0.0:
        return 0.0
    return dot / (n1 * n2)


@dataclass
class CacheEntry:
    prompt: str
    vector: Counter[str]
    response: dict
    expires_at: float


class SemanticCache:
    """TTL cache supporting exact matches and lightweight cosine similarity hits."""

    def __init__(self, ttl_seconds: float = 300.0, similarity_threshold: float = 0.82, max_entries: int = 512):
        self.ttl_seconds = ttl_seconds
        self.similarity_threshold = similarity_threshold
        self.max_entries = max_entries
        self._entries: OrderedDict[str, CacheEntry] = OrderedDict()

    def _evict_expired(self, now: float) -> None:
        expired = [k for k, v in self._entries.items() if v.expires_at <= now]
        for k in expired:
            del self._entries[k]

    def get(self, key: str, prompt: str) -> tuple[dict | None, float]:
        now = time.monotonic()
        self._evict_expired(now)

        # Fast path: exact key match
        if key in self._entries:
            self._entries.move_to_end(key)
            return self._entries[key].response, 1.0

        # Semantic similarity scan
        query_vec = _vectorize(prompt)
        best_score = 0.0
        best_key: str | None = None
        for k, entry in self._entries.items():
            score = _cosine(query_vec, entry.vector)
            if score > best_score:
                best_score = score
                best_key = k

        if best_key is not None and best_score >= self.similarity_threshold:
            self._entries.move_to_end(best_key)
            return self._entries[best_key].response, round(best_score, 4)

        return None, 0.0

    def set(self, key: str, prompt: str, response: dict) -> None:
        now = time.monotonic()
        self._evict_expired(now)

        if key in self._entries:
            del self._entries[key]
        while len(self._entries) >= self.max_entries:
            self._entries.popitem(last=False)

        self._entries[key] = CacheEntry(
            prompt=prompt,
            vector=_vectorize(prompt),
            response=response,
            expires_at=now + self.ttl_seconds,
        )
