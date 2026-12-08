# INVENTORY-CALSERVER: Geräte-Datenblatt als Typst-Vorlage

Nachbau von `INVENTORY-JSON-SAMPLE` in [Typst](https://typst.app) für die zweite Engine des
report-runners (ab Runner 2.5.0). Vertrag `inventory-datasheet`, Bänder und Feldlagen wie im JRXML; der
Engine-Vergleich (`engine-compare/cases.json`) hält beide gleich. Ein Textfeld ohne Stretch zeigt wie bei Jasper nur die Zeilen, die in seine Höhe passen.

| Datei | Zweck |
|-------|-------|
| `main.typ` | die Vorlage |
| `jr.typ` | gemeinsame Bausteine aller `*-CALSERVER`-Pakete (Kopie von `engine-compare/typst-lib/jr.typ`, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog |
| `sample-data.json` | Beispieldatensatz |
| `exports.json` | Zeilen und Spalten für CSV, CSVMeta und XLSX (schreibt calServer selbst, Typst setzt nur PDF) |

In calServer: Bericht mit Grid `inventory` anlegen, das ZIP dieses Ordners hochladen; der Dialog
**Report-Paket** zeigt „Typst“. Nur PDF (PDF/UA-1).
