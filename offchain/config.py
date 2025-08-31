import os
from typing import Optional


def _load_dotenv(path: str = ".env") -> None:
    """Lightweight .env loader to avoid external deps.
    Only supports KEY=VALUE lines; ignores comments and blanks.
    """
    if not os.path.exists(path):
        return
    try:
        with open(path, "r", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if not line or line.startswith("#"):
                    continue
                if "=" not in line:
                    continue
                k, v = line.split("=", 1)
                k = k.strip()
                v = v.strip().strip('"').strip("'")
                os.environ.setdefault(k, v)
    except Exception:
        # Best-effort; proceed without raising during bootstrap
        pass


def env(key: str, default: Optional[str] = None) -> Optional[str]:
    _load_dotenv()
    return os.getenv(key, default)


class Settings:
    # Chain / contracts
    PARAMETER_STORE_ADDRESS: Optional[str] = env("PARAMETER_STORE_ADDRESS")
    STRATEGY_ROUTER_ADDRESS: Optional[str] = env("STRATEGY_ROUTER_ADDRESS")
    VAULT_ADDRESS: Optional[str] = env("VAULT_ADDRESS")
    CHAIN_RPC_URL: Optional[str] = env("CHAIN_RPC_URL")

    # CEX credentials (examples)
    BINANCE_API_KEY: Optional[str] = env("BINANCE_API_KEY")
    BINANCE_API_SECRET: Optional[str] = env("BINANCE_API_SECRET")
    OKX_API_KEY: Optional[str] = env("OKX_API_KEY")
    OKX_API_SECRET: Optional[str] = env("OKX_API_SECRET")
    OKX_API_PASSPHRASE: Optional[str] = env("OKX_API_PASSPHRASE")

    # Risk limits (basic placeholders)
    MAX_SLIPPAGE_BPS: int = int(env("MAX_SLIPPAGE_BPS", "50"))
    PER_TX_LIMIT: float = float(env("PER_TX_LIMIT", "10000"))
    DAILY_LIMIT: float = float(env("DAILY_LIMIT", "100000"))


settings = Settings()

