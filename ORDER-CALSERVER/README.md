# ORDER-CALSERVER: Auftragsbeleg (Angebot, Auftragsbestätigung, Lieferschein, Rechnung, Sammelbeleg) als Typst-Vorlage

Nachbau von `ORDER-JSON-SAMPLE` in [Typst](https://typst.app) für die zweite Engine des
report-runners (ab Runner 2.5.0). Vertrag `order-document`, Bänder und Feldlagen wie im JRXML; der
Engine-Vergleich (`engine-compare/cases.json`) hält beide gleich. Belegart aus document.type; die E-Rechnung (ZUGFeRD) bettet calServer nachträglich ein, die Vorlage bleibt reines PDF.

| Datei | Zweck |
|-------|-------|
| `main.typ` | die Vorlage |
| `jr.typ` | gemeinsame Bausteine aller `*-CALSERVER`-Pakete (Kopie von `engine-compare/typst-lib/jr.typ`, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog (`Company_footer`, `Show_fold_marks`, `Show_supplier_footer`) |
| `sample-data.json` | Beispieldatensatz |
| `exports.json` | Zeilen und Spalten für CSV, CSVMeta und XLSX (schreibt calServer selbst, Typst setzt nur PDF) |

In calServer: Bericht mit Grid `booking` anlegen, das ZIP dieses Ordners hochladen; der Dialog
**Report-Paket** zeigt „Typst“. Nur PDF (PDF/UA-1).
