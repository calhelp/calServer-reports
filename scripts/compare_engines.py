#!/usr/bin/env python3
"""Engine-Vergleich: Typst-Vorlage (<NAME>-CALSERVER) gegen ihre Jasper-Vorlage.

Rendert jeden Fall aus engine-compare/cases.json mit beiden Engines, so wie der
report-runner es tut, und vergleicht:

  1. Seitenzahl und Seitenformat (A4 hoch/quer) je Seite,
  2. Text: Wortliste des ganzen Dokuments und je Seite (pdftotext),
  3. Bild je Seite: Tintenflächen beider Seiten übereinander (pdftoppm),
     als Ähnlichkeit 0..1 (Schnitt durch Vereinigung der leicht verbreiterten
     Tintenmasken, unempfindlich gegen Verschiebungen um wenige Punkte).

Ausgabe in --out: je Fall beide PDFs, je Seite ein Vergleichsbild (Jasper |
Typst | Überlagerung: rot nur Jasper, blau nur Typst), report.md (für die
Zusammenfassung des CI-Laufs) und report.json (maschinenlesbar, auch für eine
KI, die Abweichungen bewertet). Exit-Code 1, wenn eine Vorlage nicht rendert
oder ein abgenommenes Paket (`accepted: true`) seine Grenzen aus cases.json
reißt; Pakete vor der Abnahme liefern nur den Bericht.

Aufruf (lokal, Werkzeuge wie im Workflow compare-engines.yml):

  python3 scripts/compare_engines.py --typst /pfad/zu/typst \
      --font-path /usr/share/fonts/truetype/dejavu \
      --jasper-cp "engine-compare/jasper/target/classes:engine-compare/jasper/target/lib/*" \
      --out engine-compare-out [--only DAKKS-CALSERVER[/variante-5]]
"""

from __future__ import annotations

import argparse
import collections
import json
import re
import shutil
import subprocess
import sys
import tempfile
import time
import zipfile
from dataclasses import dataclass, field
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

REPO = Path(__file__).resolve().parent.parent

# Grenzen, wenn cases.json für ein Paar oder einen Fall nichts angibt.
DEFAULT_LIMITS = {
    "max_missing_words": 0,   # Wörter, die nur Jasper druckt
    "max_extra_words": 0,     # Wörter, die nur Typst druckt
    "min_page_similarity": 0.6,
}


# --------------------------------------------------------------------------- #
# Rendern
# --------------------------------------------------------------------------- #

def render_typst(typst: str, fonts: list[str], package: Path, data: Path,
                 params: dict[str, str], locale: str, select: str | None,
                 out: Path) -> float:
    """Wie TypstEngine im Runner: Paket als --root, Eingaben unter /_runner."""
    with tempfile.TemporaryDirectory(prefix="engine-compare-typst-") as tmp:
        root = Path(tmp) / "root"
        shutil.copytree(package, root, ignore=shutil.ignore_patterns("*.pdf"))
        inputs = root / "_runner"
        inputs.mkdir()
        shutil.copyfile(data, inputs / "data.json")
        (inputs / "params.json").write_text(json.dumps(params, ensure_ascii=False), encoding="utf-8")
        cmd = [typst, "compile", "--root", str(root), "--ignore-system-fonts"]
        for f in fonts:
            cmd += ["--font-path", f]
        cmd += ["--package-path", str(Path(tmp) / "no-packages"),
                "--package-cache-path", str(Path(tmp) / "package-cache"),
                "--diagnostic-format", "short",
                "--input", "data=/_runner/data.json",
                "--input", "params=/_runner/params.json",
                "--input", f"locale={locale}"]
        if select:
            cmd += ["--input", f"select={select}"]
        cmd += ["--pdf-standard", "ua-1", str(root / "main.typ"), str(out)]
        started = time.monotonic()
        proc = subprocess.run(cmd, capture_output=True, text=True)
        elapsed = time.monotonic() - started
        if proc.returncode != 0:
            raise RuntimeError("Typst: " + (proc.stderr or proc.stdout).strip())
        return elapsed


