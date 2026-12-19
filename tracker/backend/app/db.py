import sqlite3
from pathlib import Path
from .config import settings

def connect() -> sqlite3.Connection:
    conn = sqlite3.connect(settings.database_path)
    conn.row_factory = sqlite3.Row
    return conn

def init_db() -> None:
    Path(settings.database_path).parent.mkdir(parents=True, exist_ok=True) if "/" in settings.database_path else None
    with connect() as conn:
        conn.execute("""
        CREATE TABLE IF NOT EXISTS price_snapshots (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            platform TEXT NOT NULL,
            game_id TEXT NOT NULL,
            country TEXT NOT NULL,
            currency TEXT,
            price_minor INTEGER,
            regular_minor INTEGER,
            discount_percent INTEGER,
            observed_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
        )
        """)
        conn.execute("CREATE INDEX IF NOT EXISTS idx_price_history ON price_snapshots(platform, game_id, country, observed_at)")
        conn.commit()

def save_price(platform: str, game_id: str, country: str, currency: str | None, price: int | None, regular: int | None, discount: int | None) -> None:
    with connect() as conn:
        conn.execute(
            "INSERT INTO price_snapshots(platform,game_id,country,currency,price_minor,regular_minor,discount_percent) VALUES(?,?,?,?,?,?,?)",
            (platform, game_id, country, currency, price, regular, discount)
        )
        conn.commit()

def get_history(platform: str, game_id: str, country: str, limit: int = 365) -> list[dict]:
    with connect() as conn:
        rows = conn.execute(
            "SELECT observed_at,currency,price_minor,regular_minor,discount_percent FROM price_snapshots WHERE platform=? AND game_id=? AND country=? ORDER BY observed_at DESC LIMIT ?",
            (platform, game_id, country, limit)
        ).fetchall()
    return [dict(row) for row in reversed(rows)]
