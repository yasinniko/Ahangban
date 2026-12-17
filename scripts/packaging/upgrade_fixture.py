#!/usr/bin/env python3
"""Create and verify a reproducible pre-v7 Ahangban profile fixture.

This intentionally models the schema before the current Drift migrations. It
lets package CI verify that an upgrade keeps user data when the old package is
not available in the runner cache.
"""
import argparse
import sqlite3
from pathlib import Path

SENTINEL_KEY = "r004_upgrade_sentinel"
SENTINEL_VALUE = "profile-data-survives-upgrade"


def db_path(profile: Path, platform: str) -> Path:
    return profile / ("Ahangban" if platform == "windows" else "ahangban") / "ahangban_database.sqlite"


def prepare(path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.exists():
        path.unlink()
    with sqlite3.connect(path) as db:
        db.executescript("""
            PRAGMA user_version = 1;
            CREATE TABLE app_metas (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              key TEXT NOT NULL UNIQUE,
              value TEXT NOT NULL
            );
        """)
        db.execute("INSERT INTO app_metas(key, value) VALUES (?, ?)", (SENTINEL_KEY, SENTINEL_VALUE))


def verify(path: Path) -> None:
    if not path.is_file():
        raise SystemExit(f"upgrade verification failed: database missing: {path}")
    with sqlite3.connect(path) as db:
        version = db.execute("PRAGMA user_version").fetchone()[0]
        if version < 7:
            raise SystemExit(f"upgrade verification failed: schema version is {version}, expected >= 7")
        row = db.execute("SELECT value FROM app_metas WHERE key = ?", (SENTINEL_KEY,)).fetchone()
        if row != (SENTINEL_VALUE,):
            raise SystemExit("upgrade verification failed: pre-upgrade sentinel was not preserved")
        for table in ("song_records", "audio_analysis_records", "corrupted_file_records"):
            db.execute(f"SELECT 1 FROM {table} LIMIT 1")
    print(f"upgrade verified: schema={version}, sentinel preserved, db={path}")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--profile", type=Path, required=True)
    parser.add_argument("--platform", choices=("linux", "windows"), required=True)
    parser.add_argument("action", choices=("prepare", "verify"))
    args = parser.parse_args()
    path = db_path(args.profile, args.platform)
    (prepare if args.action == "prepare" else verify)(path)


if __name__ == "__main__":
    main()
