# STICKER-DAKKS-18MM-CALSERVER: DAkkS-Kalibrieraufkleber 18 mm

Standardbericht für calServer V2, löst `STICKER-DAKKS-18MM-JSON-SAMPLE` ab (ab Runner 2.5.0). Vertrag `calibration-certificate`, Bänder und Feldlagen wie im JRXML; der
Engine-Vergleich (`engine-compare/cases.json`) hält beide gleich. Akkreditierungszeichen oder Scheinnummer, Kalibrier- und Folgemonat; Schrift schrumpft wie bei Jasper (ScaleFont). Im Stapeldruck je Datensatz unter `stickers` eine Seite.

| Datei | Zweck |
|-------|-------|
| `main.typ` | die Vorlage |
| `jr.typ` | gemeinsame Bausteine aller `*-CALSERVER`-Pakete (Kopie aus `engine-compare/`, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog |
| `sample-data.json` | Beispieldatensatz |

In calServer: Bericht mit Grid `calibration` anlegen, das ZIP dieses Ordners hochladen; der Dialog
**Report-Paket** zeigt „calServer-Vorlage“. PDF barrierefrei getaggt (PDF/UA-1).
