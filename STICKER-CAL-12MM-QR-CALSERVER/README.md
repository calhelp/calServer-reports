# STICKER-CAL-12MM-QR-CALSERVER: Kalibrieraufkleber 12 mm mit QR-Code

Standardbericht für calServer V2 (ab Runner 2.5.0), Vertrag `calibration-certificate`. Nachbau des V1-Aufklebers
`Kalibrieraufkleber_12mm.jrxml` (SQL, Parameter `QR_Code_Value`) als **Vorlage als Layout**: Gestaltet wird in
`layout.json` im Format des KI-Berichtseditors von calServer; ein in der Berichtsverwaltung importierter Bericht aus
diesem Paket lässt sich dort im Editor öffnen und anpassen. Eigenes Papier (34×34 pt = 12×12 mm, Rand 0), ein Band
je Aufkleber; im Stapeldruck kommen die Aufkleber als Liste unter `stickers` (select), je Datensatz eine Seite.

Oben der QR-Code mit dem Geräte-Link `qr.url` (28×28 pt mittig, samt vier Modulen Ruhezone, Fehlerkorrektur L wie
im V1-Aufkleber), darunter die nächste Kalibrierung als JJJJ-MM (`calibration.next_calibration_date`, Format
`month`, 7 pt, verkleinert sich bei Bedarf). Ohne Geräte-Link (QR-Links abgeschaltet) steht an der Stelle des
QR-Codes die Inventarnummer groß (`device.asset_number`, `shrink`). Ohne Fälligkeit bleibt die untere Zeile leer.

**Druckerauflösung:** Ein Geräte-Link mit uuid (rund 74 Zeichen) ergibt bei Fehlerkorrektur L einen QR-Code der
Version 4 mit 33 Modulen; auf 28 pt samt Ruhezone ist ein Modul etwa 0,24 mm breit. Das sind knapp 3 Punkte auf einem
300-dpi-Etikettendrucker, aber unter 2 Punkte bei 203 dpi. Der Aufkleber ist darum für 300 dpi (oder mehr) gedacht;
wer nur 203 dpi hat und sicher scannen will, nimmt `STICKER-DAKKS-40X30MM-QR-CALSERVER`.

Gegenüber V1: Der QR-Code sitzt mittig statt 2,5 pt nach links versetzt; den Link liefert der Datensatz (`qr.url`),
kein Parameter. Das Paket hat keine Jasper-Vorlage zum Vergleich (die `*-JSON-SAMPLE`-Reihe wird nicht
weitergeführt) und steht darum nicht in `engine-compare/cases.json`.

| Datei | Zweck |
|-------|-------|
| `layout.json` | die Vorlage als Layout (Format `calserver.report-layout` Version 1, Maße in pt) |
| `main.typ` | setzt `layout.json` mit `design.typ` (in allen Standardberichten gleich) |
| `design.typ`, `jr.typ`, `codes.typ`, `vendor/tiaoma/` | Interpreter des Layouts und gemeinsame Bausteine (in allen Standardberichten gleich, zentral gepflegt, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog (leer: der Aufkleber hat keine Parameter) |
| `sample-data.json` | Beispieldatensatz; aus ihm kennt der Editor die Felder |

Ändern: im Berichtseditor von calServer oder direkt in `layout.json`; im Repository prüft danach
`python3 scripts/check_layouts.py` das Layout. In calServer: Bericht mit Grid `calibration` anlegen, das ZIP dieses
Ordners hochladen; der Dialog **Report-Paket** zeigt „calServer-Vorlage“. PDF barrierefrei getaggt (PDF/UA-1).
