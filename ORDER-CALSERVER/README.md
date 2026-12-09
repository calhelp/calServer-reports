# ORDER-CALSERVER: Auftragsbeleg (Angebot, Auftragsbestätigung, Lieferschein, Rechnung, Sammelbeleg)

Standardbericht für calServer V2, löst `ORDER-JSON-SAMPLE` ab (ab Runner 2.5.0). Vertrag `order-document`, Bänder und Feldlagen wie im JRXML; der
Engine-Vergleich (`engine-compare/cases.json`) hält beide gleich. Belegart aus document.type; die E-Rechnung (ZUGFeRD) bettet calServer nachträglich ein, die Vorlage bleibt reines PDF.

| Datei | Zweck |
|-------|-------|
| `main.typ` | die Vorlage |
| `jr.typ` | gemeinsame Bausteine aller `*-CALSERVER`-Pakete (Kopie aus `engine-compare/`, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog (`Company_footer`, `Show_fold_marks`, `Show_supplier_footer`) |
| `sample-data.json` | Beispieldatensatz |
| `exports.json` | Zeilen und Spalten für CSV, CSVMeta und XLSX (schreibt calServer selbst) |

In calServer: Bericht mit Grid `booking` anlegen, das ZIP dieses Ordners hochladen; der Dialog
**Report-Paket** zeigt „calServer-Vorlage“. PDF barrierefrei getaggt (PDF/UA-1).
