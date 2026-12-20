#!/usr/bin/env python3
"""Verteilt engine-compare/typst-lib/ in die Typst-Pakete (<NAME>-CALSERVER).

Pakete sind flach und eigenständig (der report-runner lädt nichts nach), darum
trägt jedes Paket eine Kopie der gemeinsamen Dateien, die es nutzt.

Ein Paket mit layout.json ist eine Vorlage als Layout (wie die Berichte des
KI-Berichtseditors in calServer): seine main.typ ist layout-main.typ, dazu
design.typ und jr.typ, und je Baustein im Layout dessen Dateien
(Barcode: codes.typ und vendor/tiaoma; Kalibrierzeichen: kalibriermarke.typ
mit Symbolen und vendor/tiaoma; Ergebnistabelle: results.typ; Abschnitte
einer Preisliste: price-list.typ; Textbausteine, Umgebungsbedingungen,
Normale und Legende des Kalibrierscheins: certificate.typ). Welche Datei
zu welchem Baustein gehört, steht hier und in calServer
(ReportLayoutBlocks::FILES) gleich.

Ein Paket ohne layout.json bekommt, was seine .typ-Dateien importieren:
jr.typ, codes.typ, results.typ, kalibriermarke.typ (samt Symbolen) und
vendor/tiaoma/.

  python3 scripts/sync_typst_lib.py          # Kopien aktualisieren
  python3 scripts/sync_typst_lib.py --check  # nur prüfen, Exit 1 bei Abweichung
"""
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
LIB = ROOT / "engine-compare" / "typst-lib"

TIAOMA = sorted(str(p.relative_to(LIB)) for p in (LIB / "vendor" / "tiaoma").rglob("*") if p.is_file())
MARK = ["kalibriermarke.typ"] + sorted(str(p.relative_to(LIB)) for p in (LIB / "kalibriermarke").glob("*") if p.is_file())

# Dateien je Baustein eines Layouts.
BLOCK_FILES = {
    "barcode": ["codes.typ", *TIAOMA],
    "calmark": [*MARK, *TIAOMA],
    "results": ["results.typ"],
    "price_calibration": ["price-list.typ"],
    "price_services": ["price-list.typ"],
    "price_articles": ["price-list.typ"],
    "price_conditions": ["price-list.typ"],
    "text_blocks": ["certificate.typ"],
    "environment": ["certificate.typ"],
    "standards": ["certificate.typ"],
    "legend": ["certificate.typ"],
}
# Dateien je Import einer handgeschriebenen Vorlage.
IMPORT_FILES = {
    '"jr.typ"': ["jr.typ"],
    '"codes.typ"': ["codes.typ"],
    '"results.typ"': ["results.typ"],
    '"kalibriermarke.typ"': MARK,
    "vendor/tiaoma/lib.typ": TIAOMA,
}
PROGRAM = {"main.typ": "layout-main.typ", "design.typ": "design.typ", "jr.typ": "jr.typ"}


def blocks_used(layout: dict) -> set[str]:
    """Bausteine eines Layouts, wie ReportLayoutBlocks::used() in calServer."""
    used = set()
    bands = [layout.get(edge) for edge in ("cover", "header", "footer") if isinstance(layout.get(edge), dict)]
    for section in layout.get("sections", []):
        if not isinstance(section, dict):
            continue
        if section.get("type") == "block":
            used.add(str(section.get("block", "")))
        elif section.get("type", "band") == "band":
            bands.append(section)
    for band in bands:
        for element in band.get("elements", []):
            if isinstance(element, dict) and element.get("type") == "block":
                used.add(str(element.get("block", "")))
    return used


def wanted(pkg: pathlib.Path) -> dict[str, str]:
    """Ziel im Paket -> Quelle in typst-lib."""
    files: dict[str, str] = {}
    layout_file = pkg / "layout.json"
    if layout_file.exists():
        files.update(PROGRAM)
        for block in sorted(blocks_used(json.loads(layout_file.read_text(encoding="utf-8")))):
            for name in BLOCK_FILES.get(block, []):
                files[name] = name
        return files
    text = "\n".join(f.read_text(encoding="utf-8") for f in pkg.glob("*.typ")
                     if f.name not in ("jr.typ", "codes.typ", "results.typ", "kalibriermarke.typ"))
    for marker, names in IMPORT_FILES.items():
        if marker in text:
            for name in names:
                files[name] = name
    # Eine Bibliotheksdatei importiert selbst: codes.typ und das
    # Kalibrierzeichen brauchen tiaoma.
    if "codes.typ" in files or "kalibriermarke.typ" in files:
        for name in TIAOMA:
            files[name] = name
    return files


def main() -> int:
    check = "--check" in sys.argv[1:]
    stale: list[str] = []
    extra: list[str] = []
    for pkg in sorted(ROOT.glob("*-CALSERVER")):
        if not (pkg / "main.typ").exists() and not (pkg / "layout.json").exists():
            continue
        files = wanted(pkg)
        for target, source in files.items():
            src = (LIB / source).read_bytes()
            copy = pkg / target
            if copy.exists() and copy.read_bytes() == src:
                continue
            stale.append(str(copy.relative_to(ROOT)))
            if not check:
                copy.parent.mkdir(parents=True, exist_ok=True)
                copy.write_bytes(src)
        # Bibliotheksdateien, die das Paket nicht (mehr) braucht.
        if (pkg / "layout.json").exists():
            shared = {"codes.typ", "results.typ", "price-list.typ", "certificate.typ", *MARK, *TIAOMA}
            for name in sorted(shared - set(files)):
                if (pkg / name).exists():
                    extra.append(str((pkg / name).relative_to(ROOT)))
                    if not check:
                        (pkg / name).unlink()
    if check and (stale or extra):
        for path in stale:
            print(f"veraltet: {path} (python3 scripts/sync_typst_lib.py)")
        for path in extra:
            print(f"überzählig: {path} (python3 scripts/sync_typst_lib.py)")
        return 1
    for path in stale:
        print(f"aktualisiert: {path}")
    for path in extra:
        print(f"entfernt: {path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
