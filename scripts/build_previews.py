#!/usr/bin/env python3
"""Vorschaubilder der Vorlagen für den calServer Hub.

Rendert jedes Typst-Paket (<NAME>-CALSERVER mit main.typ und sample-data.json)
mit seinen Beispieldaten so, wie der Runner es tut (vgl. render_typst in
compare_engines.py), und legt die erste Seite als PNG ab:

    <out>/<artefakt>.png      (Artefaktname = Ordnername klein)

Die Bilder sind öffentlich: der Hub zeigt sie ohne Anmeldung als Ansicht der
Vorlage. Sie tragen deshalb nur Beispieldaten und unten rechts sichtbar
„Vorschau · Beispieldaten“. Die Vorlage selbst gibt es nur im Portal.

Aufruf (Werkzeuge wie in compare-engines.yml):

  python3 scripts/build_previews.py --typst typst \
      --font-path /usr/share/fonts/truetype/dejavu --out previews

Exit-Code 1, wenn ein Paket nicht rendert: eine Vorlage ohne Vorschau fiele im
Hub sonst still auf das Symbolbild zurück.
"""

from __future__ import annotations

import argparse
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

REPO = Path(__file__).resolve().parent.parent

# Längste Kante des Vorschaubilds in Pixeln. Lesbar als Ansicht, aber kein
# Druckersatz für die Vorlage.
MAX_EDGE = 900
LABEL = "Vorschau · Beispieldaten"


def default_params(package: Path) -> dict[str, str]:
    path = package / "parameters.json"
    if not path.is_file():
        return {}
    data = json.loads(path.read_text(encoding="utf-8"))
    out = {}
    for p in data.get("parameters", []):
        if "default" in p and p.get("name"):
            out[str(p["name"])] = str(p["default"])
    return out


def render_pdf(typst: str, fonts: list[str], package: Path, out: Path) -> None:
    with tempfile.TemporaryDirectory(prefix="hub-preview-") as tmp:
        root = Path(tmp) / "root"
        shutil.copytree(package, root, ignore=shutil.ignore_patterns("*.pdf"))
        inputs = root / "_runner"
        inputs.mkdir()
        shutil.copyfile(package / "sample-data.json", inputs / "data.json")
        (inputs / "params.json").write_text(
            json.dumps(default_params(package), ensure_ascii=False), encoding="utf-8")
        cmd = [typst, "compile", "--root", str(root), "--ignore-system-fonts"]
        for f in fonts:
            cmd += ["--font-path", f]
        cmd += ["--package-path", str(Path(tmp) / "no-packages"),
                "--package-cache-path", str(Path(tmp) / "package-cache"),
                "--diagnostic-format", "short",
                "--input", "data=/_runner/data.json",
                "--input", "params=/_runner/params.json",
                "--input", "locale=de-DE",
                str(root / "main.typ"), str(out)]
        proc = subprocess.run(cmd, capture_output=True, text=True)
        if proc.returncode != 0:
            raise RuntimeError((proc.stderr or proc.stdout).strip()[-2000:])


def first_page_png(pdf: Path, out: Path, fonts: list[str]) -> None:
    with tempfile.TemporaryDirectory(prefix="hub-preview-png-") as tmp:
        stem = Path(tmp) / "p"
        # Aufkleber sind wenige Millimeter groß: so hoch rendern, dass die
        # längste Kante MAX_EDGE erreicht, dann auf MAX_EDGE verkleinern.
        subprocess.run(["pdftoppm", "-f", "1", "-l", "1", "-png", "-scale-to", str(MAX_EDGE),
                        str(pdf), str(stem)], check=True, capture_output=True)
        page = next(Path(tmp).glob("p*.png"))
        img = Image.open(page).convert("RGB")
    img = add_label(img, fonts)
    img.save(out, "PNG")


def label_font(fonts: list[str], size: int) -> ImageFont.ImageFont:
    for folder in fonts:
        for name in ("DejaVuSans.ttf", "DejaVuSans-Bold.ttf"):
            path = Path(folder) / name
            if path.is_file():
                return ImageFont.truetype(str(path), size)
    return ImageFont.load_default()


def add_label(img: Image.Image, fonts: list[str]) -> Image.Image:
    """Halbtransparenter Vermerk unten rechts, wie der KI-Vermerk der Gerätebilder."""
    w, h = img.size
    size = max(11, round(min(w, h) * 0.035))
    font = label_font(fonts, size)
    overlay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    box = draw.textbbox((0, 0), LABEL, font=font)
    tw, th = box[2] - box[0], box[3] - box[1]
    pad = max(4, size // 3)
    x1, y1 = w - pad, h - pad
    x0, y0 = x1 - tw - 2 * pad, y1 - th - 2 * pad
    draw.rounded_rectangle((x0, y0, x1, y1), radius=pad, fill=(255, 255, 255, 190))
    draw.text((x0 + pad - box[0], y0 + pad - box[1]), LABEL, font=font, fill=(60, 60, 60, 230))
    return Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--typst", default="typst")
    ap.add_argument("--font-path", action="append", default=[])
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--only", action="append", default=[], help="Ordnername, mehrfach möglich")
    args = ap.parse_args()

    args.out.mkdir(parents=True, exist_ok=True)
    packages = sorted(p.parent for p in REPO.glob("*-CALSERVER/main.typ")
                      if (p.parent / "sample-data.json").is_file())
    if args.only:
        packages = [p for p in packages if p.name in args.only]

    failed = []
    with tempfile.TemporaryDirectory(prefix="hub-preview-pdf-") as tmp:
        for package in packages:
            name = package.name.lower()
            pdf = Path(tmp) / f"{name}.pdf"
            try:
                render_pdf(args.typst, args.font_path, package, pdf)
                first_page_png(pdf, args.out / f"{name}.png", args.font_path)
                print(f"ok   {name}")
            except Exception as exc:  # noqa: BLE001 - je Paket melden, dann weiter
                failed.append(name)
                print(f"FEHL {name}: {exc}", file=sys.stderr)
    if failed:
        print(f"{len(failed)} Paket(e) ohne Vorschau: {', '.join(failed)}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
