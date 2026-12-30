#!/usr/bin/env python3
"""Bring a downloaded sound to the project's common loudness base with a plain gain change.

usage: normalize.py sfx|music INPUT OUTPUT(.wav for sfx, .ogg for music)
"""
import os
import re
import subprocess
import sys

# sfx: loudest 400 ms window (integrated loudness is meaningless on very short sounds).
# music: integrated loudness of the whole track.
TARGET_LUFS = {"sfx": -20.0, "music": -16.0}
PEAK_CEILING_DB = -1.0
# Mono, without the silence before and after, so the sound starts on its event.
TRIM = "silenceremove=start_periods=1:start_threshold=-50dB"
SFX_PREPARE = f"aformat=channel_layouts=mono,{TRIM},areverse,{TRIM},areverse"


def ffmpeg(*args):
    run = subprocess.run(["ffmpeg", "-hide_banner", "-nostdin", *args], capture_output=True, text=True)
    if run.returncode:
        sys.exit(run.stderr[-2000:])
    return run.stderr


def measure(path, kind, extra=""):
    """Returns (loudness in LUFS, true peak in dBFS)."""
    chain = [SFX_PREPARE] if kind == "sfx" else []
    chain += [extra] if extra else []
    if kind == "sfx":
        chain.append("apad=pad_dur=0.4")
    chain.append("ebur128=peak=true")
    log = ffmpeg("-i", path, "-vn", "-af", ",".join(chain), "-f", "null", "-")
    frames, summary = log.rsplit("Summary:", 1)
    if kind == "sfx":
        loudness = max((float(v) for v in re.findall(r"\bM:\s*(-?[\d.]+)", frames)), default=-120.0)
    else:
        loudness = float(re.search(r"I:\s*(-?[\d.]+) LUFS", summary).group(1))
    peak = re.search(r"Peak:\s*(-?[\d.]+|-inf) dBFS", summary).group(1)
    if peak == "-inf" or loudness <= -70.0:
        sys.exit(f"{path}: silent, nothing to normalize")
    return loudness, float(peak)


def main():
    if len(sys.argv) != 4 or sys.argv[1] not in TARGET_LUFS:
        sys.exit(__doc__)
    kind, source, output = sys.argv[1:]
    extension = ".wav" if kind == "sfx" else ".ogg"
    if not output.lower().endswith(extension):
        sys.exit(f"{kind} output must end in {extension}")
    if os.path.exists(output) and os.path.samefile(source, output):
        sys.exit("output must not overwrite the original")

    loudness, peak = measure(source, kind)
    wanted = TARGET_LUFS[kind] - loudness
    gain = min(wanted, PEAK_CEILING_DB - peak)

    chain = f"volume={gain:.2f}dB"
    if kind == "sfx":
        chain = f"{SFX_PREPARE},{chain}"
        codec = ["-c:a", "pcm_s16le"]
    else:
        codec = ["-c:a", "libvorbis", "-q:a", "6"]
    ffmpeg("-y", "-i", source, "-vn", "-af", chain, "-ar", "44100", *codec, output)

    short = wanted - gain
    note = f"  SHORT of target by {short:.1f} dB (peak limited)" if short > 0.5 else ""
    print(f"{os.path.basename(output)}: {loudness:.1f} -> {loudness + gain:.1f} LUFS, "
          f"peak {peak + gain:.1f} dBFS, gain {gain:+.1f} dB{note}")


if __name__ == "__main__":
    main()
