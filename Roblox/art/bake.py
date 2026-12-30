"""Bake only Visitor from Cast.json via a local copy of the Studio place.

Use --luau to generate the Edit-mode command for a duplicate .rbxlx file.
Save that duplicate in Studio, then pass --from-place FILE to update the main
file. Only anchored parts and their model hierarchy are accepted.
"""
import argparse
import json
import os
from pathlib import Path
import re
import tempfile
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
WORLD = ROOT / "src/BuildWorld.luau"
CAST = ROOT / "art/Cast.json"
PLACE = ROOT / "NightDelivery.rbxlx"


def with_export(source, data):
    start = source.index("[==[", source.index("local function cast(world)")) + 4
    end = source.index("]==]", start)
    assert json.loads(source[start:end])["Courier"] == data["Courier"]
    return source[:start] + json.dumps(data, separators=(",", ":")) + source[end:]


def command(source):
    start = source.index("local function cast(world)")
    end = source.index("cast(workspace.Seversk)", start) + len("cast(workspace.Seversk)")
    block = source[start:end]
    assert block.count("assert(stage.Courier and stage.Visitor)") == 1
    return ('assert(not game:GetService("RunService"):IsRunning())\n'
            'assert(workspace.Seversk:FindFirstChild("Visitor"))\n'
            + block.replace(" local stage={}", " src.Courier=nil\n local stage={}")
              .replace("assert(stage.Courier and stage.Visitor)", "assert(stage.Visitor)")
            + '\nreturn #workspace.Seversk.Visitor:GetDescendants()')


def visitor(xml):
    key = '<string name="Name">Visitor</string>'
    assert xml.count(key) == 1
    start = xml.rindex('<Item class="Model"', 0, xml.index(key))
    depth = 0
    for m in re.finditer(r'<Item |</Item>', xml[start:]):
        depth += 1 if m[0] == '<Item ' else -1
        if not depth:
            return xml[start:start+m.end()]
    raise ValueError("Malformed Visitor tree")


def replace_actor(original, duplicate, data):
    model = visitor(duplicate)
    obj = ET.fromstring(model)
    assert obj.findtext("Properties/string[@name='Name']") == "Visitor"
    parts = obj.findall("Item")
    assert len(parts) == len(data["Visitor"]) == 27
    assert {p.findtext("Properties/string[@name='Name']") for p in parts} == set(data["Visitor"])
    assert all(p.get("class") == "Model" and p.find("Item") is not None for p in parts)
    for p in obj.findall("Item/Item"):
        assert p.get("class") == "Part" and p.find("Item") is None
        assert p.findtext("Properties/bool[@name='Anchored']") == "true"
        for k in ("CanCollide", "CanTouch", "CanQuery"):
            assert p.findtext(f"Properties/bool[@name='{k}']") == "false"
    result = original.replace(visitor(original), model, 1)
    ids = re.findall(r'<Item class="[^"]+" referent="([^"]+)"', result)
    assert len(ids) == len(set(ids))
    assert set(re.findall(r'<Ref [^>]+>(RBX[^<]+)</Ref>', result)) <= set(ids)
    ET.fromstring(result)
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    action = parser.add_mutually_exclusive_group(required=True)
    action.add_argument("--luau", action="store_true")
    action.add_argument("--from-place", type=Path)
    action.add_argument("--check", action="store_true")
    args = parser.parse_args()
    data = json.loads(CAST.read_bytes())
    original = WORLD.read_text(encoding="utf-8")
    source = with_export(original, data)
    if args.luau:
        print(command(source))
    elif args.check:
        assert source == original, "Outdated BuildWorld export"
        print("BuildWorld matches Cast.json")
    else:
        assert args.from_place.resolve() != PLACE
        before = PLACE.read_bytes()
        result = replace_actor(before.decode(), args.from_place.read_bytes().decode(), data)
        with tempfile.NamedTemporaryFile(dir=ROOT, delete=False) as tmp:
            tmp.write(result.encode())
        try:
            if PLACE.read_bytes() != before:
                raise RuntimeError("The place changed during bake")
            os.replace(tmp.name, PLACE)
            WORLD.write_bytes(source.encode())
        finally:
            Path(tmp.name).unlink(missing_ok=True)
        print("Baked Visitor and updated BuildWorld")


if __name__ == "__main__":
    main()
