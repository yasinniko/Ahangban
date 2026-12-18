#!/usr/bin/env python3
"""Create and verify a reproducible pre-v7 Ahangban profile fixture.

This intentionally models the schema before the current Drift migrations. It
lets package CI verify that an upgrade keeps user data when the old package is
not available in the runner cache.
"""
import argparse
import os
import sqlite3
from pathlib import Path

SENTINEL_KEY = "r004_upgrade_sentinel"
SENTINEL_VALUE = "profile-data-survives-upgrade"
SETTINGS = {
    "settings.locale": "en",
    "settings.themeMode": "light",
}
SONG_ID = "r005-upgrade-song"
SONG_PATH = "r005-upgrade-library/song.wav"


def db_path(profile: Path, platform: str) -> Path:
    return profile / ("Ahangban" if platform == "windows" else "ahangban") / "ahangban_database.sqlite"


def prepare(path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    # Never overwrite a profile: callers must provide a fresh, isolated root.
    # O_EXCL also closes the race between checking and creating the fixture.
    try:
        fd = os.open(path, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600)
    except FileExistsError as exc:
        raise SystemExit(f"refusing to overwrite existing database: {path}") from exc
    os.close(fd)
    try:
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
            db.executemany("INSERT INTO app_metas(key, value) VALUES (?, ?)", SETTINGS.items())
    except Exception:
        path.unlink(missing_ok=True)
        raise


def verify(path: Path, require_song: bool = False) -> None:
    if not path.is_file():
        raise SystemExit(f"upgrade verification failed: database missing: {path}")
    with sqlite3.connect(path) as db:
        version = db.execute("PRAGMA user_version").fetchone()[0]
        if version < 7:
            raise SystemExit(f"upgrade verification failed: schema version is {version}, expected >= 7")
        row = db.execute("SELECT value FROM app_metas WHERE key = ?", (SENTINEL_KEY,)).fetchone()
        if row != (SENTINEL_VALUE,):
            raise SystemExit("upgrade verification failed: pre-upgrade sentinel was not preserved")
        for key, expected in SETTINGS.items():
            setting = db.execute("SELECT value FROM app_metas WHERE key = ?", (key,)).fetchone()
            if setting != (expected,):
                raise SystemExit(f"upgrade verification failed: setting {key} was not preserved")
        for table in ("song_records", "audio_analysis_records", "corrupted_file_records"):
            db.execute(f"SELECT 1 FROM {table} LIMIT 1")
        if require_song:
            song = db.execute("SELECT title, file_path FROM song_records WHERE id = ?", (SONG_ID,)).fetchone()
            if song != ("Upgrade fixture song", SONG_PATH):
                raise SystemExit("upgrade verification failed: seeded library record was not preserved")
    print(f"upgrade verified: schema={version}, sentinel preserved, db={path}")


def seed(path: Path) -> None:
    """Seed data into a database created by the historical binary itself."""
    if not path.is_file():
        raise SystemExit(f"historical binary did not initialize database: {path}")
    with sqlite3.connect(path) as db:
        tables = {row[0] for row in db.execute("SELECT name FROM sqlite_master WHERE type = 'table'")}
        required = {"app_metas", "song_records", "corrupted_file_records"}
        if not required.issubset(tables):
            raise SystemExit(f"historical binary created an unexpected schema: missing {sorted(required - tables)}")
        db.executemany("INSERT OR REPLACE INTO app_metas(key, value) VALUES (?, ?)", [(SENTINEL_KEY, SENTINEL_VALUE), *SETTINGS.items()])
        db.execute(
            "INSERT OR REPLACE INTO song_records(id, file_path, title) VALUES (?, ?, ?)",
            (SONG_ID, SONG_PATH, "Upgrade fixture song"),
        )
    print(f"seeded historical database and settings: {path}")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--profile", type=Path, required=True)
    parser.add_argument("--platform", choices=("linux", "windows"), required=True)
    parser.add_argument("action", choices=("prepare", "seed", "verify"))
    parser.add_argument("--require-song", action="store_true")
    args = parser.parse_args()
    path = db_path(args.profile, args.platform)
    if args.action == "verify":
        verify(path, require_song=args.require_song)
    else:
        {"prepare": prepare, "seed": seed}[args.action](path)


if __name__ == "__main__":
    main()
