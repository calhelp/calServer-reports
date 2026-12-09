# SUBORDINATE-INVENTORY-CALSERVER: Gerät mit untergeordneten Geräten

Standardbericht für calServer V2, löst `SUBORDINATE-INVENTORY-JSON-SAMPLE` ab (ab Runner 2.5.0). Vertrag `inventory-datasheet`, Bänder und Feldlagen wie im JRXML; der
Engine-Vergleich (`engine-compare/cases.json`) hält beide gleich. Ohne Elterngerät fällt dessen Zeile weg (isRemoveLineWhenBlank); ohne untergeordnete Geräte steht der Hinweis statt der Liste.

| Datei | Zweck |
|-------|-------|
| `main.typ` | die Vorlage |
| `jr.typ` | gemeinsame Bausteine aller `*-CALSERVER`-Pakete (Kopie aus `engine-compare/`, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog |
| `sample-data.json` | Beispieldatensatz |
| `exports.json` | Zeilen und Spalten für CSV, CSVMeta und XLSX (schreibt calServer selbst) |

In calServer: Bericht mit Grid `inventory` anlegen, das ZIP dieses Ordners hochladen; der Dialog
**Report-Paket** zeigt „calServer-Vorlage“. PDF barrierefrei getaggt (PDF/UA-1).
