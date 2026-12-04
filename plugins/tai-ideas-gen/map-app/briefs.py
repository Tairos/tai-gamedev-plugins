"""Project-relative phase briefs and their local visual references."""
import base64
import hashlib
import os
from pathlib import Path
import re
from tempfile import NamedTemporaryFile

from pydantic import BaseModel

FOLDERS = {"concept": "2- Concepts", "vision": "3- Visions", "direction": "Directions", "blueprint": "4- MVPs"}
LEGACY_FOLDERS = {"concept": "Concepts", "vision": "Visions", "blueprint": "MVPs"}


class ThemeImage(BaseModel):
    caption: str
    data_base64: str


def replace_bytes(path, content):
    with NamedTemporaryFile(dir=path.parent, delete=False) as tmp:
        staged = Path(tmp.name)
    try:
        staged.write_bytes(content)
        if path.exists():
            staged.chmod(path.stat().st_mode)
        staged.replace(path)
    finally:
        staged.unlink(missing_ok=True)


def markdown(record):
    parents = ", ".join(record["parents"]) or "Original premise"
    lines = [f"# {record['title']}", f"{record['id']} · Sources: {parents}", record["summary"]]
    if record.get("theme_images"):
        lines.append("## Theme references")
        for image in record["theme_images"]:
            caption = re.sub(r"([\\\[\]])", r"\\\1", " ".join(image["caption"].splitlines()))
            lines.append(f"![{caption}]({image['path']})")
    return ("\n\n".join(lines) + "\n").encode()


def write_brief(map_path, record, previous, images, rollback):
    root = map_path.parent
    if root.name in {"1- Sparks", "brainstorm", "assets"}:
        root = root.parent
    folder = root / FOLDERS[record["kind"]]
    if not re.fullmatch(r"[A-Za-z0-9_-]+", record["id"]):
        raise ValueError("This phase ID cannot be used as a filename.")
    filename = record["id"] + ".md"
    old_folder = LEGACY_FOLDERS.get(record["kind"])
    if previous and old_folder:
        old_file = root / old_folder / filename
        if previous.get("file") == os.path.relpath(old_file, map_path.parent):
            folder = old_file.parent
    brief = folder / filename

    def write(path, content, expected=None):
        if path.resolve() != path or not path.is_relative_to(root):
            raise ValueError("Phase output must stay inside the project.")
        old = path.read_bytes() if path.exists() else None
        if old == content:
            return
        if old is not None and old != expected:
            raise ValueError(f"Existing file has different content. Reconcile {path.name} before saving.")
        path.parent.mkdir(parents=True, exist_ok=True)
        replace_bytes(path, content)
        if old is None:
            rollback.callback(path.unlink, missing_ok=True)
        else:
            rollback.callback(replace_bytes, path, old)

    refs = record.setdefault("theme_images", []) if images else []
    for image in images:
        raw = base64.b64decode(image.data_base64, validate=True)
        if raw.startswith(b"\x89PNG\r\n\x1a\n"):
            ext = "png"
        elif raw.startswith(b"\xff\xd8\xff"):
            ext = "jpg"
        elif raw[:4] == b"RIFF" and raw[8:12] == b"WEBP":
            ext = "webp"
        else:
            raise ValueError("Supply a PNG, JPEG or WebP theme image.")
        if not image.caption.strip():
            raise ValueError("Caption each image with its theme or design decision.")
        filename = hashlib.sha256(raw).hexdigest()[:20] + "." + ext
        relative = f"images/{record['id']}/{filename}"
        write(folder / relative, raw)
        ref = dict(caption=image.caption.strip(), path=relative)
        if ref not in refs:
            refs.append(ref)
    write(brief, markdown(record), markdown(previous) if previous else None)
    record["file"] = os.path.relpath(brief, map_path.parent)
