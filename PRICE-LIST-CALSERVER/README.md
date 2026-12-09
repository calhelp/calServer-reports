# PRICE-LIST-CALSERVER: Preisliste

Standardbericht für calServer V2, löst `PRICE-LIST-JSON-SAMPLE` ab (ab Runner 2.5.0). Vertrag `price-list`, Bänder und Feldlagen wie im JRXML; der
Engine-Vergleich (`engine-compare/cases.json`) hält beide gleich. Ein- oder zweisprachig über list.captions; Leitlinie zur Blockspalte abschaltbar (Leader_style none).

| Datei | Zweck |
|-------|-------|
| `main.typ` | die Vorlage |
| `jr.typ` | gemeinsame Bausteine aller `*-CALSERVER`-Pakete (Kopie aus `engine-compare/`, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog (`List_title`, `Company_footer`, `Leader_style`) |
| `sample-data.json` | Beispieldatensatz |
| `exports.json` | Zeilen und Spalten für CSV, CSVMeta und XLSX (schreibt calServer selbst) |

In calServer: Bericht mit Grid `price_list` anlegen, das ZIP dieses Ordners hochladen; der Dialog
**Report-Paket** zeigt „calServer-Vorlage“. PDF barrierefrei getaggt (PDF/UA-1).
