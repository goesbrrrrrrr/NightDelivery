"""Build the portable character turntable. Standard library only, no CDN."""
import argparse
import base64
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ART = HERE.parent / "art"
OUTPUT = HERE.parent / "Monster.html"
sys.path.insert(0, str(HERE.parent))
from art.anatomy import packed
from art.encode_reel import signature


def encode(value):
    return json.dumps(value, separators=(",", ":"), ensure_ascii=False).replace("</", "<\\/")


def build(art=ART):
    data = json.loads((ART / "VisitorClips.json").read_bytes())
    actor = json.loads((art / "Sculpt.json").read_bytes())
    joints = data["joints"]
    assert set(actor) == set(joints) and len(joints) == 27
    assert data["fps"] == 30
    samples = []
    for take in data["clips"]:
        assert len(take["keys"]) > 1
        for row in take["keys"]:
            assert len(row) == len(joints) * 6 and all(type(n) is int for n in row)
            samples.append([len(samples) + 1, {name: row[6*i:6*i+6] for i, name in enumerate(joints)}])
    # Keep the MP4 self-contained and defer video initialization until B.
    film = (art / "Motion.mp4").read_bytes()
    assert film[4:8] == b"ftyp" and 0 < film.find(b"moov") < film.find(b"mdat")
    data["film"] = base64.b64encode(film).decode("ascii")
    data["foley"] = base64.b64encode((ART/"Foley.mp3").read_bytes()).decode("ascii")
    data["surface"] = packed(art / "Sculpt.json")
    # Still frames come from the same Studio verification set as the report.
    # Inline them so the album works with file:// and offline copies.
    data["scenes"] = json.loads((HERE / "scenes.json").read_bytes())
    for scene in data["scenes"]:
        for panel in scene["panels"]:
            assert panel[0].isalnum()
            clip = panel[3] if len(panel) > 3 else scene["shot"]
            position = panel[4] if len(panel) > 4 else scene["index"]
            keys = next(t["keys"] for t in data["clips"] if t["id"] == clip)
            assert 0 <= position < len(keys)
            jpg = (HERE.parent / "test" / "Views" / (panel[0] + ".jpg")).read_bytes()
            assert jpg.startswith(b"\xff\xd8") and jpg.endswith(b"\xff\xd9")
            panel[0] = base64.b64encode(jpg).decode("ascii")
    template = (HERE / "viewer.html").read_text(encoding="utf-8")
    styles = "\n".join((HERE / name).read_text(encoding="utf-8") for name in ("viewer.css", "album.css", "cinema.css"))
    page = template.replace("/*STYLE*/", styles)
    script = (HERE / "model.js").read_text(encoding="utf-8") + "\n" + (HERE / "ui.js").read_text(encoding="utf-8")
    script = script.replace("/*ALBUM*/", (HERE / "album.js").read_text(encoding="utf-8"))
    script = script.replace("/*CINEMA*/", (HERE / "cinema.js").read_text(encoding="utf-8"))
    page = page.replace("/*SCENE*/", "const asset=" + encode(data) + ";\n" + script)
    return page.encode(), samples


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--preview", type=Path, help="Build a draft alongside staging Blender exports")
    parser.add_argument("--sync-poses", action="store_true", help="Update the editable Blender action")
    args = parser.parse_args()
    if args.preview:
        OUTPUT = args.preview / "Monster.html"
    html, poses = build(args.preview or ART)
    path = ART / "Poses.json"
    if args.sync_poses:
        current = json.loads(path.read_bytes())
        current["Visitor"] = poses
        path.write_bytes(encode(current).encode())
    if args.check:
        if not args.preview:
            clip_id = signature(json.loads((ART / "VisitorClips.json").read_bytes()))
            assert clip_id.encode() in (ART / "Motion.mp4").read_bytes(), "Rebuild Motion.mp4 from the current animation keys"
        assert OUTPUT.read_bytes() == html
        assert json.loads(path.read_bytes())["Visitor"] == poses
    else:
        OUTPUT.write_bytes(html)
    print(f"{OUTPUT.name}: {len(poses)} frames, {len(html)} bytes")