def render_jasper(cp: str, package: Path, main: str, data: Path,
                  params: dict[str, str], locale: str, select: str | None,
                  out: Path) -> float:
    cmd = ["java", "-Djava.awt.headless=true", "-cp", cp, "com.calhelp.enginecompare.RenderJasper",
           "--package", str(package), "--main", main, "--data", str(data),
           "--out", str(out), "--locale", locale]
    if select:
        cmd += ["--select", select]
    cmd += [f"{k}={v}" for k, v in params.items()]
    started = time.monotonic()
    proc = subprocess.run(cmd, capture_output=True, text=True)
    elapsed = time.monotonic() - started
    if proc.returncode != 0:
        noise = ("Picked up ", "WARNING")
        err = "\n".join(line for line in proc.stderr.splitlines() if not line.startswith(noise))
        raise RuntimeError("Jasper: " + err.strip()[-2000:])
    return elapsed


# --------------------------------------------------------------------------- #
# Seiten, Text, Bild
# --------------------------------------------------------------------------- #

def page_sizes(pdf: Path) -> list[tuple[float, float]]:
    out = subprocess.run(["pdfinfo", "-f", "1", "-l", "9999", str(pdf)],
                         capture_output=True, text=True, check=True).stdout
    sizes = []
    for m in re.finditer(r"^Page\s+\d+ size:\s+([\d.]+) x ([\d.]+) pts", out, re.M):
        sizes.append((float(m.group(1)), float(m.group(2))))
    if not sizes:
        m = re.search(r"^Page size:\s+([\d.]+) x ([\d.]+) pts", out, re.M)
        pages = int(re.search(r"^Pages:\s+(\d+)", out, re.M).group(1))
        sizes = [(float(m.group(1)), float(m.group(2)))] * pages
    return sizes


def describe_size(size: tuple[float, float]) -> str:
    w, h = size
    name = "A4" if {round(w), round(h)} == {595, 842} else f"{round(w)}×{round(h)} pt"
    return f"{name} {'quer' if w > h else 'hoch'}"


def page_text(pdf: Path, page: int) -> str:
    return subprocess.run(["pdftotext", "-enc", "UTF-8", "-f", str(page), "-l", str(page), str(pdf), "-"],
                          capture_output=True, text=True, check=True).stdout


_LETTER = r"[^\W\d_]"
# pdftotext fügt "INV-" am Zeilenende und "9000" darunter zu "INV9000" zusammen;
# dieselbe Regel für beide Engines (Buchstabe vor, Buchstabe oder Ziffer nach dem Umbruch).
_HYPHEN_BREAK = re.compile(rf"(?<={_LETTER})[-\u00ad][ \t]*\n\s*(?=({_LETTER}|[0-9]))")
_INNER_HYPHEN = re.compile(rf"(?<={_LETTER})-(?={_LETTER})")
_SENTENCE = re.compile(r"(?<=[a-zäöüß][.:;])(?=[A-ZÄÖÜ])")
_BULLETS = set("•◦▪‣–-·*")


