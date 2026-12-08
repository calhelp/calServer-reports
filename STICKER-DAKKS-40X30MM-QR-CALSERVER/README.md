# STICKER-DAKKS-40X30MM-QR-CALSERVER: DAkkS-Kalibrieraufkleber 40×30 mm mit QR als Typst-Vorlage

Nachbau von `STICKER-DAKKS-40X30MM-QR-JSON-SAMPLE` in [Typst](https://typst.app) für die zweite Engine des
report-runners (ab Runner 2.5.0). Vertrag `calibration-certificate`, Bänder und Feldlagen wie im JRXML; der
Engine-Vergleich (`engine-compare/cases.json`) hält beide gleich. QR aus `qr.url` (Geräte-Link, Fehlerkorrektur M, Zint-Plugin in `vendor/tiaoma/`), ohne Link die Inventarnummer groß. Im Stapeldruck je Datensatz unter `stickers` eine Seite.

| Datei | Zweck |
|-------|-------|
| `main.typ` | die Vorlage |
| `jr.typ`, `codes.typ`, `vendor/tiaoma/` | gemeinsame Bausteine aller `*-CALSERVER`-Pakete (Kopien aus `engine-compare/typst-lib/`, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog |
| `sample-data.json` | Beispieldatensatz |

In calServer: Bericht mit Grid `calibration` anlegen, das ZIP dieses Ordners hochladen; der Dialog
**Report-Paket** zeigt „Typst“. Nur PDF (PDF/UA-1).
