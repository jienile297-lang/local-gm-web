#!/usr/bin/env python3
"""Read and change LocalExile's world settings (data\\world.db, table system_settings).

These are the numbers the server uses for drops, experience, monsters, sockets and
the league mechanics. The file is locked while the Gateway runs, so close the game
and stop the servers first (Waypoint -> Control -> Stop, or just quit the game and
let Waypoint stop them).

Usage:
  python lx-settings.py --list                 every key with its value
  python lx-settings.py --list drop            only keys containing "drop"
  python lx-settings.py --get experience_multiplier
  python lx-settings.py --set experience_multiplier=3 drop_multiplier_currency=2
  python lx-settings.py --set monster_pack_size_multiplier=1.5 --dry-run

A backup of world.db is written to data\\evryBuild-backups\\ before the first change.
"""

import argparse
import os
import shutil
import sqlite3
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
DB = os.environ.get("LOCALEXILE_WORLD") or os.path.join(os.path.dirname(HERE), "data", "world.db")


def connect(readonly):
    if not os.path.exists(DB):
        sys.exit("world.db not found: %s" % DB)
    if readonly:
        return sqlite3.connect("file:" + DB + "?mode=ro", uri=True, timeout=15)
    con = sqlite3.connect(DB, timeout=30)
    con.execute("PRAGMA busy_timeout=30000")
    return con


def listing(con, needle):
    rows = con.execute("SELECT key, value FROM system_settings ORDER BY key").fetchall()
    if needle:
        rows = [r for r in rows if needle.lower() in r[0].lower()]
    if not rows:
        print("no key matches %r" % needle)
        return
    width = max(len(r[0]) for r in rows) + 2
    for key, value in rows:
        shown = ("%g" % value) if isinstance(value, (int, float)) else str(value)
        print("%-*s %s" % (width, key, shown))
    print("\n%d key(s)" % len(rows))


def main():
    ap = argparse.ArgumentParser(add_help=True)
    ap.add_argument("--list", nargs="?", const="", default=None,
                    help="list every key, or only those containing this text")
    ap.add_argument("--get", default=None)
    ap.add_argument("--set", nargs="+", default=None, metavar="KEY=VALUE")
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--db", default=None)
    args = ap.parse_args()

    global DB
    if args.db:
        DB = args.db

    if args.list is not None:
        con = connect(True)
        listing(con, args.list)
        con.close()
        return

    if args.get:
        con = connect(True)
        row = con.execute("SELECT value FROM system_settings WHERE key = ?",
                          (args.get,)).fetchone()
        con.close()
        print("%s = %s" % (args.get, row[0]) if row else "no such key: %s" % args.get)
        return

    if not args.set:
        ap.print_help()
        return

    changes = []
    for item in args.set:
        if "=" not in item:
            sys.exit("not KEY=VALUE: %s" % item)
        key, raw = item.split("=", 1)
        key = key.strip()
        try:
            value = float(raw)
        except ValueError:
            sys.exit("not a number: %s" % raw)
        changes.append((key, value))

    con = connect(True)
    known = {r[0] for r in con.execute("SELECT key FROM system_settings")}
    con.close()
    unknown = [k for k, _ in changes if k not in known]
    if unknown:
        sys.exit("no such key(s): %s   (use --list to see them)" % ", ".join(unknown))

    for key, value in changes:
        print("  %-42s -> %g" % (key, value))
    if args.dry_run:
        print("\ndry run: nothing written")
        return

    backups = os.path.join(os.path.dirname(DB) or ".", "evryBuild-backups")
    os.makedirs(backups, exist_ok=True)
    stamp = time.strftime("%Y%m%d-%H%M%S")
    copy = os.path.join(backups, "world.db.before-settings-%s" % stamp)
    shutil.copy2(DB, copy)
    print("\nbackup: %s" % copy)

    con = connect(False)
    try:
        with con:
            for key, value in changes:
                con.execute("UPDATE system_settings SET value = ? WHERE key = ?",
                            (value, key))
        print("written. Start the servers again for it to take effect.")
    except sqlite3.OperationalError as e:
        sys.exit("cannot write (are the servers still running?): %s" % e)
    finally:
        con.close()


if __name__ == "__main__":
    main()