def tokens(text: str) -> list[str]:
    """Wörter nach Abgleich dessen, was nur Satz ist, nicht Inhalt.

    - Bindestriche zwischen zwei Buchstaben fallen weg, auch über einen
      Zeilenumbruch: Silbentrennung („Kalibrier-/schein“) und ein Umbruch am
      Bindestrich in nur einer Engine („co-/operation“) zählen nicht,
    - ein Satzende ohne Leerzeichen vor dem nächsten Satz („Ende.Neu“, so
      liest pdftotext manche Jasper-Umbrüche) wird getrennt,
    - unsichtbare Umbruchhilfen (Nullbreitenzeichen, weicher Trennstrich),
      geschütztes Leerzeichen und das typografische Minus gleichen sich an,
    - reine Aufzählungszeichen fallen weg,
    - ein Zeilenende nach "-" mit Umbruchpunkt (Typst) wird wie bei pdftotext
      zusammengezogen, Strich gestrichen.
    Vorzeichen und Bindestriche an Zahlen bleiben: "-5" und "5" sind
    verschieden, "K-2026-0815" bleibt ein Wort.
    """
    # pdftotext fügt eine Zeile, die auf "-" endet, mit der nächsten zusammen
    # und streicht den Strich (Jasper: "K-2026-|0042" wird "K-20260042"). Bei
    # Typst steht hinter dem Strich der Umbruchpunkt U+200B, dort greift das
    # nicht: gleich behandeln.
    t = re.sub("-\u200b\n(?=\\w)", "", text)
    t = t.replace("\u200b", "").replace("\u2060", "").replace("\ufeff", "")
    t = t.replace("\u00a0", " ").replace("\u202f", " ").replace("\u2212", "-")
    t = _HYPHEN_BREAK.sub("", t)
    t = t.replace("\u00ad", "")
    t = _INNER_HYPHEN.sub("", t)
    t = _SENTENCE.sub(" ", t)
    words = []
    for w in t.split():
        if all(c in _BULLETS for c in w):
            continue
        words.append(w)
    return words


def word_diff(a: list[str], b: list[str]) -> tuple[list[str], list[str]]:
    ca, cb = collections.Counter(a), collections.Counter(b)
    only_a = sorted((ca - cb).elements())
    only_b = sorted((cb - ca).elements())
    return only_a, only_b


def rasterize(pdf: Path, dpi: int, prefix: Path) -> list[Path]:
    subprocess.run(["pdftoppm", "-r", str(dpi), "-gray", "-png", str(pdf), str(prefix)], check=True)
    return sorted(prefix.parent.glob(prefix.name + "-*.png"), key=lambda p: int(p.stem.rsplit("-", 1)[1]))


def ink(img: Image.Image, spread: int) -> np.ndarray:
    # Verbreitern statt Pixelvergleich: Jasper und Typst setzen dieselbe Zeile
    # gern ein, zwei Punkte versetzt. Das soll nicht zählen, eine fehlende
    # Zeile, Spalte oder ein Seitenwechsel schon.
    mask = img.point(lambda v: 255 if v < 160 else 0)
    if spread > 0:
        mask = mask.filter(ImageFilter.MaxFilter(2 * spread + 1))
    return np.asarray(mask) > 0


def compare_page(jpng: Path | None, tpng: Path | None, out: Path, spread: int) -> float:
    jimg = Image.open(jpng).convert("L") if jpng else None
    timg = Image.open(tpng).convert("L") if tpng else None
    ref = jimg or timg
    w, h = ref.size
    blank = Image.new("L", (w, h), 255)
    jimg = (jimg or blank).resize((w, h))
    timg = (timg or blank).resize((w, h))
    a, b = ink(jimg, spread), ink(timg, spread)
    union = np.logical_or(a, b).sum()
    score = 1.0 if union == 0 else float(np.logical_and(a, b).sum()) / float(union)

    # Überlagerung aus den unverbreiterten Masken: rot = nur Jasper,
    # blau = nur Typst, schwarz = beide.
    ja, tb = ink(jimg, 0), ink(timg, 0)
    over = np.full((h, w, 3), 255, dtype=np.uint8)
    over[ja & ~tb] = (220, 40, 40)
    over[tb & ~ja] = (40, 80, 220)
    over[ja & tb] = (0, 0, 0)
    sheet = Image.new("RGB", (3 * w + 20, h), "white")
    sheet.paste(jimg.convert("RGB"), (0, 0))
    sheet.paste(timg.convert("RGB"), (w + 10, 0))
    sheet.paste(Image.fromarray(over), (2 * w + 20, 0))
    sheet.save(out)
    return score


