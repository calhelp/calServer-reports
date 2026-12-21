#!/usr/bin/env python3
"""Katalog der Vorlagen für den calServer Hub (hub.json).

Seit 2026-12-21 gibt es die Vorlagen dieses Repositories nur noch im calServer
Hub (devices.calserver.com): kostenlos, aber erst nach Anmeldung im Portal und
Freischaltung des Kontos. Öffentlich zeigt der Hub nur Titel, Kategorie,
Beschreibung und das Vorschaubild jeder Vorlage, als Ansicht dessen, was es zu
calServer gibt.

Dieses Skript liest die Downloads-Seite, die `publish-downloads.yml` baut
(`latest.json`, `files/`, `info/`), dazu die Vorschaubilder aus
`build_previews.py`, und schreibt `hub.json` daneben. Der Workflow legt den
ganzen Ordner auf den Zweig `hub`; der Hub liest ihn je Commit über die
GitHub-API, wie die Pakete der Gerätebibliothek vom Zweig `packages`.

Aufruf:

  python3 scripts/build_hub_catalog.py site/downloads

Die Kategorien sind dieselben wie auf der bisherigen Downloads-Seite
(`downloads/index.html`, getCategory); eine Änderung gehört in beide.
"""

from __future__ import annotations

import json
import sys
from datetime import datetime, timezone
from pathlib import Path

FORMAT_VERSION = 1

LEGACY_CATEGORY = "calServer V1 (Legacy)"
FALLBACK_CATEGORY = "Weitere"

# Reihenfolge = Anzeigereihenfolge im Hub. `slug` ist der stabile Bezeichner
# für Filter und Adressen, `name` und `note` sind Anzeigetext.
CATEGORIES = [
    ("berichte", "Kalibrier- & Zertifikatsberichte",
     "Kalibrierscheine und Kontrollblätter. Import in der Berichtsverwaltung."),
    ("inventar", "Geräte & Inventar",
     "Datenblätter und Inventarlisten, auch mit untergeordneten Geräten."),
    ("belege", "Aufträge & Belege",
     "Auftragsbeleg, Lieferschein, Reparaturbericht, Wartungsprotokoll, Preisliste und Leihschein."),
    ("etiketten", "Sticker & Etiketten",
     "Etikettenvorlagen für Zebra-Drucker und DAkkS-Aufkleber."),
    ("pruefplaene", "Prüfpläne",
     "Prüfplan-Pakete, keine Berichte. Import unter Kalibrierungen → Prüfpläne."),
    ("kategorien", "Kategorien",
     "Kategoriebäume samt Feldfunktionen je Kategorie. Import unter Administration → Kategorien."),
    ("status", "Status",
     "Statusmodelle je Modul: Statusliste, Feldfunktionen, Folgeaktionen. Import unter Administration → Statusverwaltung."),
    ("tickets", "Ticketmanagement",
     "Vorgangsarten, Themenfelder, Prioritäten und die Risikobewertung samt Matrix und Formel. Import unter Administration → Ticket-Verwaltung."),
    ("wiki", "Wiki-Vorlagen",
     "Wiki-Pakete, keine Berichte. Import unter Wiki → Importieren."),
    ("weitere", FALLBACK_CATEGORY,
     "Pakete ohne feste thematische Zuordnung."),
    ("v1", LEGACY_CATEGORY,
     "Vorlagen für calServer V1 mit eingebettetem SQL. Sie erhalten nur noch Bugfixes; neue Vorlagen entstehen für V2."),
]

SLUG_BY_NAME = {name: slug for slug, name, _ in CATEGORIES}


def category(artifact_name: str) -> str:
    """Kategorie eines Artefakts, Spiegel von getCategory in downloads/index.html."""
    name = artifact_name.lower()
    if "pruefplan" in name:
        return "Prüfpläne"
    if name.startswith("wiki-"):
        return "Wiki-Vorlagen"
    if name.startswith("category-"):
        return "Kategorien"
    if name.startswith("status-"):
        return "Status"
    if name.startswith("ticket-config-"):
        return "Ticketmanagement"
    if not name.endswith("-calserver"):
        return LEGACY_CATEGORY
    if "sticker" in name:
        return "Sticker & Etiketten"
    if "dakks" in name or "kalibrierkontrollblatt" in name:
        return "Kalibrier- & Zertifikatsberichte"
    if "inventory" in name:
        return "Geräte & Inventar"
    if any(k in name for k in ("order", "delivery", "repair", "maintenance", "price-list", "location")):
        return "Aufträge & Belege"
    return FALLBACK_CATEGORY


def build(downloads: Path) -> dict:
    latest = json.loads((downloads / "latest.json").read_text(encoding="utf-8"))
    previews = downloads / "previews"
    items = []
    for a in latest.get("artifacts", []):
        name = a["name"]
        cat = category(name)
        preview = previews / f"{name}.png"
        items.append({
            "name": name,
            "title": a.get("title") or name,
            "category": SLUG_BY_NAME[cat],
            "description": a.get("description") or "",
            "filename": a["filename"],
            "size_bytes": a["sizeBytes"],
            "sha256": a["sha256"],
            "file": a["url"],
            "info": a.get("infoUrl"),
            "preview": f"previews/{name}.png" if preview.is_file() else None,
            "last_modified": a.get("lastModified"),
            "legacy": cat == LEGACY_CATEGORY,
        })
    order = {slug: i for i, (slug, _, _) in enumerate(CATEGORIES)}
    items.sort(key=lambda i: (order[i["category"]], i["title"].lower()))
    used = {i["category"] for i in items}
    out = {
        "format": "calserver-templates",
        "format_version": FORMAT_VERSION,
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "commit": latest.get("commitSha"),
        "categories": [{"slug": s, "name": n, "note": note} for s, n, note in CATEGORIES if s in used],
        "items": items,
    }
    collection = latest.get("collection")
    if collection:
        out["collection"] = {
            "filename": collection["filename"],
            "size_bytes": collection.get("sizeBytes"),
            "sha256": collection.get("sha256"),
            "file": collection["url"],
            "packages": len(collection.get("packages") or []),
        }
    return out


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print(__doc__, file=sys.stderr)
        return 2
    downloads = Path(argv[1])
    catalog = build(downloads)
    if not catalog["items"]:
        print("hub.json: keine Vorlagen gefunden", file=sys.stderr)
        return 1
    for item in catalog["items"]:
        if not (downloads / item["file"]).is_file():
            print(f"hub.json: Datei fehlt: {item['file']}", file=sys.stderr)
            return 1
    (downloads / "hub.json").write_text(json.dumps(catalog, ensure_ascii=False, indent=2), encoding="utf-8")
    with_preview = sum(1 for i in catalog["items"] if i["preview"])
    print(f"hub.json: {len(catalog['items'])} Vorlagen, {with_preview} mit Vorschau")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
