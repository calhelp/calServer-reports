#!/usr/bin/env python3
"""Verteilt engine-compare/typst-lib/ in die Typst-Pakete (<NAME>-CALSERVER).

Pakete sind flach und eigenständig (der report-runner lädt nichts nach), darum
trägt jedes Paket, das die Bausteine nutzt, eine Kopie:
- jr.typ, wenn seine main.typ `#import "jr.typ"` enthält;
- codes.typ (Barcodes der Etiketten), wenn seine main.typ `#import "codes.typ"`
  enthält;
- vendor/tiaoma/ (Barcodes, QR), wenn eine seiner .typ-Dateien
  `vendor/tiaoma/lib.typ` importiert.

  python3 scripts/sync_typst_lib.py          # Kopien aktualisieren
  python3 scripts/sync_typst_lib.py --check  # nur prüfen, Exit 1 bei Abweichung
"""
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
LIB = ROOT / "engine-compare" / "typst-lib"
SOURCE = LIB / "jr.typ"
CODES = LIB / "codes.typ"
TIAOMA = ROOT / "engine-compare" / "typst-lib" / "vendor" / "tiaoma"


def main() -> int:
    check = "--check" in sys.argv[1:]
    master = SOURCE.read_bytes()
    stale = []
    for main_typ in sorted(ROOT.glob("*-CALSERVER/main.typ")):
        if '#import "jr.typ"' not in main_typ.read_text(encoding="utf-8"):
            continue
        copy = main_typ.parent / "jr.typ"
        if copy.exists() and copy.read_bytes() == master:
            continue
        stale.append(copy.relative_to(ROOT))
        if not check:
            copy.write_bytes(master)
    for main_typ in sorted(ROOT.glob("*-CALSERVER/main.typ")):
        if '#import "codes.typ"' not in main_typ.read_text(encoding="utf-8"):
            continue
        copy = main_typ.parent / "codes.typ"
        if copy.exists() and copy.read_bytes() == CODES.read_bytes():
            continue
        stale.append(copy.relative_to(ROOT))
        if not check:
            copy.write_bytes(CODES.read_bytes())
    for pkg in sorted(ROOT.glob("*-CALSERVER")):
        if not any("vendor/tiaoma/lib.typ" in f.read_text(encoding="utf-8") for f in pkg.glob("*.typ")):
            continue
        for src in sorted(p for p in TIAOMA.rglob("*") if p.is_file()):
            copy = pkg / "vendor" / "tiaoma" / src.relative_to(TIAOMA)
            if copy.exists() and copy.read_bytes() == src.read_bytes():
                continue
            stale.append(copy.relative_to(ROOT))
            if not check:
                copy.parent.mkdir(parents=True, exist_ok=True)
                copy.write_bytes(src.read_bytes())
    if check and stale:
        for path in stale:
            print(f"veraltet: {path} (python3 scripts/sync_typst_lib.py)")
        return 1
    for path in stale:
        print(f"aktualisiert: {path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
