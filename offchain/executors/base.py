from typing import Any, Dict
from ..observability.metrics import log_info


class Executor:
    """Dispatches orders to venues; implements idempotency/rollback (skeleton)."""

    def execute(self, plan: Dict[str, Any]) -> None:
        # Placeholder execution
        log_info(f"Executing plan (skeleton): {plan}")

