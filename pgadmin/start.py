"""Admit an existing pgAdmin store before allowing the vendor entrypoint to migrate it."""
import os
from pathlib import Path
import sqlite3
import sys


def admitted():
    store = Path("/var/lib/pgadmin")
    marker = store / ".supero-store"
    database = store / "pgadmin4.db"
    name = os.environ.get("SUPERO_PGADMIN_VOLUME")
    if not name or not os.access(store, os.W_OK) or store.is_symlink():
        return False
    if any(path.is_symlink() or not path.is_file() for path in (marker, database)):
        return False
    if marker.read_text().rstrip("\n") != f"pgadmin:{name}":
        return False
    with sqlite3.connect(f"{database.as_uri()}?mode=ro", uri=True) as connection:
        if connection.execute("PRAGMA quick_check").fetchall() != [("ok",)]:
            return False
        return bool(connection.execute("""
            SELECT 1 FROM user u
            JOIN roles_users ru ON ru.user_id = u.id
            JOIN role r ON r.id = ru.role_id
            WHERE u.active AND NOT coalesce(u.locked, 0) AND u.auth_source = 'internal' AND length(u.password) > 0
              AND r.name = 'Administrator' LIMIT 1
        """).fetchone())


if __name__ == "__main__":
    try:
        ready = admitted()
    except (OSError, sqlite3.Error, UnicodeError):
        ready = False
    if not ready:
        sys.exit("pgAdmin startup refused: unverified store or administrator")
    os.execv("/entrypoint.sh", ["/entrypoint.sh", *sys.argv[1:]])