# --------------------------------------------------------------------------- #
# Fälle
# --------------------------------------------------------------------------- #

@dataclass
class CaseResult:
    pair: str
    case: str
    note: str = ""
    error: str | None = None
    jasper_pages: list[str] = field(default_factory=list)
    typst_pages: list[str] = field(default_factory=list)
    accepted: bool = False
    detached: str = ""
    missing: list[str] = field(default_factory=list)
    extra: list[str] = field(default_factory=list)
    known: list[str] = field(default_factory=list)
    per_page: list[dict] = field(default_factory=list)
    seconds: dict = field(default_factory=dict)
    limits: dict = field(default_factory=dict)
    failures: list[str] = field(default_factory=list)

    @property
    def ok(self) -> bool:
        return self.error is None and not self.failures


def run_case(pair: dict, case: dict, args, out_root: Path) -> CaseResult:
    res = CaseResult(pair=pair["typst"], case=case["name"], note=case.get("note", ""),
                     accepted=bool(pair.get("accepted", False)) and not pair.get("detached"),
                     detached=str(pair.get("detached") or ""))
    res.limits = {**DEFAULT_LIMITS, **pair.get("limits", {}), **case.get("limits", {})}
    out = out_root / pair["typst"] / case["name"]
    out.mkdir(parents=True, exist_ok=True)
    data = REPO / case["data"]
    params = {k: str(v) for k, v in case.get("params", {}).items()}
    locale = case.get("locale", "de-DE")
    select = case.get("select")
    jpdf, tpdf = out / "jasper.pdf", out / "typst.pdf"
    try:
        res.seconds["jasper"] = round(render_jasper(args.jasper_cp, REPO / pair["jasper"], pair["jasper_main"],
                                                    data, params, locale, select, jpdf), 2)
        res.seconds["typst"] = round(render_typst(args.typst, args.font_path, REPO / pair["typst"],
                                                  data, params, locale, select, tpdf), 2)
    except (RuntimeError, OSError) as e:
        res.error = str(e)
        return res

    jsizes, tsizes = page_sizes(jpdf), page_sizes(tpdf)
    res.jasper_pages = [describe_size(s) for s in jsizes]
    res.typst_pages = [describe_size(s) for s in tsizes]
    if len(jsizes) != len(tsizes):
        res.failures.append(f"Seitenzahl: Jasper {len(jsizes)}, Typst {len(tsizes)}")
    for i, (js, ts) in enumerate(zip(jsizes, tsizes), start=1):
        if describe_size(js) != describe_size(ts):
            res.failures.append(f"Seite {i}: Jasper {describe_size(js)}, Typst {describe_size(ts)}")

    jtexts = [page_text(jpdf, i) for i in range(1, len(jsizes) + 1)]
    ttexts = [page_text(tpdf, i) for i in range(1, len(tsizes) + 1)]
    res.missing, res.extra = word_diff(tokens("\n".join(jtexts)), tokens("\n".join(ttexts)))
    for known in pair.get("known_differences", []) + case.get("known_differences", []):
        hit_j = collections.Counter(known.get("only_jasper", [])) & collections.Counter(res.missing)
        hit_t = collections.Counter(known.get("only_typst", [])) & collections.Counter(res.extra)
        if hit_j or hit_t:
            res.known.append(known.get("reason", "bekannte Abweichung"))
            res.missing = sorted((collections.Counter(res.missing) - hit_j).elements())
            res.extra = sorted((collections.Counter(res.extra) - hit_t).elements())
    if len(res.missing) > res.limits["max_missing_words"]:
        res.failures.append(f"{len(res.missing)} Wörter nur bei Jasper (Grenze {res.limits['max_missing_words']})")
    if len(res.extra) > res.limits["max_extra_words"]:
        res.failures.append(f"{len(res.extra)} Wörter nur bei Typst (Grenze {res.limits['max_extra_words']})")

    with tempfile.TemporaryDirectory(prefix="engine-compare-png-") as tmp:
        jpngs = rasterize(jpdf, args.dpi, Path(tmp) / "j")
        tpngs = rasterize(tpdf, args.dpi, Path(tmp) / "t")
        for i in range(max(len(jpngs), len(tpngs))):
            jp = jpngs[i] if i < len(jpngs) else None
            tp = tpngs[i] if i < len(tpngs) else None
            score = compare_page(jp, tp, out / f"seite-{i + 1}.png", args.spread)
            jw = tokens(jtexts[i]) if i < len(jtexts) else []
            tw = tokens(ttexts[i]) if i < len(ttexts) else []
            only_j, only_t = word_diff(jw, tw)
            res.per_page.append({"page": i + 1, "similarity": round(score, 3),
                                 "only_jasper": len(only_j), "only_typst": len(only_t),
                                 "image": str((out / f"seite-{i + 1}.png").relative_to(out_root))})
            if score < res.limits["min_page_similarity"]:
                res.failures.append(
                    f"Seite {i + 1}: Bildähnlichkeit {score:.2f} (Grenze {res.limits['min_page_similarity']})")
    return res


