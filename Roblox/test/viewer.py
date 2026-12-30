"""Smoke-test the self-contained preview with a local Chromium browser."""
from __future__ import annotations

import argparse
import html as markup
import os
from pathlib import Path
import shutil
import subprocess
import tempfile


HERE = Path(__file__).resolve().parent
PROJECT = HERE.parent
DEFAULT = PROJECT / "Monster.html"


def chrome():
    for name in ("chromium", "chromium-browser", "google-chrome", "chrome", "msedge"):
        if result := shutil.which(name):
            return result
    for root in ("PROGRAMFILES", "PROGRAMFILES(X86)", "LOCALAPPDATA"):
        if root not in os.environ:
            continue
        for app in ("Google/Chrome/Application/chrome.exe", "Microsoft/Edge/Application/msedge.exe"):
            path = Path(os.environ[root]) / app
            if path.is_file():
                return str(path)
    return "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"


def run(browser, page, samples, photos):
    code = (HERE / "viewer.spec.js").read_text(encoding="utf-8")
    page = page.replace("</head>", """<script>
    window.issues=[];
    window.addEventListener('error',e=>issues.push(e.message+" @"+e.lineno));
    window.addEventListener('unhandledrejection',e=>issues.push(e.reason));
    </script></head>""")
    page = page.replace("</body>", """<script>
    """ + code + """
    function reply(report){parent.postMessage(String(report),'*')}
    checkViewer().then(reply,e=>reply(String(e)+' '+e.stack));
    </script></body>""")
    good = True
    with tempfile.TemporaryDirectory(prefix="night-delivery-", ignore_cleanup_errors=True) as scratch:
        temp = Path(scratch)
        (temp / "test.html").write_text(page, encoding="utf-8")
        wrapper = temp / "box.html"
        for sample in samples:
            size, _, mode = sample.partition(":")
            w, h = map(int, size.split("x"))
            wrapper.write_text(f"""<!doctype html><meta charset=utf-8><title>no report</title>
            <style>body{{margin:0;overflow:hidden}}iframe{{display:block;border:none}}</style>
            <script>window.onmessage=e=>document.title=e.data</script>
            <iframe width="{w}" height="{h}" src="test.html"></iframe>""", encoding="utf-8")
            flags = [
                "--headless=new", "--no-default-browser-check", "--no-first-run",
                "--disable-background-networking", "--disable-extensions", "--mute-audio",
                "--user-data-dir=" + str(temp / "profile"), f"--window-size={w},{h}",
                "--hide-scrollbars", "--virtual-time-budget=22000", "--dump-dom",
            ]
            if mode == "sw":
                flags.append("--disable-webgl")
            if photos:
                flags.append("--screenshot=" + str(photos / ("cinema-" + size + ".png")))
            r = subprocess.run([browser, *flags, wrapper.as_uri()], capture_output=True,
                               timeout=180, creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
            report = markup.unescape(r.stdout.decode("utf-8", "replace").partition("<title>")[2].partition("</title>")[0])
            print(sample, report[:760], flush=True)
            if r.returncode or not report.startswith("OK ") or (mode == "sw" and " software " not in report):
                good = False
                if r.returncode:
                    print(r.stderr.decode("utf-8", "replace")[-500:])
    if not good:
        raise SystemExit(1)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--browser", default=chrome())
    parser.add_argument("--input", type=Path, default=DEFAULT)
    parser.add_argument("--photos", type=Path)
    parser.add_argument("sizes", nargs="*", default=["1350x800", "375x820:sw", "844x390:sw"])
    args = parser.parse_args()
    run(args.browser, args.input.read_text(encoding="utf-8"), args.sizes,
        args.photos.resolve() if args.photos else None)
