# REPAIR-CALSERVER: Reparaturbericht

Standardbericht für calServer V2, löst `REPAIR-JSON-SAMPLE` ab (ab Runner 2.5.0). Vertrag `repair-report v1.0`, Bänder und Feldlagen wie im JRXML; der
Engine-Vergleich (`engine-compare/cases.json`) hält beide gleich.

| Datei | Zweck |
|-------|-------|
| `main.typ` | die Vorlage |
| `jr.typ` | gemeinsame Bausteine aller `*-CALSERVER`-Pakete (Kopie aus `engine-compare/`, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog (`Company_footer`) |
| `sample-data.json` | Beispieldatensatz |

In calServer: Bericht mit Grid `repair` anlegen, das ZIP dieses Ordners hochladen; der Dialog
**Report-Paket** zeigt „calServer-Vorlage“. PDF barrierefrei getaggt (PDF/UA-1).
