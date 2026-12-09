# MAINTENANCE-CALSERVER: Wartungsprotokoll

Standardbericht für calServer V2, löst `MAINTENANCE-JSON-SAMPLE` ab (ab Runner 2.5.0). Vertrag `repair-report (Block maintenance)`, Bänder und Feldlagen wie im JRXML; der
Engine-Vergleich (`engine-compare/cases.json`) hält beide gleich. Prüfpunkte aus `maintenance.run.points` mit Abschnittsköpfen; reißt die Liste über die Seite, teilt sich der Rest wie bei Jasper (Textfelder zeilenweise).

| Datei | Zweck |
|-------|-------|
| `main.typ` | die Vorlage |
| `jr.typ` | gemeinsame Bausteine aller `*-CALSERVER`-Pakete (Kopie aus `engine-compare/`, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog (`Company_footer`) |
| `sample-data.json` | Beispieldatensatz |
| `exports.json` | Zeilen und Spalten für CSV, CSVMeta und XLSX (schreibt calServer selbst) |

In calServer: Bericht mit Grid `repair` anlegen, das ZIP dieses Ordners hochladen; der Dialog
**Report-Paket** zeigt „calServer-Vorlage“. PDF barrierefrei getaggt (PDF/UA-1).
