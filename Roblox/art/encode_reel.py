"""Assemble the stills from Reel.py and the project's stereo Foley track.

Use a new *.mp4 path. The current master and numbered images are read only.
FFmpeg must be on PATH, supplied by --ffmpeg or installed via imageio-ffmpeg.
"""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import wave

ART = Path(__file__).resolve().parent


def timing(capture):
    """Match the two extra inserts in the first take to the cut list in Reel.py."""
    starts = [61, 95]
    n = 0
    for take in capture["clips"]:
        starts.append(n)
        n += len(take["keys"])
    fps = capture["fps"]
    if fps != 30 or n != 518 or len(capture["joints"]) != 27:
        raise ValueError("Update the camera cut list and audio before retiming the film")
    return n, fps, sorted(starts)


def signature(capture):
    data = json.dumps(capture, sort_keys=True, separators=(",", ":")).encode()
    return "NightDelivery-poses-" + hashlib.sha256(data).hexdigest()


def encode(folder, target, tool=None):
    if target.exists() or target.suffix.lower() != ".mp4":
        raise ValueError("Choose a new .mp4 path")
    capture = json.loads((ART / "VisitorClips.json").read_bytes())
    count, fps, starts = timing(capture)
    if (folder / f"{count+1:04d}.jpg").exists():
        raise ValueError("Unexpected frames after the final pose")
    for i in range(1, count + 1):
        p = folder / f"{i:04d}.jpg"
        data = p.read_bytes()
        if len(data) < 1500 or not data.startswith(b"\xff\xd8") or not data.endswith(b"\xff\xd9"):
            raise ValueError(f"Incomplete frame {p}")
    track = ART / "Foley.wav"
    with wave.open(str(track)) as wav:
        if (wav.getnchannels(), wav.getsampwidth()) != (2, 2):
            raise ValueError("Expected 16-bit stereo PCM")
        if wav.getnframes() != round(count * wav.getframerate() / fps):
            raise ValueError("Foley and pose durations differ")
    tool = tool or shutil.which("ffmpeg")
    if not tool:
        from imageio_ffmpeg import get_ffmpeg_exe
        tool = get_ffmpeg_exe()
    ff = [tool, "-hide_banner", "-nostdin", "-v", "error", "-xerror"]
    # Bound seek cost in the turntable. Express forced I frames in seconds,
    # including the first pose of every take and the two insert shots.
    keys = ",".join(f"{frame / fps:.7f}" for frame in starts)
    subprocess.run(ff + [
        "-n", "-threads", "3", "-framerate", str(fps), "-start_number", "1",
        "-i", str(folder / "%04d.jpg"), "-i", str(track),
        "-map", "0:v:0", "-map", "1:a:0",
        "-c:v", "libx264", "-preset", "slow", "-crf", "15", "-tune", "film",
        "-g", "15", "-force_key_frames", keys, "-threads", "4", "-pix_fmt", "yuv420p",
        "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709",
        "-vf", "scale=iw:ih:in_range=pc:out_range=tv:out_color_matrix=bt709",
        "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart",
        "-metadata", "title=Night Delivery | Сменщик", "-metadata", "comment=" + signature(capture),
        str(target),
    ], check=True)
    subprocess.run(ff + ["-i", str(target), "-f", "null", "-"], check=True)
    print(f"{target.name}  {count} frames, {len(starts)} shots, {count / fps:.3f}s")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("frames", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--ffmpeg")
    args = parser.parse_args()
    encode(args.frames.resolve(), args.output.resolve(), args.ffmpeg)
