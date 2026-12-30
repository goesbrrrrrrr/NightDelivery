"""Embed src/*.luau in a local Night Delivery place without rebuilding the art."""
import argparse
import os
from pathlib import Path
import re
import tempfile
import uuid
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parent
PLACE = ROOT / "NightDelivery.rbxlx"
SCRIPT = re.compile(r'<Item class="(ModuleScript|LocalScript|Script)" [^>]+>\s*<Properties>.*?</Properties>', re.S)
SOURCE = re.compile(r'(<ProtectedString name="Source"><!\[CDATA\[)(.*?)(\]\]></ProtectedString>)', re.S)
PARENTS = {"Client": "StarterPlayerScripts", "Server": "ServerScriptService", "Checkpoints": "ServerScriptService"}


def scripts(include_sculpt=True):
    sources = {f.stem: f.read_text(encoding="utf-8").rstrip() + "\n"
               for f in sorted((ROOT / "src").glob("*.luau")) if f.stem != "BuildWorld"}
    if include_sculpt:
        from art.anatomy import modules
        sources.update(modules())
    return sources


def render(text, sources):
    """Preserve everything outside the selected script bodies, including object IDs."""
    found = set()

    def replace(match):
        item = match[0]
        name = ET.fromstring(item + "</Item>").findtext("Properties/string[@name='Name']")
        if name not in sources:
            return item
        if name in found or not SOURCE.search(item) or "]]>" in sources[name]:
            raise ValueError(f"Ambiguous or unsupported source for {name}")
        found.add(name)
        return SOURCE.sub(lambda m: m[1] + sources[name] + m[3], item, count=1)

    text = SCRIPT.sub(replace, text)
    if not {"Client", "Server", "Story"}.issubset(found):
        raise ValueError("Expected the original Night Delivery scripts")
    for name in sorted(sources.keys() - found):
        parent = PARENTS.get(name, "ReplicatedStorage")
        pos = text.index("</Properties>", text.index(f'<Item class="{parent}"')) + len("</Properties>")
        uid = uuid.uuid5(uuid.NAMESPACE_URL, f"NightDelivery/{parent}/{name}")
        if not name.isidentifier() or "]]>" in sources[name]:
            raise ValueError(name)
        script = f'''
        <Item class="ModuleScript" referent="RBX{uid.hex.upper()}">
            <Properties>
                <ProtectedString name="Source"><![CDATA[{sources[name]}]]></ProtectedString>
                <string name="ScriptGuid">{{{str(uid).upper()}}}</string>
                <string name="Name">{name}</string>
            </Properties>
        </Item>'''
        text = text[:pos] + script + text[pos:]
    return text


def validate(text, sources):
    actual = {}
    root = ET.fromstring(text)
    for service in root.iter("Item"):
        for item in service.findall("Item"):
            cls = item.get("class")
            if cls not in ("ModuleScript", "LocalScript", "Script"):
                continue
            name = item.findtext("Properties/string[@name='Name']")
            if name in sources:
                assert service.get("class") == PARENTS.get(name, "ReplicatedStorage"), name
                assert cls == {"Client": "LocalScript", "Server": "Script"}.get(name, "ModuleScript"), name
                assert name not in actual, name
                actual[name] = item.findtext("Properties/ProtectedString[@name='Source']")
    assert actual == sources, [n for n in sources if sources[n] != actual.get(n)]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verify without modifying the place")
    parser.add_argument("--output", type=Path, default=PLACE)
    args = parser.parse_args()
    sources = scripts()
    if args.check:
        validate(args.output.read_text(encoding="utf-8"), sources)
    else:
        original = PLACE.read_bytes()
        result = render(original.decode("utf-8"), sources)
        validate(result, sources)
        if args.output.resolve() == PLACE and PLACE.read_bytes() != original:
            raise RuntimeError("The place changed during build")
        with tempfile.NamedTemporaryFile(dir=args.output.parent, delete=False) as tmp:
            tmp.write(result.encode("utf-8"))
        try:
            os.replace(tmp.name, args.output)
        finally:
            Path(tmp.name).unlink(missing_ok=True)
    print(f"{args.output.name}: {len(sources)} scripts verified")


if __name__ == "__main__":
    main()
