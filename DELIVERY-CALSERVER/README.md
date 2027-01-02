# DELIVERY-CALSERVER: Lieferschein

Standardbericht für calServer V2, löst `DELIVERY-JSON-SAMPLE` ab. Vertrag `order-document v1.0`.

Seit 2026-12-19 eine **Vorlage als Layout**: Gestaltet wird in `layout.json`, und zwar im selben Format, das der
KI-Berichtseditor von calServer schreibt. Ein in der Berichtsverwaltung importierter Bericht aus diesem Paket lässt
sich dort im Editor öffnen und anpassen, mit seinen Parametern. Maße nach dem Maßblatt der Standardberichte, Familie
Brief (DIN 5008 Form B). Der Engine-Vergleich gegen die Jasper-Vorlage läuft weiter, das Paket geht aber eigene Wege
(`detached` in `engine-compare/cases.json`).

| Datei | Zweck |
|-------|-------|
| `layout.json` | die Vorlage als Layout (Format `calserver.report-layout` Version 1, Maße in pt) |
| `main.typ` | setzt `layout.json` mit `design.typ` (in allen Standardberichten gleich) |
| `design.typ`, `jr.typ` | Interpreter des Layouts und gemeinsame Bausteine (in allen Standardberichten gleich, zentral gepflegt, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog (`Company_footer`, `Show_fold_marks`), einzige Quelle der Parameter |
| `sample-data.json` | Beispieldatensatz; aus ihm kennt der Editor die Felder |
| `exports.json` | Zeilen und Spalten für CSV, CSVMeta und XLSX (schreibt calServer selbst) |

Ändern: im Berichtseditor von calServer oder direkt in `layout.json`; im Repository prüft danach
`python3 scripts/check_layouts.py` das Layout. In calServer: Bericht mit Grid `booking` anlegen, das ZIP dieses
Ordners hochladen. PDF barrierefrei getaggt (PDF/UA-1).
