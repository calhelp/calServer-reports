# STICKER-INV-9MM-QR-CALSERVER: QR-Etikett 9 mm

Standardbericht für calServer V2 (ab Runner 2.5.0), Vertrag `inventory-datasheet`. Nachbau des V1-Etiketts
`QR_Code_View 9mm.jrxml` (SQL) als **Vorlage als Layout**: Gestaltet wird in `layout.json` im Format des
KI-Berichtseditors von calServer; ein in der Berichtsverwaltung importierter Bericht aus diesem Paket lässt sich dort
im Editor öffnen und anpassen. Eigenes Papier (70×25 pt ≈ 25×9 mm, Rand 0), ein Band je Etikett; im Stapeldruck
kommen die Etiketten als Liste unter `stickers` (select), je Datensatz eine Seite.

Links der QR-Code mit der Nummer aus den Barcode-Einstellungen des Mandanten (`barcode.value`, Grundeinstellungen ›
Barcode & Etikett, Feld; sonst `device.asset_number`), 23×23 pt samt vier Modulen Ruhezone, Fehlerkorrektur L wie in
V1. Rechts daneben dieselbe Nummer als Klarschrift (8 pt, linksbündig, verkleinert sich bei langen Nummern). Mit der
Vorgabe (Barcode-Feld Inventarnummer) codiert das Etikett genau wie V1 die Inventarnummer (`I4201`); wer eine
Hausnummer aus einem Zusatzfeld codiert, braucht keine eigene Vorlage. Die Codeart der Einstellungen gilt hier nicht,
das Etikett druckt immer QR. Der QR-Code trägt die Nummer, nicht den Geräte-Link: ein Handscanner liest sie als Text.
Wer den Link auf die Geräteseite will, nimmt `STICKER-INV-40X30MM-QR-CALSERVER`. Ohne Nummer bleibt das Etikett leer.

Das Paket hat keine Jasper-Vorlage zum Vergleich (die `*-JSON-SAMPLE`-Reihe wird nicht weitergeführt) und steht
darum nicht in `engine-compare/cases.json`.

| Datei | Zweck |
|-------|-------|
| `layout.json` | die Vorlage als Layout (Format `calserver.report-layout` Version 1, Maße in pt) |
| `main.typ` | setzt `layout.json` mit `design.typ` (in allen Standardberichten gleich) |
| `design.typ`, `jr.typ`, `codes.typ`, `vendor/tiaoma/` | Interpreter des Layouts und gemeinsame Bausteine (in allen Standardberichten gleich, zentral gepflegt, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog (leer: das Etikett hat keine Parameter) |
| `sample-data.json` | Beispieldatensatz; aus ihm kennt der Editor die Felder |

Ändern: im Berichtseditor von calServer oder direkt in `layout.json`; im Repository prüft danach
`python3 scripts/check_layouts.py` das Layout. In calServer: Bericht mit Grid `inventory` anlegen, das ZIP dieses
Ordners hochladen; der Dialog **Report-Paket** zeigt „calServer-Vorlage“. PDF barrierefrei getaggt (PDF/UA-1).