# --------------------------------------------------------------------------- #
# Bericht
# --------------------------------------------------------------------------- #

def sample(words: list[str], n: int = 25) -> str:
    shown = ", ".join(f"`{w}`" for w in words[:n])
    return shown + (f" … (+{len(words) - n})" if len(words) > n else "")


def markdown(results: list[CaseResult]) -> str:
    red = [r for r in results if not r.ok]
    lines = ["# Engine-Vergleich Jasper ↔ Typst", ""]
    lines.append(f"{len(results) - len(red)} von {len(results)} Fällen grün." if results else "Keine Fälle.")
    lines += ["", "Ein Paket mit `accepted: true` in engine-compare/cases.json ist abgenommen: Rot dort "
              "bricht den Lauf. Rot in einem noch nicht abgenommenen Paket ist die Arbeitsliste bis zur Abnahme. "
              "Ein Paket mit `detached` geht eigene Wege (bewusste Verbesserungen gegenüber Jasper): "
              "der Vergleich läuft weiter, bricht aber nichts.",
              "", "| Paket | Fall | Seiten J/T | nur Jasper | nur Typst | min. Bild | Zeit J/T | |",
              "|---|---|---|---|---|---|---|---|"]
    for r in results:
        if r.error:
            lines.append(f"| {r.pair} | {r.case} | – | – | – | – | – | ❌ Fehler |")
            continue
        sims = [p["similarity"] for p in r.per_page]
        mark = "✅" if r.ok else ("❌" if r.accepted else "🟡")
        lines.append(
            f"| {r.pair}{'' if r.accepted else (' (eigenständig)' if r.detached else ' (Entwurf)')} | {r.case} | {len(r.jasper_pages)}/{len(r.typst_pages)} | {len(r.missing)} | "
            f"{len(r.extra)} | {min(sims):.2f} | {r.seconds.get('jasper', 0)} s / {r.seconds.get('typst', 0)} s | "
            f"{mark} |")
    for r in results:
        if r.ok:
            continue
        lines += ["", f"## {r.pair} / {r.case}", ""]
        if r.note:
            lines += [r.note, ""]
        if r.error:
            lines += ["```", r.error[-3000:], "```"]
            continue
        lines += [f"- {f}" for f in r.failures]
        lines += [f"- bekannt und hingenommen: {k}" for k in r.known]
        if r.missing:
            lines.append(f"- nur Jasper: {sample(r.missing)}")
        if r.extra:
            lines.append(f"- nur Typst: {sample(r.extra)}")
        lines += ["", "| Seite | Format J | Format T | Bild | Wörter nur J | Wörter nur T |",
                  "|---|---|---|---|---|---|"]
        for p in r.per_page:
            i = p["page"] - 1
            jf = r.jasper_pages[i] if i < len(r.jasper_pages) else "–"
            tf = r.typst_pages[i] if i < len(r.typst_pages) else "–"
            lines.append(f"| {p['page']} | {jf} | {tf} | {p['similarity']:.2f} | {p['only_jasper']} | {p['only_typst']} |")
    lines += ["", "Vergleichsbilder je Seite (Jasper | Typst | Überlagerung, rot nur Jasper, blau nur Typst) "
              "liegen im Artefakt `engine-compare`."]
    return "\n".join(lines) + "\n"


