#!/usr/bin/env python3
"""Verteilt engine-compare/typst-lib/jr.typ in die Typst-Pakete (<NAME>-CALSERVER).

Pakete sind flach und eigenständig (der report-runner lädt nichts nach), darum
trägt jedes Paket, das die Bausteine nutzt, eine Kopie. Ein Paket nutzt sie,
wenn seine main.typ `#import "jr.typ"` enthält.

  python3 scripts/sync_typst_lib.py          # Kopien aktualisieren
  python3 scripts/sync_typst_lib.py --check  # nur prüfen, Exit 1 bei Abweichung
"""
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOURCE = ROOT / "engine-compare" / "typst-lib" / "jr.typ"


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
    if check and stale:
        for path in stale:
            print(f"veraltet: {path} (python3 scripts/sync_typst_lib.py)")
        return 1
    for path in stale:
        print(f"aktualisiert: {path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
