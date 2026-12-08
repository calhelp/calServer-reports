#!/usr/bin/env python3
"""Prüft die Spaltenlisten (exports.json) der Typst-Pakete *-CALSERVER.

calServer schreibt CSV, CSVMeta und XLSX eines Typst-Berichts selbst aus dem
JSON-Datensatz; welche Zeilen und Spalten, sagt exports.json neben main.typ
(ADR 2026-12-08 „Tabellenformate ohne Runner“ in calServer-yii). Dieser Check
hält die Datei an dieselben Regeln wie calServer (ReportTableSpec) und prüft
gegen sample-data.json:

- die Zeilenliste (`rows`) findet in den Beispieldaten mindestens einen Eintrag,
- jede Spalte (`value`) trifft in mindestens einer Zeile einen Wert.

Eine Spalte, die nirgends trifft, ist fast immer ein Tippfehler im Pfad; sie
bliebe in jeder Ausgabe leer, ohne dass es jemand merkt.

Aufruf: python3 scripts/check_exports.py [PAKETORDNER ...]
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TYPES = {"text", "number", "date", "datetime", "boolean"}


def walk(value, path: str):
    for segment in path.split("."):
        if segment == "":
            continue
        if isinstance(value, dict) and segment in value:
            value = value[segment]
        elif isinstance(value, list) and segment.isdigit() and int(segment) < len(value):
            value = value[int(segment)]
        else:
            return None
    return value


def resolve(path: str, item, record, document):
    if path.startswith("$$."):
        return walk(document, path[3:])
    if path.startswith("$."):
        return walk(record, path[2:])
    return walk(item, path)


def as_list(value) -> list:
    if value is None:
        return []
    return value if isinstance(value, list) else [value]


def check_text(raw, where: str, errors: list[str]) -> None:
    if raw is None or isinstance(raw, str):
        return
    if isinstance(raw, dict) and raw and all(isinstance(v, str) for v in raw.values()):
        return
    errors.append(f"{where}: Beschriftung ist ein Text oder ein Objekt je Sprache")


def check_csv(raw, where: str, base: dict, errors: list[str]) -> dict:
    options = dict(base)
    if not isinstance(raw, dict):
        errors.append(f"{where} muss ein Objekt sein")
        return options
    for key, value in raw.items():
        if key == "delimiter":
            if not isinstance(value, str) or len(value) != 1 or value in '"\r\n':
                errors.append(f"{where}.delimiter muss genau ein Zeichen sein")
        elif key == "decimal":
            if value not in (".", ","):
                errors.append(f"{where}.decimal ist . oder ,")
        elif key in ("header", "bom"):
            if not isinstance(value, bool):
                errors.append(f"{where}.{key} ist true oder false")
        else:
            errors.append(f"{where}: unbekannter Schlüssel {key!r}")
            continue
        options[key] = value
    if options.get("delimiter") == options.get("decimal"):
        errors.append(f"{where}: Trennzeichen und Dezimalzeichen sind gleich")
    return options


def check_table(table, where: str, sample, errors: list[str]) -> None:
    if not isinstance(table, dict):
        errors.append(f"{where} ist kein Objekt")
        return
    check_text(table.get("title"), f"{where}title", errors)
    rows = table.get("rows")
    if rows is not None and (not isinstance(rows, str) or not rows.strip()):
        errors.append(f"{where}„rows“ muss ein Pfad sein")
        rows = None
    columns = table.get("columns")
    if not isinstance(columns, list) or not columns:
        errors.append(f"{where}„columns“ muss eine nicht leere Liste sein")
        return

    record = sample
    items = as_list(walk(record, rows)) if rows else [record]
    if sample is not None and rows and not items:
        errors.append(f"{where}„rows“ = {rows!r} findet in sample-data.json keine Einträge")

    for index, column in enumerate(columns, start=1):
        position = f"{where}Spalte {index}"
        if not isinstance(column, dict):
            errors.append(f"{position} ist kein Objekt")
            continue
        value = column.get("value")
        if not isinstance(value, str) or not value.strip():
            errors.append(f"{position} braucht „value“")
            continue
        if column.get("type", "text") not in TYPES:
            errors.append(f"{position}: unbekannter Typ {column.get('type')!r}")
        check_text(column.get("label"), position, errors)
        unknown = set(column) - {"label", "value", "type"}
        if unknown:
            errors.append(f"{position}: unbekannte Schlüssel {sorted(unknown)}")
        if sample is not None and items and all(
            resolve(value.strip(), item, record, sample) in (None, "") for item in items
        ):
            errors.append(f"{position} ({value!r}) trifft in sample-data.json keinen Wert")


def check_package(folder: Path) -> list[str]:
    spec_path = folder / "exports.json"
    errors: list[str] = []
    try:
        spec = json.loads(spec_path.read_text(encoding="utf-8-sig"))
    except (OSError, json.JSONDecodeError) as exc:
        return [f"{spec_path}: {exc}"]
    if not isinstance(spec, dict):
        return [f"{spec_path}: kein JSON-Objekt"]

    sample = None
    sample_path = folder / "sample-data.json"
    if sample_path.exists():
        sample = json.loads(sample_path.read_text(encoding="utf-8-sig"))

    if spec.get("version", 1) != 1:
        errors.append("Version muss 1 sein")
    known = {"version", "title", "rows", "columns", "sheets", "csv", "csvMeta"}
    unknown = set(spec) - known
    if unknown:
        errors.append(f"unbekannte Schlüssel {sorted(unknown)}")

    if "sheets" in spec:
        sheets = spec["sheets"]
        if not isinstance(sheets, list) or not sheets:
            errors.append("„sheets“ muss eine nicht leere Liste sein")
        else:
            for index, sheet in enumerate(sheets, start=1):
                check_table(sheet, f"Blatt {index}: ", sample, errors)
    else:
        check_table(spec, "", sample, errors)

    base = {"delimiter": ";", "header": True, "bom": True, "decimal": "."}
    csv = check_csv(spec.get("csv", {}), "csv", base, errors)
    check_csv(spec.get("csvMeta", {}), "csvMeta", csv, errors)

    return [f"{spec_path.relative_to(ROOT)}: {e}" for e in errors]


def main(argv: list[str]) -> int:
    folders = [Path(a).resolve() for a in argv] if argv else sorted(
        p.parent for p in ROOT.glob("*-CALSERVER/exports.json")
    )
    problems: list[str] = []
    for folder in folders:
        problems.extend(check_package(folder))
    for problem in problems:
        print(f"FEHLER {problem}")
    print(f"{len(folders)} exports.json geprüft, {len(problems)} Fehler")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
