"""Build the separate, playable Studio-only scene selector from the game.

The production place is a read-only input. No test harness, hidden key or
save API is added to the main game. The rehearsal never uses the dispatcher.
"""
import argparse
from pathlib import Path
import os
import sys
import tempfile

BASE = Path(__file__).resolve().parent
sys.path.insert(0, str(BASE.parent))
import build

TARGET = BASE.parent / "Smenchik.rbxlx"
GUARD = 'assert(game:GetService("RunService"):IsStudio(), "Local Studio preview only")\n'


def rehearse(src):
    body, last = src.rstrip().rsplit("\n", 1)
    assert last == "loadGame()"
    body = body.replace("R   отказ", "R   заново").replace("R   Отказ", "R   Заново")
    return GUARD + body + "\n" + (BASE / "Showcase.luau").read_text(encoding="utf-8").rstrip() + "\n"


def scripts(include_sculpt=True):
    data = build.scripts(include_sculpt)
    data["Client"] = rehearse(data["Client"])
    data["Server"] = GUARD + 'game:GetService("Players").CharacterAutoLoads=false\n'
    return data


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    sources = scripts()
    original = build.PLACE.read_bytes()
    data = build.render(original.decode("utf-8"), sources)
    build.validate(data, sources)
    assert TARGET.resolve() != build.PLACE.resolve()
    if args.check:
        assert TARGET.read_bytes() == data.encode("utf-8"), "Rebuild the Studio showcase"
    else:
        if TARGET.exists():
            if TARGET.is_symlink() or GUARD.encode("utf-8") not in TARGET.read_bytes():
                raise RuntimeError("The target is not a generated showcase")
        with tempfile.NamedTemporaryFile(dir=TARGET.parent, delete=False) as f:
            f.write(data.encode("utf-8"))
        try:
            os.replace(f.name, TARGET)
        finally:
            Path(f.name).unlink(missing_ok=True)
    assert build.PLACE.read_bytes() == original
    print(TARGET.name, "14 playable entries, Studio only")


if __name__ == "__main__":
    main()
