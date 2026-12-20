# STICKER-DAKKS-40X30MM-QR-CALSERVER: DAkkS-Kalibrieraufkleber 40×30 mm mit QR

Standardbericht für calServer V2, löst `STICKER-DAKKS-40X30MM-QR-JSON-SAMPLE` ab (ab Runner 2.5.0). Vertrag `calibration-certificate`.

Seit 2026-12-20 eine **Vorlage als Layout**: Gestaltet wird in `layout.json`, nicht in Typst, und zwar im selben
Format, das der KI-Berichtseditor von calServer schreibt. Ein in der Berichtsverwaltung importierter Bericht aus
diesem Paket lässt sich dort im Editor öffnen und anpassen. Eigenes Papier (113×85 pt, Rand 0), ein Band je
Aufkleber; im Stapeldruck kommen die Aufkleber als Liste unter `stickers` (select), je Datensatz eine Seite. Das
Ergebnis gleicht der bisherigen Vorlage (bis auf die Kantenglättung der Trennlinie), der Engine-Vergleich gegen die Jasper-Vorlage (`engine-compare/cases.json`)
läuft unverändert weiter.

Akkreditierungszeichen aus `accreditation`: Zeile 1 das erste Wort von `mark_number_1` (Format `first_word`),
Zeile 2 `mark_number_2` mit Umbruch bei `\n` oder `/n` (Format `lines`). Ohne Zeichen steht „Schein-Nr.“ mit
`calibration.certificate_display` (Regeln: beide Zeichen leer). Monate als JJJJ-MM (Format `month`). Die Felder
sind mittig (`valign: middle`) und verkleinern ihre Schrift, bis der Text passt (`shrink`, wie Jaspers ScaleFont). Darunter Kalibrier- und Folgemonat.

Rechts der QR-Code mit dem Geräte-Link `qr.url` (Baustein Barcode, Fehlerkorrektur M) und darunter die Nummer
aus den Barcode-Einstellungen (`barcode.value`, sonst `device.asset_number`); ohne Link steht die Nummer groß. Die
Trennlinie der Hälften ist der Rahmen der linken Hälfte, seine übrigen Kanten liegen unter dem Außenrahmen.

| Datei | Zweck |
|-------|-------|
| `layout.json` | die Vorlage als Layout (Format `calserver.report-layout` Version 1, Maße in pt) |
| `main.typ` | setzt `layout.json` mit `design.typ` (Kopie von `engine-compare/typst-lib/layout-main.typ`) |
| `design.typ`, `jr.typ`, `codes.typ`, `vendor/tiaoma/` | Interpreter des Layouts und gemeinsame Bausteine (Kopien aus `engine-compare/typst-lib/`, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog (leer: der Aufkleber hat keine Parameter) |
| `sample-data.json` | Beispieldatensatz; aus ihm kennt der Editor die Felder |

Ändern: `layout.json` bearbeiten, `python3 scripts/check_layouts.py` und `python3 scripts/sync_typst_lib.py --check`
laufen lassen. In calServer: Bericht mit Grid `calibration` anlegen, das ZIP dieses Ordners hochladen; der Dialog
**Report-Paket** zeigt „calServer-Vorlage“. PDF barrierefrei getaggt (PDF/UA-1).
