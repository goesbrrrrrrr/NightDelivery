"""Instrument the current Luau sources only in isolated, non-shipping copies."""
from pathlib import Path
import argparse
import sys

BASE = Path(__file__).resolve().parent
sys.path.insert(0, str(BASE.parent))
import build


def instrument(name, realtime=False):
    parts = name.startswith("parts-")
    if parts:
        name = name.removeprefix("parts-")
    src = build.scripts(False)["Client"]
    template = "finalrun" if name == "gearweek" else name
    case = (BASE / (template + ".luau")).read_text(encoding="utf-8")
    if name in ("lens", "steps", "floorlens", "occlusion"):
        cloud = (BASE / "vertices.luau").read_text(encoding="utf-8")
        case = case.replace(" -- JOINT CLOUD\n", cloud + "\n")
    if name == "limbs":
        exporter = (BASE / "poses.luau").read_text(encoding="utf-8")
        prologue, rest = exporter.split("-- BEGIN CLIPS")
        _, epilogue = rest.split("-- END CLIPS")
        case = prologue + "\n" + case + "\n" + epilogue
    if name == "gearweek":
        assert case.count("local kitRun=false") == 1
        case = case.replace("local kitRun=false", "local kitRun=true")
    case = case.replace("-- DRIVER", (BASE / "driver.luau").read_text(encoding="utf-8"))
    scale = 3 if template == "finalrun" and not realtime else 1
    changes = [
        ("local function axis(a,b) return (keys[a]:GetState() and 1 or 0)-(keys[b]:GetState() and 1 or 0) end",
         "local held={} local function axis(a,b) return (held[a] and 1 or 0)-(held[b] and 1 or 0) end"),
        ("keys.Space:GetState()", "held.Space"),
        ("keys.Q:GetState()", "held.Q"),
        ("keys.LeftShift:GetState()", "held.LeftShift"),
        ("local mouse=UIS:GetMouseDelta()*H.sensitivity", "local mouse=Vector2.zero"),
        ("UIS.MouseIconEnabled=modal~=nil or passage.focus~=nil", ""),
        ("UIS.MouseBehavior=(modal or passage.focus) and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter", ""),
        ("context.Enabled=not UIS:GetFocusedTextBox()", "context.Enabled=false"),
        ("context.Enabled=true", "context.Enabled=false"),
        ("time=now,volume=H.volume", "time=now,volume=0"),
        ("UIS.WindowFocusReleased:Connect(autoPause)", ""),
        ('game:GetService("GuiService").MenuOpened:Connect(autoPause)', ""),
        ("H.onpress=press", "H.onpress=function() end"),
        ("if used or busy or modal or scenes.running then return end", "if true then return end"),
    ]
    if scale > 1:
        changes.extend([
            ("local dt=math.min(delta,.06)", f"local dt=math.min(delta*{scale},.06)"),
            ("if driving then dt=math.max(dt,math.min(delta,.12)) end", ""),
        ])
    for old, new in changes:
        assert src.count(old) == 1, old
        src = src.replace(old, new, 1)
    if name in {"dress", "showroom"}:
        from build_showcase import rehearse
        src = rehearse(src)
    measure = template == "finalrun" and realtime
    if measure:
        timing = (BASE / "Intervals.luau").read_text(encoding="utf-8")
        assert case.count("-- REALTIME METRICS") == 1
        case = case.replace("-- REALTIME METRICS", timing)
    if name in {"profile", "transitions"} or measure:
        scope = 'Run:BindToRenderStep("NightDelivery",Enum.RenderPriority.Camera.Value+5,render)'
        assert src.count(scope) == 1
        src = src.replace(scope, "")
        case = case.replace("-- BIND RENDER", scope)
    if name in {"mix", "liftmovie"}:
        src = "local monitorGain=0\n" + src.replace("time=now,volume=0", "time=now,volume=monitorGain")
    if parts:
        # Only the local client loses its data source. This exercises the
        # actual protected fallback without changing the saved hierarchy.
        src = ('game:GetService("ReplicatedStorage"):WaitForChild("Sculpt1").Name="Fixture_Sculpt1"\n'
               + src + '\nassert(town.Visitor:GetAttribute("Detail")=="Parts","expected fallback")\nassert(not town.Courier:FindFirstChild("Uniform",true),"unexpected uniform meshes")\n')
    return 'assert(game:GetService("RunService"):IsStudio())\n' + src + "\n" + case


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("case", choices=["finalrun", "gearweek", "branches", "sightings", "edgecases", "gallery", "shopping", "profile", "transitions", "mix", "interface", "encounters", "haunt", "huntgallery", "poses", "limbs", "steps", "lens", "floorlens", "occlusion", "mesh", "staging", "pane", "dress", "showroom", "viewpoint", "roadside", "ignition", "lift", "panel", "liftview", "liftmovie", "fog", "driving"])
    parser.add_argument("--realtime", action="store_true", help="Use the normal simulation clock on full routes")
    parser.add_argument("--parts", action="store_true", help="Simulate unavailable mesh data locally")
    args = parser.parse_args()
    if args.parts and args.case in ("mesh","staging"):
        parser.error("These cases require editable meshes")
    if args.realtime and args.case not in ("finalrun", "gearweek"):
        parser.error("--realtime only applies to finalrun and gearweek")
    sources = build.scripts()
    name = "parts-" + args.case if args.parts else args.case
    sources["Client"] = instrument(name, args.realtime)
    text = build.render(build.PLACE.read_text(encoding="utf-8"), sources)
    build.validate(text, sources)
    target = BASE / ("QA_ONLY_" + name + ("_realtime" if args.realtime else "") + ".rbxlx")
    with target.open("x", encoding="utf-8", newline="\n") as out:
        out.write(text)
    print(target)


if __name__ == "__main__":
    main()
