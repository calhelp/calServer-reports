#!/usr/bin/env python3
"""Prüft die Vorlagen als Layout (layout.json in <NAME>-CALSERVER).

Ein Paket mit layout.json beschreibt seinen Bericht im Format
"calserver.report-layout" Version 1, dem Format des KI-Berichtseditors in
calServer; design.typ setzt es. Die volle Formatprüfung macht calServer
(ReportLayoutValidator) beim Öffnen. Hier steht, was die Bibliothek
zusätzlich verspricht:

  - Maßblatt (engine-compare/typst-lib/LAYOUT.md): jedes Paket gehört einer
    Familie an (FAMILIES unten). Datenblätter und Briefe haben dieselben
    Ränder; ein Brief hat Falzmarken und das Anschriftfeld nach DIN 5008
    Form B an seiner Stelle.
  - Geometrie: ids einmalig, jedes Element in seinem Band, Tabellen nicht
    breiter als der Inhalt, höchstens 120 Elemente und 30 Abschnitte.
  - Felder: jedes Feld, jede Liste und jede Quelle eines Bausteins steht in
    sample-data.json des Pakets. Aus den Beispieldaten baut calServer den
    Feldkatalog; ein Feld, das dort fehlt, kennt der Editor nicht.
  - Parameter: parameters.json ist ihre einzige Quelle (layout.json trägt
    keine). Jeder Parameter, den das Layout druckt oder abfragt, ist dort
    erklärt; nutzt das Layout einen Baustein, stehen dessen Parameter
    unverändert wie in engine-compare/typst-lib/blocks.json darin (bis auf
    order, die Reihenfolge im Paket).

  python3 scripts/check_layouts.py            # alle Pakete
  python3 scripts/check_layouts.py PAKET ...  # nur diese
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIB = ROOT / "engine-compare" / "typst-lib"

FORMAT = "calserver.report-layout"
FORMATS = ("date", "time", "number", "integer", "money", "percent", "signed", "upper", "month", "month_short", "year", "first_word", "lines", "html", "quantity")
RULE_MODES = ("present", "empty", "equals", "not_equals", "contains", "not_contains")
MAX_RULES = 4
MAX_HIGHLIGHTS = 6
MAX_VALUES = 10
MAX_ELEMENTS = 120
MAX_SECTIONS = 30
ID = re.compile(r"^[a-z][a-z0-9_]{0,23}$")
RESERVED = {"page", "title", "header", "footer", "cover"}
# Plätze, die calServer nach dem Erzeugen füllt (Freigabe, ADR 2026-11-26).
SLOTS = ("stamp.release_name", "stamp.release_date", "stamp.release_signature")
TOL = 0.05

PT_PER_MM = 72 / 25.4
PAPERS = {"a4": (595, 842), "a5": (420, 595), "letter": (612, 792)}


def mm(v: float) -> float:
    return v * PT_PER_MM


# Maßblatt: Ränder der Familien Datenblatt und Brief (A4 hoch).
MARGIN = {"left": mm(25), "right": mm(20), "top": mm(30), "bottom": mm(30)}
# Brief DIN 5008 Form B: Anschriftfeld 45 mm vom oberen Blattrand, 80 x 45 mm,
# an der Schreibkante (linker Rand 25 mm).
ADDRESS = {"x": 0.0, "y": mm(45) - MARGIN["top"], "w": mm(80), "h": mm(45)}

# Familie je Paket. Etikett und Kalibrierschein haben eigene Maße; für sie
# gelten hier nur Geometrie, Felder und Parameter.
FAMILIES = {
    "INVENTORY-CALSERVER": "sheet",
    "KALIBRIERKONTROLLBLATT-CALSERVER": "sheet",
    "SUBORDINATE-INVENTORY-CALSERVER": "sheet",
    "REPAIR-CALSERVER": "sheet",
    "MAINTENANCE-CALSERVER": "sheet",
    "PRICE-LIST-CALSERVER": "sheet",
    "DELIVERY-CALSERVER": "letter",
    "FREE-DELIVERY-CALSERVER": "letter",
    "ORDER-CALSERVER": "letter",
    "LOCATION-CALSERVER": "letter",
    "DAKKS-CALSERVER": "certificate",
}
LABEL_PREFIX = "STICKER-"

BLOCK_ELEMENTS = {"address", "barcode", "calmark", "stamp", "logo", "custom_fields", "page_number",
                  "text_blocks", "environment", "standards", "legend"}
CODES = ("qr", "datamatrix", "code128", "code39")
# Abschnitts-Bausteine: Liste, ohne die sie nichts drucken, und Mindestbreite.
BLOCK_SECTIONS = {
    "results": ("results", 535.0),
    "price_calibration": ("list.calibration", 400.0),
    "price_services": ("list.services", 400.0),
    "price_articles": ("list.articles", 400.0),
    "price_conditions": ("list.surcharges", 0.0),
}

errors: list[str] = []


def err(pkg: str, where: str, text: str) -> None:
    errors.append(f"{pkg}/layout.json {where}: {text}")


def family_of(pkg: str) -> str | None:
    if pkg.startswith(LABEL_PREFIX):
        return "label"
    return FAMILIES.get(pkg)


def resolve(data: object, path: str) -> tuple[bool, object]:
    v = data
    for key in path.split("."):
        if isinstance(v, dict) and key in v:
            v = v[key]
        else:
            return False, None
    return True, v


class Check:
    def __init__(self, pkg: Path):
        self.pkg = pkg
        self.name = pkg.name
        self.layout = json.loads((pkg / "layout.json").read_text(encoding="utf-8"))
        sample = pkg / "sample-data.json"
        self.sample = json.loads(sample.read_text(encoding="utf-8")) if sample.exists() else None
        manifest = pkg / "parameters.json"
        self.declared: dict[str, dict] = {}
        if manifest.exists():
            for entry in json.loads(manifest.read_text(encoding="utf-8")).get("parameters", []):
                if isinstance(entry, dict) and isinstance(entry.get("name"), str):
                    self.declared[entry["name"]] = entry
        self.ids: set[str] = set()
        self.elements = 0
        self.params: set[str] = set()
        self.blocks: set[str] = set()
        self.page_refs: list[tuple[str, str]] = []

    # ── Grundlagen ──

    def err(self, where: str, text: str) -> None:
        err(self.name, where, text)

    def id(self, raw: object, where: str) -> None:
        if not isinstance(raw, str) or not ID.match(raw) or raw in RESERVED:
            self.err(where, f"id „{raw}“: a-z, 0-9 und _, höchstens 24 Zeichen, nicht page/title/header/footer/cover")
        elif raw in self.ids:
            self.err(where, f"id „{raw}“ ist doppelt")
        else:
            self.ids.add(raw)

    def field(self, path: object, where: str, scope: object = None) -> None:
        if not isinstance(path, str) or path == "":
            self.err(where, "Feld fehlt")
            return
        if self.sample is None:
            return
        found, _ = resolve(self.sample if scope is None else scope, path)
        if not found:
            self.err(where, f"Feld „{path}“ fehlt in sample-data.json")

    def rule(self, rule: object, where: str, rows: list | None = None) -> None:
        """Eine Regel über ein Feld oder einen Parameter. rows: die Zeilen
        einer Tabelle, wenn das Feld in der Zeile liegt."""
        if not isinstance(rule, dict):
            self.err(where, "eine Regel ist ein Objekt")
            return
        mode = rule.get("is", "present")
        if mode not in RULE_MODES:
            self.err(where, f"is „{mode}“ unbekannt")
        if "value_field" in rule:
            # Vergleich mit einem zweiten Feld statt mit einem festen Wert.
            if mode not in ("equals", "not_equals") or "value" in rule:
                self.err(where, "value_field nur mit equals oder not_equals und ohne value")
            self.rule({"field": rule["value_field"]}, where + ".value_field", rows)
        if isinstance(rule.get("value"), list):
            # Eine Liste von Werten: equals heißt eins davon, not_equals keins.
            values = rule["value"]
            if mode not in ("equals", "not_equals", "contains", "not_contains") or not 1 <= len(values) <= MAX_VALUES \
                    or not all(isinstance(v, str) for v in values):
                self.err(where, f"eine Liste in value hat 1 bis {MAX_VALUES} Texte und gilt mit equals, not_equals, contains oder not_contains")
        if "param" in rule:
            self.params.add(str(rule["param"]))
        elif "field" in rule and rows is not None:
            if rows and not any(resolve(r, str(rule["field"]))[0] for r in rows if isinstance(r, dict)):
                self.err(where, f"Feld „{rule['field']}“ fehlt in den Zeilen")
        elif "field" in rule:
            self.field(rule["field"], where)
            if self.sample is not None:
                _, value = resolve(self.sample, str(rule["field"]))
                if isinstance(value, list) and mode not in ("present", "empty"):
                    self.err(where, "eine Liste in show kennt nur present (hat Zeilen) und empty")
        else:
            self.err(where, "eine Regel braucht field oder param")

    def show(self, rule: object, where: str) -> None:
        """Eine Regel oder eine Liste von Regeln, die alle gelten müssen."""
        if rule is None:
            return
        rules = rule if isinstance(rule, list) else [rule]
        if not rules or len(rules) > MAX_RULES:
            self.err(where, f"show ist eine Regel oder eine Liste von 1 bis {MAX_RULES} Regeln")
        for i, r in enumerate(rules):
            self.rule(r, f"{where}.show" + (f"[{i}]" if isinstance(rule, list) else ""))

    def highlight(self, rules: object, where: str, rows: list | None = None) -> None:
        if rules is None:
            return
        if not isinstance(rules, list) or not rules or len(rules) > MAX_HIGHLIGHTS:
            self.err(where, f"highlight ist eine Liste von 1 bis {MAX_HIGHLIGHTS} Regeln")
            return
        for i, h in enumerate(rules):
            at = f"{where}.highlight[{i}]"
            self.rule(h, at, rows)
            if isinstance(h, dict) and not any(k in h for k in ("color", "weight", "style")):
                self.err(at, "eine Hervorhebung setzt color, weight oder style")

    def format(self, fmt: object, where: str) -> None:
        if fmt is not None and fmt not in FORMATS:
            self.err(where, f"Format „{fmt}“ unbekannt ({', '.join(FORMATS)})")

    def pieces(self, content: object, where: str, rows: list | None = None) -> None:
        """Inhalt aus Stücken. rows: die Zeilen einer Tabelle, wenn die
        Felder in der Zeile liegen (Gruppenkopf)."""
        for i, piece in enumerate(content if isinstance(content, list) else []):
            at = f"{where}.content[{i}]"
            if not isinstance(piece, dict):
                self.err(at, "ein Stück ist ein Objekt")
                continue
            if any(k in piece for k in ("prefix", "suffix", "sep", "style", "weight")) and "field" not in piece:
                self.err(at, "prefix, suffix, sep, style und weight nur an einem Feld")
            # Ein Stück mit eigener Regel steht nur, wenn sie gilt.
            self.show(piece.get("show"), at)
            if "format" in piece and "page" in piece:
                self.err(at, "eine Seitenzahl hat kein Format")
            if "text" in piece and piece.get("format") not in (None, "html"):
                self.err(at, "fester Text kennt nur das Format html")
            if "page_of" in piece:
                # „ab Seite {0}“: Seite, auf der der Abschnitt beginnt.
                self.page_refs.append((str(piece["page_of"]), at))
                if "{0}" not in str(piece.get("text", "{0}")):
                    self.err(at, "page_of braucht {0} im Text")
            for key in ("prefix", "suffix", "sep"):
                if key in piece and not isinstance(piece[key], str):
                    self.err(at, f"{key} ist Text")
            if piece.get("style", "normal") not in ("normal", "italic"):
                self.err(at, "style ist normal oder italic")
            if piece.get("weight", "regular") not in ("regular", "bold"):
                self.err(at, "weight ist regular oder bold")
            if "fallback" in piece and "field" not in piece:
                self.err(at, "fallback nur an einem Feld")
            if "field" in piece:
                for key in ("field", "fallback"):
                    if key not in piece:
                        continue
                    if rows is None:
                        self.field(piece[key], at)
                    else:
                        self.rule({"field": piece[key]}, at, rows)
                self.format(piece.get("format"), at)
            elif "param" in piece:
                self.params.add(str(piece["param"]))
                self.format(piece.get("format"), at)
                # Vorsatz und Einheit liegen neben einem Feld, nicht neben
                # einem Parameter.
                if piece.get("format") == "quantity":
                    self.err(at, "quantity nur an einem Feld (Vorsatz und Einheit aus <feld>_p und <feld>_u)")

    # ── Seite ──

    def page(self) -> tuple[float, float]:
        page = self.layout.get("page", {})
        paper = page.get("paper", "a4")
        if paper == "custom":
            width, height = float(page.get("width", 0)), float(page.get("height", 0))
        elif paper in PAPERS:
            width, height = PAPERS[paper]
            if page.get("orientation") == "landscape":
                width, height = height, width
        else:
            self.err("page.paper", f"„{paper}“ unbekannt")
            width, height = PAPERS["a4"]
        margin = page.get("margin", {})
        family = family_of(self.name)
        if family is None:
            self.err("page", "Familie fehlt im Maßblatt (FAMILIES in scripts/check_layouts.py)")
        if family in ("sheet", "letter"):
            if paper != "a4" or page.get("orientation", "portrait") != "portrait":
                self.err("page", "Datenblatt und Brief sind A4 hoch")
            for side, want in MARGIN.items():
                if abs(float(margin.get(side, -1)) - want) > TOL:
                    self.err(f"page.margin.{side}", f"{margin.get(side)} statt {want:.2f} pt laut Maßblatt")
        if family == "letter" and page.get("fold_marks") is not True:
            self.err("page.fold_marks", "ein Brief hat Falzmarken")
        content_w = width - float(margin.get("left", 40)) - float(margin.get("right", 40))
        content_h = height - float(margin.get("top", 40)) - float(margin.get("bottom", 40))
        return content_w, content_h

    # ── Bänder ──

    def element(self, e: dict, where: str, band_h: float, cw: float) -> None:
        self.elements += 1
        self.id(e.get("id"), where)
        kind = e.get("type", "text")
        if kind not in ("text", "line", "rect", "block"):
            self.err(where, f"Elementtyp „{kind}“ unbekannt")
            return
        x, y, w = float(e.get("x", 0)), float(e.get("y", 0)), float(e.get("w", 0))
        h = 0.0 if kind == "line" else float(e.get("h", 0))
        if x + w > cw + TOL:
            self.err(where, f"ragt rechts aus dem Inhalt ({x + w:.2f} > {cw:.2f} pt)")
        if y + h > band_h + TOL:
            self.err(where, f"ragt unten aus dem Band ({y + h:.2f} > {band_h:.2f} pt)")
        self.show(e.get("show"), where)
        if kind == "text":
            self.pieces(e.get("content"), where)
            self.highlight(e.get("highlight"), where)
            if e.get("valign", "top") not in ("top", "middle", "bottom"):
                self.err(where, "valign ist top, middle oder bottom")
            if e.get("shrink", False) not in (True, False) or (e.get("shrink") and e.get("stretch")):
                self.err(where, "shrink ist true oder fehlt und schließt stretch aus")
            if e.get("align", "left") not in ("left", "center", "right", "justify"):
                self.err(where, "align ist left, center, right oder justify")
            if "slot" in e and e["slot"] not in SLOTS:
                self.err(where, f"slot ist {', '.join(SLOTS)}")
        if kind == "rect":
            radius = e.get("radius", 0)
            if not isinstance(radius, (int, float)) or radius < 0:
                self.err(where, "radius ist eine Zahl ab 0 (pt)")
            stroke = e.get("stroke", 1)
            if not isinstance(stroke, (int, float)) or not 0 <= stroke <= 10:
                self.err(where, "stroke ist eine Linienstärke von 0 bis 10 pt")
            if "fill_param" in e:
                # Füllfarbe aus einem Parameter (#rrggbb), fill ist der Rückfall.
                if not isinstance(e["fill_param"], str) or not e["fill_param"]:
                    self.err(where, "fill_param nennt einen Parameter")
                else:
                    self.params.add(e["fill_param"])
        if kind == "block":
            block = e.get("block")
            if block not in BLOCK_ELEMENTS:
                self.err(where, f"Baustein „{block}“ unbekannt")
                return
            self.blocks.add(block)
            options = e.get("options", {})
            if block == "address":
                if options.get("sender") == "@parameters":
                    # Absender aus den Parametern Company_* (Modul address_sender).
                    self.blocks.add("address_sender")
                    options = {k: v for k, v in options.items() if k != "sender"}
                if options.get("contact_field"):
                    self.field(options["contact_field"], where + ".options.contact_field")
                for key in ("source", "sender"):
                    if options.get(key):
                        found, value = resolve(self.sample, options[key]) if self.sample is not None else (True, {})
                        if not found or not isinstance(value, dict):
                            self.err(where, f"options.{key} „{options[key]}“ ist kein Objekt in sample-data.json")
            elif block == "barcode":
                self.field(options.get("field"), where + ".options.field")
                if options.get("code", "qr") not in CODES:
                    self.err(where, f"options.code ist {', '.join(CODES)}")
                if "code_field" in options:
                    # Codeart aus dem Datensatz (Barcode-Einstellungen).
                    self.field(options["code_field"], where + ".options.code_field")
                if options.get("ecc", "L") not in ("L", "M", "Q", "H"):
                    self.err(where, "options.ecc ist L, M, Q oder H")
            elif block == "calmark":
                form = options.get("form", "horizontal")
                if form not in ("horizontal", "vertical", "auto"):
                    self.err(where, "options.form ist horizontal, vertical oder auto")
                if form == "auto":
                    # Kasten oder Marke nach den Parametern des Scheins.
                    self.blocks.add("calmark_style")
                for key in ("qr", "landscape", "enlarge"):
                    if options.get(key, False) not in (True, False):
                        self.err(where, f"options.{key} ist true oder false")
                stroke = options.get("stroke", 1)
                if not isinstance(stroke, (int, float)) or not 0.25 <= stroke <= 3:
                    self.err(where, "options.stroke ist eine Linienstärke von 0,25 bis 3 pt")
            elif block == "logo":
                # Das Logo legt calServer beim Erzeugen ins Paket (Parameter
                # Report_logo); das Layout sagt nur, wo es steht.
                if options.get("align", "left") not in ("left", "center", "right"):
                    self.err(where, "options.align ist left, center oder right")
                if set(options) - {"align"}:
                    self.err(where, "Das Logo kennt nur options.align")
            elif block == "page_number":
                if options.get("place", "header") not in ("header", "footer"):
                    self.err(where, "options.place ist header oder footer")
            elif block == "text_blocks":
                name = options.get("param")
                if not isinstance(name, str) or not name:
                    self.err(where, "options.param nennt den Parameter mit den Textbausteinen")
                else:
                    self.params.add(name)
            elif block == "custom_fields":
                # Zusatzfelder des Belegs, Auswahl über Info_fields_top/_bottom.
                self.field("document.custom_fields_list", where)
                if options.get("place", "bottom") not in ("top", "bottom"):
                    self.err(where, "options.place ist top oder bottom")
                label_w = options.get("label_w", 85)
                if not isinstance(label_w, (int, float)) or not 20 <= label_w <= w:
                    self.err(where, "options.label_w ist eine Breite in pt zwischen 20 und der Breite des Bausteins")

    def band(self, band: dict, where: str, cw: float) -> None:
        height = float(band.get("height", 0))
        if band.get("collapse", True) not in (True, False):
            self.err(where, "collapse ist true oder false")
        for i, e in enumerate(band.get("elements", [])):
            if isinstance(e, dict):
                self.element(e, f"{where}.elements[{i}]", height, cw)

    def table(self, section: dict, where: str, cw: float) -> None:
        self.elements += 1
        rows = section.get("rows")
        self.field(rows, where + ".rows")
        sample_rows = resolve(self.sample, str(rows))[1] if self.sample is not None else None
        width = float(section.get("x", 0))
        for i, c in enumerate(section.get("columns", [])):
            self.id(c.get("id"), f"{where}.columns[{i}]")
            width += float(c.get("w", 0))
            kind = c.get("kind", "field")
            if kind not in ("field", "number", "check"):
                self.err(f"{where}.columns[{i}]", f"Spaltenart „{kind}“ unbekannt (field, number, check)")
            if kind != "field":
                continue
            self.format(c.get("format"), f"{where}.columns[{i}]")
            self.highlight(c.get("highlight"), f"{where}.columns[{i}]",
                           sample_rows if isinstance(sample_rows, list) else [])
            if isinstance(sample_rows, list) and sample_rows:
                for key in ("field", "fallback"):
                    if key == "fallback" and key not in c:
                        continue
                    if not any(resolve(r, str(c.get(key)))[0] for r in sample_rows if isinstance(r, dict)):
                        self.err(f"{where}.columns[{i}]", f"Feld „{c.get(key)}“ fehlt in den Zeilen von „{rows}“")
        if width > cw + TOL:
            self.err(where, f"Spalten sind {width:.2f} pt breit, der Inhalt {cw:.2f} pt")
        group = section.get("group")
        if group is not None:
            # Gruppenkopf: Feld und Inhalt aus der Zeile.
            rows_ = sample_rows if isinstance(sample_rows, list) else []
            if not isinstance(group, dict) or not isinstance(group.get("field"), str):
                self.err(where + ".group", "group braucht field (in der Zeile)")
            else:
                self.rule({"field": group["field"]}, where + ".group", rows_)
                self.pieces(group.get("content", []), where + ".group", rows_)
                # Eine Regel am Gruppenkopf fragt den Datensatz, nicht die Zeile.
                self.show(group.get("show"), where + ".group")

    def letter(self) -> None:
        sections = self.layout.get("sections", [])
        first = sections[0] if sections and isinstance(sections[0], dict) else {}
        found = [e for e in first.get("elements", []) if isinstance(e, dict) and e.get("block") == "address"]
        if len(found) != 1:
            self.err("sections[0]", "ein Brief hat im ersten Band genau ein Anschriftfeld (Baustein address)")
            return
        for key, want in ADDRESS.items():
            if abs(float(found[0].get(key, -1)) - want) > TOL:
                self.err("sections[0] anschrift", f"{key} = {found[0].get(key)} statt {want:.2f} pt (DIN 5008 Form B)")

    # ── Ganzes ──

    def run(self) -> None:
        if self.layout.get("format") != FORMAT or self.layout.get("version") != 1:
            self.err("format", f"format „{FORMAT}“, version 1")
            return
        if self.sample is None:
            self.err("", "sample-data.json fehlt neben layout.json")
        if "parameters" in self.layout:
            self.err("parameters", "die Parameter stehen nur in parameters.json")
        cw, _ = self.page()
        title = self.layout.get("title", {})
        if not str(title.get("text", "")).strip():
            self.err("title", "der Dokumenttitel fehlt (PDF/UA)")
        if "field" in title:
            self.field(title["field"], "title.field")
        for edge in ("cover", "header", "footer"):
            if isinstance(self.layout.get(edge), dict):
                self.band(self.layout[edge], edge, cw)
        sections = self.layout.get("sections", [])
        if not sections:
            self.err("sections", "mindestens ein Abschnitt")
        if len(sections) > MAX_SECTIONS:
            self.err("sections", f"höchstens {MAX_SECTIONS} Abschnitte")
        for i, s in enumerate(sections):
            where = f"sections[{i}]"
            if not isinstance(s, dict):
                self.err(where, "ein Abschnitt ist ein Objekt")
                continue
            self.id(s.get("id"), where)
            self.show(s.get("show"), where)
            for key in ("break_before", "break_after"):
                if s.get(key, False) not in (True, False):
                    self.err(where, f"{key} ist true oder false")
            kind = s.get("type", "band")
            if kind == "band":
                self.band(s, where, cw)
            elif kind == "table":
                self.table(s, where, cw)
            elif kind == "block" and s.get("block") in BLOCK_SECTIONS:
                needs, min_width = BLOCK_SECTIONS[s["block"]]
                self.blocks.add(s["block"])
                self.field(needs, where)
                if cw + TOL < min_width:
                    self.err(where, f"der Baustein braucht {min_width:.0f} pt Inhaltsbreite")
            else:
                self.err(where, f"Abschnitt „{kind}“ unbekannt")
        section_ids = {s.get("id") for s in sections if isinstance(s, dict)}
        for target, at in self.page_refs:
            if target not in section_ids:
                self.err(at, f"page_of „{target}“ ist kein Abschnitt")
        if self.elements > MAX_ELEMENTS:
            self.err("sections", f"{self.elements} Elemente und Tabellen, höchstens {MAX_ELEMENTS}")
        if family_of(self.name) == "letter":
            self.letter()
        if self.layout.get("page", {}).get("fold_marks") is True:
            self.blocks.add("fold_marks")
        self.parameters()

    def parameters(self) -> None:
        for name in sorted(self.params):
            if name not in self.declared:
                self.err("parameters", f"Parameter „{name}“ ist in parameters.json nicht erklärt")
        modules = json.loads((LIB / "blocks.json").read_text(encoding="utf-8"))
        for block in sorted(self.blocks):
            for entry in modules.get(block, []):
                mine = self.declared.get(entry["name"])
                if mine is None:
                    self.err("parameters", f"Baustein {block}: Parameter „{entry['name']}“ fehlt in parameters.json")
                elif strip_order(mine) != strip_order(entry):
                    self.err("parameters", f"Baustein {block}: „{entry['name']}“ weicht von typst-lib/blocks.json ab")


def strip_order(entry: dict) -> dict:
    """Ein Modul-Parameter ohne order: die Reihenfolge im Parameter-Editor
    bestimmt das Paket, alles andere kommt unverändert aus blocks.json."""
    return {k: v for k, v in entry.items() if k != "order"}


def layout_params(pkg: Path) -> set[str]:
    """Parameter, die ein Layout nutzt, samt Modulen seiner Bausteine (für
    check_parameters_manifest.py)."""
    check = Check(pkg)
    check.run()
    modules = json.loads((LIB / "blocks.json").read_text(encoding="utf-8"))
    names = set(check.params)
    for block in check.blocks:
        names.update(entry["name"] for entry in modules.get(block, []))
    return names


def main(argv: list[str]) -> int:
    pkgs = [ROOT / a for a in argv] if argv else sorted(p for p in ROOT.glob("*-CALSERVER") if (p / "layout.json").exists())
    for pkg in pkgs:
        try:
            Check(pkg).run()
        except (OSError, json.JSONDecodeError, ValueError, TypeError) as e:
            errors.append(f"{pkg.name}/layout.json: nicht lesbar: {e}")
    for line in errors:
        print(f"FEHLER: {line}")
    print(f"{len(pkgs)} Layout(s) geprüft, {len(errors)} Fehler")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
