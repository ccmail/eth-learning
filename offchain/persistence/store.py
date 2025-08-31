from ..observability.metrics import log_info


class DataStore:
    """Stores market data, fills, and events (skeleton)."""

    def write_event(self, event: dict) -> None:
        log_info(f"Persisting event (skeleton): {event}")

