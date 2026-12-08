# STICKER-DAKKS-18MM-CALSERVER: DAkkS-Kalibrieraufkleber 18 mm als Typst-Vorlage

Nachbau von `STICKER-DAKKS-18MM-JSON-SAMPLE` in [Typst](https://typst.app) für die zweite Engine des
report-runners (ab Runner 2.5.0). Vertrag `calibration-certificate`, Bänder und Feldlagen wie im JRXML; der
Engine-Vergleich (`engine-compare/cases.json`) hält beide gleich. Akkreditierungszeichen oder Scheinnummer, Kalibrier- und Folgemonat; Schrift schrumpft wie bei Jasper (ScaleFont). Im Stapeldruck je Datensatz unter `stickers` eine Seite.

| Datei | Zweck |
|-------|-------|
| `main.typ` | die Vorlage |
| `jr.typ` | gemeinsame Bausteine aller `*-CALSERVER`-Pakete (Kopie von `engine-compare/typst-lib/jr.typ`, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog |
| `sample-data.json` | Beispieldatensatz |

In calServer: Bericht mit Grid `calibration` anlegen, das ZIP dieses Ordners hochladen; der Dialog
**Report-Paket** zeigt „Typst“. Nur PDF (PDF/UA-1).
