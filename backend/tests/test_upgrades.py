import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "app"))

from circuit_breaker import CircuitBreaker
from paths import get_telemetry_db_path
from semantic_cache import SemanticCache


def test_db_path_respects_env_override(tmp_path, monkeypatch):
    custom = tmp_path / "custom" / "telemetry.duckdb"
    monkeypatch.setenv("BASTIONMUX_DB_PATH", str(custom))
    assert get_telemetry_db_path() == custom.resolve()
    assert custom.parent.exists()


def test_circuit_breaker_trips_and_recovers():
    cb = CircuitBreaker(failure_threshold=2, recovery_seconds=0.05)
    assert cb.allow_request("gemini") is True
    assert cb.record_failure("gemini", "timeout") is False
    assert cb.record_failure("gemini", "429") is True
    assert cb.allow_request("gemini") is False

    cb.record_success("gemini")
    assert cb.allow_request("gemini") is True


def test_semantic_cache_exact_and_similar_hits():
    cache = SemanticCache(ttl_seconds=60.0, similarity_threshold=0.75)
    cache.set("k1", "Explain quicksort algorithm in C++", {"answer": "Quicksort uses divide and conquer."})

    # Exact match
    hit, score = cache.get("k1", "Explain quicksort algorithm in C++")
    assert hit is not None
    assert score == 1.0

    # Rephrased semantic match
    hit2, score2 = cache.get("k2", "How does the quicksort algorithm work in C++?")
    assert hit2 is not None
    assert score2 >= 0.75

    # Unrelated prompt miss
    miss, score3 = cache.get("k3", "What is the capital of France?")
    assert miss is None
    assert score3 == 0.0
