from ..observability.metrics import log_info


class InventoryManager:
    """Tracks per-venue balances and triggers rebalancing (skeleton)."""

    def reconcile(self) -> None:
        log_info("Reconciling inventory (skeleton)")

