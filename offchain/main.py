import argparse
from typing import List

from .config import settings
from .market_gateway.service import MarketGateway
from .opportunity.engine import OpportunityEngine
from .planner.core import Planner
from .risk_guard.guard import RiskGuard
from .executors.base import Executor
from .observability.metrics import log_info


def run_all() -> None:
    log_info("Starting skeleton pipeline: market -> opportunity -> plan -> risk -> execute")
    mg = MarketGateway()
    opp_engine = OpportunityEngine()
    planner = Planner()
    guard = RiskGuard()
    execu = Executor()

    # Skeleton flow
    mg.start()
    opps = opp_engine.scan()
    plans = planner.plan(opps)
    approved = [p for p in plans if guard.check(p)]
    for plan in approved:
        execu.execute(plan)


def main(argv: List[str] | None = None) -> None:
    parser = argparse.ArgumentParser(description="Hybrid arbitrage system - skeleton")
    parser.add_argument(
        "--service",
        choices=["all", "market", "planner", "executor"],
        default="all",
        help="Which skeleton service to run",
    )
    args = parser.parse_args(argv)

    if args.service == "all":
        run_all()
    elif args.service == "market":
        MarketGateway().start()
    elif args.service == "planner":
        plans = Planner().plan(OpportunityEngine().scan())
        log_info(f"Planner produced {len(plans)} plan(s)")
    elif args.service == "executor":
        Executor().execute({"demo": True})


if __name__ == "__main__":
    main()

