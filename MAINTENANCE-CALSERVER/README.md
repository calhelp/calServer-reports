# MAINTENANCE-CALSERVER: Wartungsprotokoll

Standardbericht für calServer V2, löst `MAINTENANCE-JSON-SAMPLE` ab. Vertrag `repair-report` (Block `maintenance`).

Seit 2026-12-19 eine **Vorlage als Layout**: Gestaltet wird in `layout.json`, nicht in Typst, und zwar im selben
Format, das der KI-Berichtseditor von calServer schreibt. Ein in der Berichtsverwaltung importierter Bericht aus
diesem Paket lässt sich dort im Editor öffnen und anpassen, mit seinen Parametern. Maße nach dem Maßblatt
(`engine-compare/typst-lib/LAYOUT.md`), Familie Datenblatt. Das Ergebnis des Wartungslaufs steht farbig
(`highlight`, der Text sagt dasselbe), mit Rückfall auf das Urteil älterer Läufe; die Prüfpunkte aus
`maintenance.run.points` stehen als Tabelle mit Abschnittsköpfen (`group`). Der Engine-Vergleich gegen die
Jasper-Vorlage läuft weiter, das Paket geht aber eigene Wege (`detached` in `engine-compare/cases.json`).

| Datei | Zweck |
|-------|-------|
| `layout.json` | die Vorlage als Layout (Format `calserver.report-layout` Version 1, Maße in pt) |
| `main.typ` | setzt `layout.json` mit `design.typ` (Kopie von `engine-compare/typst-lib/layout-main.typ`) |
| `design.typ`, `jr.typ` | Interpreter des Layouts und gemeinsame Bausteine (Kopien aus `engine-compare/typst-lib/`, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog (`Company_footer`), einzige Quelle der Parameter |
| `sample-data.json` | Beispieldatensatz; aus ihm kennt der Editor die Felder |
| `exports.json` | Zeilen und Spalten für CSV, CSVMeta und XLSX (schreibt calServer selbst) |

Ändern: `layout.json` bearbeiten, `python3 scripts/check_layouts.py` und `python3 scripts/sync_typst_lib.py --check`
laufen lassen. In calServer: Bericht mit Grid `repair` anlegen, das ZIP dieses Ordners hochladen. PDF barrierefrei
getaggt (PDF/UA-1).
