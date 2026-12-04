"""Integration test using the real MCP client and a temporary project."""
import asyncio
import base64
import json
from pathlib import Path
import sys
import tempfile
import unittest
from uuid import uuid4
from unittest.mock import patch

from routing import Mailboxes

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client
from server import ASSETS, DATA, URI


class MapTest(unittest.IsolatedAsyncioTestCase):
    def test_addressed_delivery_across_connectors(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "map.html"
            first, second = Mailboxes(path), Mailboxes(path)
            chat, claude, other = (uuid4() for _ in range(3))
            first.poll(chat, "ChatGPT")
            target = second.poll(claude, "Claude")["own"]
            second.poll(other, "Claude")
            message = uuid4()
            self.assertEqual(len(first.poll(chat, "ChatGPT")["destinations"]), 3)
            for _ in range(2):
                first.enqueue(chat, target, message, "Branch S2")
            self.assertIsNone(first.poll(chat, "ChatGPT")["incoming"])
            self.assertIsNone(second.poll(other, "Claude")["incoming"])
            self.assertEqual(second.poll(claude, "Claude")["incoming"],
                             {"id": str(message), "prompt": "Branch S2"})
            self.assertIsNone(second.poll(claude, "Claude")["incoming"])
            with self.assertRaises(ValueError):
                second.finish(other, message, "accepted")
            second.finish(claude, message, "accepted")
            self.assertEqual(first.poll(chat, "ChatGPT")["receipts"][0]["state"], "accepted")
            first.enqueue(chat, target, uuid4(), "Question about S2")
            with patch("routing.time.time", return_value=2**34):
                self.assertIsNone(second.poll(claude, "Claude")["incoming"])
                with self.assertRaisesRegex(ValueError, "unavailable"):
                    first.enqueue(chat, target, uuid4(), "test")

    async def test_project_workflow(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "1- Sparks" / "map.html"
            path.parent.mkdir()
            original = (ASSETS / "map.html").read_text().replace("<!-- connected-map -->", "<!-- legacy -->")
            path.write_text(original)
            params = StdioServerParameters(command=sys.executable, args=[
                str(Path(__file__).with_name("server.py")), "--map", str(path)])
            async with stdio_client(params) as streams, ClientSession(*streams) as client:
                await client.initialize()
                descriptor = next(t for t in (await client.list_tools()).tools if t.name == "open_map")
                self.assertEqual(descriptor.meta["ui"]["resourceUri"], URI)
                widget = (await client.read_resource(URI)).contents[0]
                self.assertEqual(widget.mimeType, "text/html;profile=mcp-app")
                self.assertIn("ui/initialize", widget.text)

                async def call(name, **args):
                    result = await client.call_tool(name, args)
                    self.assertFalse(result.isError, result.content)
                    return result.structuredContent

                empty = await call("open_map")
                parents = await call("add_sparks", revision=empty["revision"], sparks=[
                    {"title": title, "parents": [], "author": "user"} for title in ["Dream city", "Tidal clocks"]])
                edit = dict(revision=parents["revision"], spark_id="S1", feedback="Keep </script> strange.", status="liked")
                responses = await asyncio.gather(*(client.call_tool("edit_spark", edit) for _ in range(2)))
                self.assertEqual(sum(r.isError for r in responses), 1)
                current = await call("read_map")
                self.assertEqual(current["map"]["ideas"][0]["status"], "liked")
                self.assertEqual(len(current["map"]["ideas"][0]["feedback"]), 1)
                child = dict(title="The city dreams at low tide.", parents=["S1","S2"], author="assistant")
                bad = await client.call_tool("add_sparks", {"revision":current["revision"], "sparks":[child, dict(child, parents=["missing"])]})
                self.assertTrue(bad.isError)
                final = await call("add_sparks", sparks=[child], revision=current["revision"])
                self.assertEqual(final["map"]["ideas"][-1]["parents"], ["S1","S2"])
                self.assertEqual(len(final["map"]["ideas"]), 3)
                self.assertEqual(await call("read_map", known_revision=final["revision"]), {"revision": final["revision"]})
                parent = "S3"
                for kind, expected in [("concept", "C1"), ("vision", "V1"), ("blueprint", "MVP-1")]:
                    args = dict(kind=kind, title="Night gardener", summary="Choice\nOutcome", author="assistant", parents=[parent])
                    if kind == "vision":
                        png = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jC90AAAAASUVORK5CYII="
                        args["theme_images"] = [dict(caption="Moon garden", data_base64=png)]
                    final = await call("save_phase", **args, revision=final["revision"])
                    phase = final["map"]["ideas"][-1]
                    self.assertEqual((phase["id"], phase["kind"], phase["parents"]), (expected, kind, [parent]))
                    final = await call("save_phase", **dict(args, summary="Revised brief"), idea_id=expected,
                                       revision=final["revision"])
                    self.assertEqual(final["map"]["ideas"][-1]["summary"], "Revised brief")
                    folder = {"concept":"2- Concepts", "vision":"3- Visions", "blueprint":"4- MVPs"}[kind]
                    self.assertEqual(phase["file"], f"../{folder}/{expected}.md")
                    brief = path.parent / phase["file"]
                    self.assertIn("Revised brief", brief.read_text())
                    if kind == "vision":
                        image = phase["theme_images"][0]["path"]
                        self.assertIn(f"![Moon garden]({image})", brief.read_text())
                        self.assertEqual((brief.parent / image).read_bytes(), base64.b64decode(png))
                    parent = expected
                self.assertEqual(len(final["map"]["ideas"]), 6)
                saved = path.read_text()
                self.assertEqual(json.loads(DATA.search(saved)[1]), final["map"])
                self.assertEqual(DATA.sub("DATA", saved), DATA.sub("DATA", original))

                next_scope = await call("save_phase", kind="blueprint", title="Second prototype",
                                        summary="Another scope", parents=["V1"], author="user", revision=final["revision"])
                scope = next_scope["map"]["ideas"][-1]
                self.assertEqual(scope["id"], "MVP-2")
                self.assertEqual(scope["file"], "../4- MVPs/MVP-2.md")
                self.assertTrue((path.parent / scope["file"]).is_file())

                # An older project's existing brief and images stay together on revision.
                legacy = final["map"]["ideas"][-2]
                legacy["kind"] = "direction"
                legacy["id"] = "D1"
                legacy["file"] = "../Directions/D1.md"
                final["map"]["ideas"][-1]["parents"] = ["D1"]
                (Path(directory) / "3- Visions").rename(Path(directory) / "Directions")
                old_file = Path(directory) / "Directions" / "V1.md"
                legacy_file = old_file.with_name("D1.md")
                legacy_file.write_text(old_file.read_text().replace("V1 · Sources", "D1 · Sources"))
                path.write_text(DATA.sub(lambda m: m[0].replace(m[1], json.dumps(final["map"]).replace("<", "\\u003c")), saved))
                current = await call("read_map")
                result = await call("save_phase", kind="vision", idea_id="D1", parents=legacy["parents"],
                                    author="assistant", title="Updated vision", summary="Legacy revision",
                                    revision=current["revision"])
                self.assertEqual(result["map"]["ideas"][-2]["file"], "../Directions/D1.md")
                self.assertIn("Legacy revision", legacy_file.read_text())
                self.assertTrue((legacy_file.parent / legacy["theme_images"][0]["path"]).is_file())


if __name__ == "__main__":
    unittest.main()