def jar_fonts(cp: str, target: Path) -> list[str]:
    """DejaVu aus jasperreports-fonts, damit beide Engines dieselben Schnitte setzen.

    Der Runner gibt Typst die DejaVu-Schriften seines Images; Jasper bringt
    sie im Jar mit. Viele Systeme haben nur einen Teil der Schnitte (ohne
    Kursiv), dann wiche Typst nur wegen der Schrift ab.
    """
    for entry in cp.split(":"):
        base = Path(entry.rstrip("*"))
        jars = sorted(base.glob("jasperreports-fonts-*.jar")) if base.is_dir() else []
        for jar in jars:
            target.mkdir(parents=True, exist_ok=True)
            with zipfile.ZipFile(jar) as z:
                for name in z.namelist():
                    if name.lower().endswith(".ttf"):
                        (target / Path(name).name).write_bytes(z.read(name))
            return [str(target)]
    return []


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--cases", default=str(REPO / "engine-compare" / "cases.json"))
    ap.add_argument("--typst", default="typst")
    ap.add_argument("--font-path", action="append", default=[],
                    help="Schriftordner für Typst; ohne Angabe die DejaVu-Schnitte aus jasperreports-fonts")
    ap.add_argument("--jasper-cp", required=True)
    ap.add_argument("--out", default="engine-compare-out")
    ap.add_argument("--only", help="PAKET oder PAKET/FALL")
    ap.add_argument("--dpi", type=int, default=50)
    ap.add_argument("--spread", type=int, default=3, help="Verbreiterung der Tinte in Pixeln (bei --dpi)")
    args = ap.parse_args()

    spec = json.loads(Path(args.cases).read_text(encoding="utf-8"))
    out_root = Path(args.out)
    out_root.mkdir(parents=True, exist_ok=True)
    if not args.font_path:
        args.font_path = jar_fonts(args.jasper_cp, Path(tempfile.mkdtemp(prefix="engine-compare-fonts-")))
        if not args.font_path:
            ap.error("keine Schriften: --font-path angeben oder jasperreports-fonts in --jasper-cp")
    only_pair, _, only_case = (args.only or "").partition("/")

    results: list[CaseResult] = []
    for pair in spec["pairs"]:
        if only_pair and pair["typst"] != only_pair:
            continue
        for case in pair["cases"]:
            if only_case and case["name"] != only_case:
                continue
            r = run_case(pair, case, args, out_root)
            results.append(r)
            print(f"{'OK ' if r.ok else 'ROT'} {r.pair}/{r.case}"
                  + ("" if r.ok else ": " + (r.error.splitlines()[0] if r.error else "; ".join(r.failures))),
                  flush=True)

    report = markdown(results)
    (out_root / "report.md").write_text(report, encoding="utf-8")
    (out_root / "report.json").write_text(json.dumps(
        [{**r.__dict__, "ok": r.ok} for r in results], ensure_ascii=False, indent=2), encoding="utf-8")
    # Rot bricht den Lauf nur in abgenommenen Paketen; ein Renderfehler (die
    # Vorlage übersetzt nicht) immer.
    broken = [r for r in results if r.error or (r.accepted and not r.ok)]
    return 0 if results and not broken else 1


if __name__ == "__main__":
    sys.exit(main())
