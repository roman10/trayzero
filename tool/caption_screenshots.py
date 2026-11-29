#!/usr/bin/env python3
"""Frame raw store screenshots with a marketing headline (no device, no re-capture).

Reads gallery definitions under mobile/store_captions and places each raw screenshot under
a headline on a Trayzero cream or amber background. Writes opaque RGB PNGs to the configured
store asset folders. Same inputs give byte-identical outputs on the same machine.

Usage (from anywhere):
  python3 mobile/tool/caption_screenshots.py                 # every caption file
  python3 mobile/tool/caption_screenshots.py mobile/store_captions/play/en-US.toml
  python3 mobile/tool/caption_screenshots.py --check         # verify outputs are up to date

Requires ImageMagick 7 (`magick`). Fonts are resolved by ImageMagick name or file path.
"""
from __future__ import annotations

import argparse
import hashlib
import subprocess
import sys
import tempfile
import tomllib
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
CAPTIONS = REPO / "mobile" / "store_captions"

# Shared Trayzero gallery colors.
PALETTES = {
    "lead": ("#361D15", "#874224", "#FFF3E7", "#C78358", "rgba(38,16,8,0.34)"),
    "standard": ("#FFF6EB", "#F2D4BB", "#3D241B", "#D5A789", "rgba(97,47,24,0.18)"),
}
FONT = "Avenir-Next-Heavy"
CAPTION_BAND = 0.155
BOTTOM_MARGIN = 0.025
POINTSIZE = 0.078
TEXT_WIDTH = 0.9


def magick(*args: str) -> str:
    r = subprocess.run(["magick", *args], capture_output=True, text=True)
    if r.returncode:
        raise SystemExit(f"magick failed: {r.stderr.strip()}\n  args: {args}")
    return r.stdout


def text_arg(s: str) -> str:
    """Escape ImageMagick text substitutions and the leading @ file syntax."""
    s = s.replace("\\", "\\\\").replace("%", "%%")
    return "\\" + s if s.startswith("@") else s


def render(src: Path, out: Path, headline: str, W: int, H: int, font: str,
           lead: bool, tmp: Path) -> None:
    if not 1 <= len(headline.splitlines()) <= 2:
        raise SystemExit(f"{out.name}: headline needs one or two lines: {headline!r}")

    bg_top, bg_bottom, ink, frame, shadow = PALETTES["lead" if lead else "standard"]
    band = round(CAPTION_BAND * H)
    # Size by height as well as width to fit wider iPad and iPhone Duo canvases.
    pt = round(min(POINTSIZE * W, 0.044 * H))
    cap_png = tmp / "caption.png"
    magick("-background", "none", "-fill", ink, "-font", font, "-pointsize", str(pt),
           "-kerning", str(round(-0.024 * pt)),
           "-interline-spacing", str(round(-0.16 * pt)), "-gravity", "center",
           f"label:{text_arg(headline)}", "-trim", "+repage",
           str(cap_png))
    cw, ch = map(int, magick("identify", "-format", "%w %h", str(cap_png)).split())
    if cw > TEXT_WIDTH * W or ch > band * 0.78:
        raise SystemExit(f"{out.name}: headline exceeds the caption area: {headline!r}")

    sw0, sh0 = map(int, magick("identify", "-format", "%w %h", str(src)).split())
    sh = H - band - round(BOTTOM_MARGIN * H)
    if (sw0, sh0) != (W, H):
        raise SystemExit(f"{src}: expected a {W}x{H} device capture, got {sw0}x{sh0}")
    sw = round(sh * sw0 / sh0)
    x0, y0 = (W - sw) // 2, band
    x1, y1 = x0 + sw - 1, y0 + sh - 1
    r = round(0.026 * sw)
    off = round(0.004 * H)
    cy = (band - ch) // 2 + round(0.003 * H)

    magick(
        "-size", f"{W}x{H}", f"gradient:{bg_top}-{bg_bottom}",
        # headline
        str(cap_png), "-gravity", "north", "-geometry", f"+0+{cy}", "-compose", "over", "-composite",
        # soft drop shadow
        "(", "-size", f"{sw}x{sh}", "xc:none", "-fill", shadow,
        "-draw", f"roundrectangle 0,0,{sw - 1},{sh - 1},{r},{r}",
        "-bordercolor", "none", "-border", str(off * 5), "-blur", f"0x{off * 2}", ")",
        "-gravity", "northwest", "-geometry", f"+{x0 - off * 5}+{y0 - off * 4}",
        "-compose", "over", "-composite",
        # raw UI with rounded corners, scaled without changing aspect
        "(", str(src), "-resize", f"x{sh}", "-alpha", "set",
        "(", "-size", f"{sw}x{sh}", "xc:none", "-fill", "white",
        "-draw", f"roundrectangle 0,0,{sw - 1},{sh - 1},{r},{r}", ")",
        "-compose", "DstIn", "-composite", ")",
        "-gravity", "northwest", "-geometry", f"+{x0}+{y0}", "-compose", "over", "-composite",
        # hairline frame
        "-fill", "none", "-stroke", frame, "-strokewidth", str(max(2, round(W / 550))),
        "-draw", f"roundrectangle {x0},{y0},{x1},{y1},{r},{r}",
        "-background", bg_bottom, "-alpha", "remove", "-alpha", "off", "-strip",
        "-define", "png:exclude-chunks=date,time", "-define", "png:color-type=2",
        f"PNG24:{out}",
    )


def load(cfg_path: Path) -> dict:
    cfg = tomllib.loads(cfg_path.read_text(encoding="utf-8"))
    for key in ("source_dir", "output_dir", "canvas", "screens"):
        if key not in cfg:
            raise SystemExit(f"{cfg_path}: missing {key}")
    return cfg


def build_set(cfg: dict, check: bool) -> list[str]:
    W, H = cfg["canvas"]
    src_dir, out_dir = REPO / cfg["source_dir"], REPO / cfg["output_dir"]
    font = cfg.get("font", FONT)
    problems = []
    with tempfile.TemporaryDirectory() as t:
        tmp = Path(t)
        if not check:
            out_dir.mkdir(parents=True, exist_ok=True)
        for index, s in enumerate(cfg["screens"]):
            src, out = src_dir / s["source"], out_dir / s["output"]
            if not src.is_file():
                raise SystemExit(f"missing source {src}")
            target = tmp / s["output"] if check else out
            render(src, target, s["headline"].strip(), W, H, font, index == 0, tmp)
            if check:
                same = out.is_file() and hashlib.sha256(out.read_bytes()).digest() == \
                    hashlib.sha256(target.read_bytes()).digest()
                if not same:
                    problems.append(f"stale or missing: {out.relative_to(REPO)}")
            else:
                print(f"{out.relative_to(REPO)}  {W}x{H}  {s['headline'].strip()!r}")
    return problems


def build(cfg_path: Path, check: bool) -> list[str]:
    cfg = load(cfg_path)
    problems = build_set(cfg, check)
    for variant in cfg.get("variants", []):
        problems.extend(build_set({**cfg, **variant}, check))
    return problems


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("configs", nargs="*", type=Path, help="caption .toml files (default: all)")
    ap.add_argument("--check", action="store_true", help="re-render to a temp dir and compare; exit 1 if stale")
    a = ap.parse_args(argv)
    cfgs = [p.resolve() for p in a.configs] or sorted(CAPTIONS.glob("*/*.toml"))
    problems = [p for c in cfgs for p in build(c, a.check)]
    for p in problems:
        print(p, file=sys.stderr)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
