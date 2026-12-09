# FREE-DELIVERY-CALSERVER: Versandschein ohne Auftrag

Standardbericht für calServer V2, löst `FREE-DELIVERY-JSON-SAMPLE` ab (ab Runner 2.5.0). Vertrag `free-delivery-note`, Bänder und Feldlagen wie im JRXML; der
Engine-Vergleich (`engine-compare/cases.json`) hält beide gleich. Titel über Document_title, Absender aus den Company_*-Parametern.

| Datei | Zweck |
|-------|-------|
| `main.typ` | die Vorlage |
| `jr.typ` | gemeinsame Bausteine aller `*-CALSERVER`-Pakete (Kopie aus `engine-compare/`, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog (`Document_title`, `Company_sender_line`, `Company_name`, `Company_street`, `Company_zip`, `Company_city`, `Company_country`, `Show_fold_marks`, `Company_footer`) |
| `sample-data.json` | Beispieldatensatz |
| `exports.json` | Zeilen und Spalten für CSV, CSVMeta und XLSX (schreibt calServer selbst) |

In calServer: Bericht mit Grid `free_delivery` anlegen, das ZIP dieses Ordners hochladen; der Dialog
**Report-Paket** zeigt „calServer-Vorlage“. PDF barrierefrei getaggt (PDF/UA-1).
