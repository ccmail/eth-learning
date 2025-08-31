from ..observability.metrics import log_info


class MarketGateway:
    """Unifies access to CEX/DEX market/Account info (skeleton)."""

    def start(self) -> None:
        log_info("MarketGateway started (skeleton): streaming mock ticks...")

