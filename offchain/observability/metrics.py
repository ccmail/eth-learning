import sys
from datetime import datetime


def log_info(msg: str) -> None:
    now = datetime.utcnow().isoformat()
    sys.stdout.write(f"[INFO] {now} {msg}\n")
    sys.stdout.flush()

