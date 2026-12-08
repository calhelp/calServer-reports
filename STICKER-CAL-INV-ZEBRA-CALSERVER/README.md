# STICKER-CAL-INV-ZEBRA-CALSERVER: Inventar-/Kalibrier-Etikett Zebra ZD621 30×15 mm als Typst-Vorlage

Nachbau von `STICKER-CAL-INV-ZEBRA-JSON-SAMPLE` in [Typst](https://typst.app) für die zweite Engine des
report-runners (ab Runner 2.5.0). Vertrag `inventory-datasheet`, Bänder und Feldlagen wie im JRXML; der
Engine-Vergleich (`engine-compare/cases.json`) hält beide gleich. Code aus `barcode` (QR, DataMatrix, Code 128, Code 39 per Zint-Plugin in `vendor/tiaoma/`, Bausteine in `codes.typ`); im Stapeldruck je Datensatz unter `stickers` eine Seite.

| Datei | Zweck |
|-------|-------|
| `main.typ` | die Vorlage |
| `jr.typ`, `codes.typ`, `vendor/tiaoma/` | gemeinsame Bausteine aller `*-CALSERVER`-Pakete (Kopien aus `engine-compare/typst-lib/`, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog |
| `sample-data.json` | Beispieldatensatz |

In calServer: Bericht mit Grid `inventory` anlegen, das ZIP dieses Ordners hochladen; der Dialog
**Report-Paket** zeigt „Typst“. Nur PDF (PDF/UA-1).
