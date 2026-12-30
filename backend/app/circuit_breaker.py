import time
from dataclasses import dataclass, field


@dataclass
class ProviderHealth:
    failure_count: int = 0
    opened_at: float | None = None
    last_error: str | None = None


class CircuitBreaker:
    """In-memory circuit breaker for cloud/local LLM providers."""

    def __init__(self, failure_threshold: int = 3, recovery_seconds: float = 30.0):
        self.failure_threshold = failure_threshold
        self.recovery_seconds = recovery_seconds
        self._state: dict[str, ProviderHealth] = {}

    def _get(self, provider: str) -> ProviderHealth:
        if provider not in self._state:
            self._state[provider] = ProviderHealth()
        return self._state[provider]

    def allow_request(self, provider: str) -> bool:
        health = self._get(provider)
        if health.opened_at is None:
            return True
        if (time.monotonic() - health.opened_at) >= self.recovery_seconds:
            # Half-open: let one trial request through
            return True
        return False

    def record_success(self, provider: str) -> None:
        health = self._get(provider)
        health.failure_count = 0
        health.opened_at = None
        health.last_error = None

    def record_failure(self, provider: str, error: str) -> bool:
        """Record a failure. Returns True if the breaker just tripped open."""
        health = self._get(provider)
        health.failure_count += 1
        health.last_error = error
        if health.failure_count >= self.failure_threshold and health.opened_at is None:
            health.opened_at = time.monotonic()
            return True
        return False

    def snapshot(self) -> dict[str, dict]:
        now = time.monotonic()
        result: dict[str, dict] = {}
        for name, h in self._state.items():
            is_open = h.opened_at is not None and (now - h.opened_at) < self.recovery_seconds
            result[name] = {
                "state": "open" if is_open else "closed",
                "failures": h.failure_count,
                "last_error": h.last_error,
            }
        return result
