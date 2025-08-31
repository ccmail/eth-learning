from typing import List, Dict, Any
from ..observability.metrics import log_info


class Planner:
    """Transforms opportunities into hedged execution plans (skeleton)."""

    def plan(self, opportunities: List[Dict[str, Any]]) -> List[Dict[str, Any]]:
        plans: List[Dict[str, Any]] = []
        for opp in opportunities:
            plans.append({
                "type": "CEX_CEX_HEDGE",
                "symbol": opp.get("symbol"),
                "buy_on": opp.get("venue_a"),
                "sell_on": opp.get("venue_b"),
                "qty": 0.1,
                "min_edge_bps": 20,
            })
        log_info(f"Planner created {len(plans)} plan(s) (skeleton)")
        return plans

