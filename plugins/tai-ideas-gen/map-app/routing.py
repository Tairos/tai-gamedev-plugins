"""Short-lived, project-local mailboxes for connected map views."""
from contextlib import closing, contextmanager
import hashlib
import sqlite3
import time
from uuid import UUID

ALIVE = 120
RETENTION = 3600


def address(token: UUID):
    return hashlib.sha256(token.bytes).hexdigest()


class Mailboxes:
    def __init__(self, path):
        self.path = path.with_name("." + path.name + ".routing.sqlite3")

    @contextmanager
    def transaction(self):
        with closing(sqlite3.connect(self.path)) as db, db:
            db.row_factory = sqlite3.Row
            db.execute("BEGIN IMMEDIATE")
            db.execute("CREATE TABLE IF NOT EXISTS views (id TEXT PRIMARY KEY, label TEXT, seen INTEGER)")
            db.execute("""CREATE TABLE IF NOT EXISTS messages (
                id TEXT PRIMARY KEY, sender TEXT, destination TEXT, prompt TEXT, state TEXT, created INTEGER)""")
            now = int(time.time())
            db.execute("DELETE FROM views WHERE seen < ?", (now - RETENTION,))
            db.execute("DELETE FROM messages WHERE created < ?", (now - RETENTION,))
            db.execute("""UPDATE messages SET state='expired', prompt=NULL
                          WHERE state='queued' AND created < ?""", (now - ALIVE,))
            db.execute("UPDATE messages SET state='unconfirmed' WHERE state='claimed' AND created < ?",
                       (now - 2 * ALIVE,))
            yield db, now

    def poll(self, token: UUID, label: str):
        own = address(token)
        with self.transaction() as (db, now):
            db.execute("INSERT OR REPLACE INTO views VALUES (?,?,?)", (own, label[:80], now))
            views = db.execute("SELECT id,label FROM views WHERE seen >= ? ORDER BY label,id", (now - ALIVE,))
            destinations = [dict(row) for row in views]
            incoming = db.execute("""SELECT id,prompt FROM messages WHERE destination=? AND state='queued'
                                     ORDER BY created,rowid LIMIT 1""", (own,)).fetchone()
            if incoming:
                # A lost response must never replay a chat turn that may already have run.
                db.execute("UPDATE messages SET state='claimed',prompt=NULL WHERE id=?", (incoming['id'],))
            receipts = db.execute("SELECT id,state FROM messages WHERE sender=? ORDER BY rowid DESC LIMIT 50", (own,))
            return dict(own=own, destinations=destinations, incoming=dict(incoming) if incoming else None,
                        receipts=[dict(row) for row in receipts])

    def enqueue(self, token: UUID, destination: str, message_id: UUID, prompt: str):
        own = address(token)
        if not prompt.strip() or len(prompt) > 32000:
            raise ValueError("Requests must contain 1–32000 characters.")
        with self.transaction() as (db, now):
            existing = db.execute("SELECT sender,destination,state FROM messages WHERE id=?", (str(message_id),)).fetchone()
            if existing:
                if existing['sender'] != own or existing['destination'] != destination:
                    raise ValueError("Request ID already in use.")
                return dict(state=existing['state'])
            for view in (own, destination):
                if not db.execute("SELECT 1 FROM views WHERE id=? AND seen>=?", (view, now - ALIVE)).fetchone():
                    raise ValueError("Conversation unavailable. Reopen its project map or select another destination.")
            db.execute("INSERT INTO messages VALUES (?,?,?,?,?,?)",
                       (str(message_id), own, destination, prompt, "queued", now))
            return dict(state="queued")

    def finish(self, token: UUID, message_id: UUID, state: str):
        with self.transaction() as (db, _):
            result = db.execute("""UPDATE messages SET state=? WHERE id=? AND destination=? AND state IN ('claimed', ?)""",
                                (state, str(message_id), address(token), state))
            if not result.rowcount:
                raise ValueError("This request is not pending in this conversation.")
            return dict(state=state)
