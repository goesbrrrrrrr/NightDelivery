"""Pack the Blender sculpt into the same local stream for Studio and the turntable.
All little endian. Joints use the same local coordinates as Cast.json.
"""
from pathlib import Path
import base64
import json
import struct

SCULPT = Path(__file__).with_name("Sculpt.json")
CHUNK = 146000


def packed(path=SCULPT):
    rig = json.loads(path.read_bytes())
    assert len(rig) == 27
    return stream(rig)


def courier():
    # Keep stitched details, the package and all material-specific boxes
    # as authored. Replace only the redundant wedge pairs on the clothing.
    src = json.loads(SCULPT.with_name("Cast.json").read_bytes())["Courier"]
    data = {}
    for key, (pivot, objects) in src.items():
        if key == "Case":
            continue
        parts = []
        for obj in objects:
            if len(obj) == 4:
                name, color, pts, tris = obj
                parts.append((name, color[:6] + "c", pts, tris, [200] * len(pts)))
        assert parts
        data[key] = (pivot, parts)
    assert len(data) == 13
    return stream(data)


def stream(rig):
    raw = bytearray(b"ND4")
    raw.append(len(rig))
    for joint, (origin, parts) in sorted(rig.items()):
        key = joint.encode("ascii")
        raw.append(len(key))
        raw.extend(key)
        raw.extend(struct.pack("<H", len(parts)))
        for name, color, pts, tris, shade in parts:
            assert len(color) in (6, 7) and pts and tris
            raw.extend(bytes.fromhex(color[:6]))
            raw.extend(struct.pack("<BHH", {"*": 1, "w": 2, "t": 3, "c": 4}.get(color[6:], 0), len(pts), len(tris)))
            assert len(shade)==len(pts) and len(pts)<60000 and len(tris)<20000
            for pt,ao in zip(pts,shade):
                raw.extend(struct.pack("<hhhB", *(round(v * 8000) for v in pt),ao))
            for tri in tris:
                assert len(tri) == 3 and min(tri) >= 1 and max(tri) <= len(pts)
                raw.extend(struct.pack("<HHH", *(i - 1 for i in tri)))
    return base64.b64encode(raw).decode("ascii")


def modules():
    encoded = packed()
    sources = {f"Sculpt{i // CHUNK + 1}": "return [=[" + encoded[i:i + CHUNK] + "]=]\n"
               for i in range(0, len(encoded), CHUNK)}
    sources["CourierSurface"] = "return [=[" + courier() + "]=]\n"
    return sources
