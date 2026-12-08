# LOCATION-CALSERVER: Leihschein / Versandschein als Typst-Vorlage

Nachbau von `LOCATION-JSON-SAMPLE` in [Typst](https://typst.app) für die zweite Engine des
report-runners (ab Runner 2.5.0). Vertrag `location-report`, Bänder und Feldlagen wie im JRXML; der
Engine-Vergleich (`engine-compare/cases.json`) hält beide gleich. Absender aus den Company_*-Parametern, Falzmarken abschaltbar (Show_fold_marks).

| Datei | Zweck |
|-------|-------|
| `main.typ` | die Vorlage |
| `jr.typ` | gemeinsame Bausteine aller `*-CALSERVER`-Pakete (Kopie von `engine-compare/typst-lib/jr.typ`, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog (`Company_sender_line`, `Company_name`, `Company_street`, `Company_zip`, `Company_city`, `Company_country`, `Show_fold_marks`, `Company_footer`) |
| `sample-data.json` | Beispieldatensatz |
| `exports.json` | Zeilen und Spalten für CSV, CSVMeta und XLSX (schreibt calServer selbst, Typst setzt nur PDF) |

In calServer: Bericht mit Grid `location` anlegen, das ZIP dieses Ordners hochladen; der Dialog
**Report-Paket** zeigt „Typst“. Nur PDF (PDF/UA-1).
