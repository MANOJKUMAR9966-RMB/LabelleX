import os
from pathlib import Path


def get_telemetry_db_path() -> Path:
    """Return the DuckDB telemetry path outside OneDrive-synced folders."""
    override = os.getenv("BASTIONMUX_DB_PATH")
    if override:
        db_path = Path(override).expanduser().resolve()
    elif os.name == "nt":
        local_app_data = os.getenv("LOCALAPPDATA") or str(Path.home() / "AppData" / "Local")
        db_path = Path(local_app_data) / "BastionMux" / "telemetry.duckdb"
    else:
        db_path = Path.home() / ".bastionmux" / "telemetry.duckdb"

    db_path.parent.mkdir(parents=True, exist_ok=True)
    return db_path
