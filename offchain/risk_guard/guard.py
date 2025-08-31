from typing import Dict, Any
from ..observability.metrics import log_info
from ..config import settings


class RiskGuard:
    """Final pre-trade checks vs chain + local limits (skeleton)."""

    def check(self, plan: Dict[str, Any]) -> bool:
        # Placeholder: accept if qty * 1000 < PER_TX_LIMIT
        qty = float(plan.get("qty", 0))
        notional = qty * 1000.0
        ok = notional <= settings.PER_TX_LIMIT
        log_info(f"RiskGuard {'approved' if ok else 'rejected'} plan (skeleton)")
        return ok

