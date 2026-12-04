# /// script
# requires-python = ">=3.10"
# dependencies = ["mcp==1.30.0"]
# ///
"""Serve one project's existing map over MCP. Start with --help for options."""
import argparse
from contextlib import ExitStack
from copy import deepcopy
from briefs import ThemeImage, write_brief
from graphlib import TopologicalSorter
import hashlib
import json
from pathlib import Path
import re
import tempfile
from typing import Any, Literal

from mcp.server.fastmcp import FastMCP
from uuid import UUID

from routing import Mailboxes
from pydantic import BaseModel, Field

ASSETS = Path(__file__).resolve().parents[1] / "skills/discover/assets"
URI = "ui://tai-ideas-gen/spark-map-v3.html"
DATA = re.compile(r"""<script\b(?=[^>]*\bid=["']map-data["'])[^>]*>(.*?)</script\s*>""", re.I | re.S)
Status = Literal["exploring", "liked", "parked", "unliked"]


class Spark(BaseModel):
    title: str = Field(min_length=1)
    parents: list[str]
    author: Literal["assistant", "user"]
    techniques: list[str] = Field(default_factory=list)
    tags: list[str] = Field(default_factory=list)


def create_server(path: Path, port: int):
    server = FastMCP("TAI Ideas Gen", host="127.0.0.1", port=port, stateless_http=True,
                     json_response=True, instructions="Use read_map before edits. For branches read the selected parents and their feedback, generate distinct one-line sparks, then call add_sparks with their parent IDs. For questions, discuss in chat.")
    def transaction(change=None, expected=None, known=None, *, phase_files=False):
        # Tools run synchronously inside this process. A directory lock also
        # serializes stdio and HTTP servers pointed at the same project.
        import fcntl
        with path.with_name("." + path.name + ".lock").open("a") as lock, ExitStack() as rollback:
            fcntl.flock(lock, fcntl.LOCK_EX if change else fcntl.LOCK_SH)
            source = path.read_bytes()
            html = source.decode("utf-8")
            revision = hashlib.sha256(source).hexdigest()
            if known == revision:
                return {"revision": revision}
            match = DATA.search(html)
            if not match or DATA.search(html, match.end()):
                raise ValueError("Expected one map-data script.")
            data = json.loads(match[1])
            ideas = data["ideas"]
            records = {n["id"]: n for n in ideas}
            graph = {key: n["parents"] for key, n in records.items()}
            if len(records) != len(ideas) or any(p not in records for ps in graph.values() for p in ps):
                raise ValueError("Duplicate IDs or missing parents in the project map.")
            tuple(TopologicalSorter(graph).static_order())
            if change:
                if revision != expected:
                    raise ValueError("Map changed. Read the latest map and review before retrying.")
                if phase_files:
                    change(data, records, rollback)
                else:
                    change(data, records)
                encoded = json.dumps(data, ensure_ascii=False, indent=2).replace("<", "\\u003c")
                updated = (html[:match.start(1)] + encoded + html[match.end(1):]).encode()
                with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as tmp:
                    tmp_path = Path(tmp.name)
                try:
                    tmp_path.write_bytes(updated)
                    tmp_path.chmod(path.stat().st_mode)
                    tmp_path.replace(path)
                finally:
                    tmp_path.unlink(missing_ok=True)
                rollback.pop_all()
                revision = hashlib.sha256(updated).hexdigest()
            return {"revision": revision, "map": data}

    mailboxes = Mailboxes(path)
    view_only = {"ui": {"visibility": ["app"]}}

    @server.tool(meta=view_only)
    def poll_conversations(token: UUID, label: str) -> dict[str, Any]:
        """Announce this open map view and collect its next addressed request."""
        return mailboxes.poll(token, label)

    @server.tool(meta=view_only)
    def route_request(token: UUID, destination: str, message_id: UUID, prompt: str) -> dict[str, Any]:
        """Queue a user-submitted prompt for exactly one open conversation."""
        return mailboxes.enqueue(token, destination, message_id, prompt)

    @server.tool(meta=view_only)
    def report_delivery(token: UUID, message_id: UUID, state: Literal["accepted", "unconfirmed"]) -> dict[str, Any]:
        """Report whether this view's host acknowledged the conversation message."""
        return mailboxes.finish(token, message_id, state)

    @server.resource(URI, mime_type="text/html;profile=mcp-app")
    def map_view() -> str:
        # Serve trusted UI code even when a project uses an older renderer.
        html = (ASSETS / "map.html").read_text()
        script = Path(__file__).with_name("controls.js").read_text()
        return html.replace("<!-- connected-map -->", "<script>" + script + "</script>")

    @server.tool(meta={"ui": {"resourceUri": URI}})
    def open_map() -> dict[str, Any]:
        """Open this project's interactive spark map in the conversation."""
        return transaction()

    @server.tool()
    def read_map(known_revision: str = "") -> dict[str, Any]:
        """Read the current sparks, parents, feedback and revision. With a matching revision return only the revision."""
        return transaction(known=known_revision)

    @server.tool()
    def edit_spark(spark_id: str, revision: str, feedback: str = "", status: Status | None = None) -> dict[str, Any]:
        """Save the user's feedback and/or explicit disposition on one existing spark."""
        def edit(data, records):
            spark = records[spark_id]
            if status is None and not feedback.strip():
                raise ValueError("Choose a status or enter feedback.")
            if status is not None:
                spark["status"] = status
            if feedback.strip():
                spark.setdefault("feedback", []).append({"text": feedback.strip(), "attribution": "User — feedback"})
        return transaction(edit, revision)

    @server.tool()
    def add_sparks(sparks: list[Spark], revision: str) -> dict[str, Any]:
        """Append new one-line sparks atomically. Use both parent IDs for combinations, [] for roots. Record only techniques actually used."""
        def add(data, records):
            if not sparks:
                raise ValueError("Supply at least one spark.")
            number = max((int(k[1:]) for k in records if re.fullmatch(r"S[0-9]+", k)), default=0)
            for spark in sparks:
                title = spark.title.strip()
                if not title or len(title.splitlines()) != 1 or len(set(spark.parents)) != len(spark.parents) or any(p not in records for p in spark.parents):
                    raise ValueError("Each spark needs one line and distinct, existing parent IDs.")
                number += 1
                item = dict(spark.model_dump(), id=f"S{number}", kind="spark", status="exploring",
                            title=title, summary=title, file="", feedback=[])
                data["ideas"].append(item)
            if not records and not data.get("premise"):
                data["premise"] = " ".join(s.title.strip() for s in sparks if not s.parents)
        return transaction(add, revision)
    @server.tool()
    def save_phase(kind: Literal["concept", "vision", "blueprint", "direction"], title: str, summary: str,
                   parents: list[str], author: Literal["assistant", "user"], revision: str,
                   idea_id: str | None = None, theme_images: list[ThemeImage] | None = None) -> dict[str, Any]:
        """Save the complete Define, Develop or Deliver brief. Supply idea_id to revise its title and brief."""
        phase = "vision" if kind == "direction" else kind
        def save(data, records, rollback):
            if not title.strip() or not summary.strip():
                raise ValueError("Supply a title and the complete phase brief.")
            if len(set(parents)) != len(parents) or any(p not in records for p in parents):
                raise ValueError("Use distinct, existing parent IDs.")
            if idea_id is None:
                prefix = {"concept": "C", "vision": "V", "blueprint": "MVP-"}[phase]
                numbers = (int(k.removeprefix(prefix)) for k in records if re.fullmatch(prefix + r"[0-9]+", k))
                record = dict(id=f"{prefix}{max(numbers, default=0) + 1}", kind=phase, parents=parents,
                              author=author, status="exploring", feedback=[], file="")
                data["ideas"].append(record)
            else:
                record = records.get(idea_id)
                if not record or ("vision" if record["kind"] == "direction" else record["kind"]) != phase or record["parents"] != parents:
                    raise ValueError("Revisions must identify an existing record with the same phase and parents.")
            previous = deepcopy(record) if idea_id else None
            record.update(title=title.strip(), summary=summary.strip())
            write_brief(path, record, previous, theme_images or [], rollback)
        return transaction(save, revision, phase_files=True)
    return server


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--map", type=Path, required=True, help="Existing project map.html")
    parser.add_argument("--transport", choices=["stdio", "streamable-http"], default="stdio")
    parser.add_argument("--port", type=int, default=8765)
    args = parser.parse_args()
    path = args.map.resolve(strict=True)
    if path == ASSETS / "map.html":
        parser.error("Choose a project map created with init.")
    create_server(path, args.port).run(transport=args.transport)
