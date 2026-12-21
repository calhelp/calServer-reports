# STICKER-INV-9MM-QR-CALSERVER: QR-Etikett 9 mm

Standardbericht für calServer V2 (ab Runner 2.5.0), Vertrag `inventory-datasheet`. Nachbau des V1-Etiketts
`QR_Code_View 9mm.jrxml` (SQL) als **Vorlage als Layout**: Gestaltet wird in `layout.json` im Format des
KI-Berichtseditors von calServer; ein in der Berichtsverwaltung importierter Bericht aus diesem Paket lässt sich dort
im Editor öffnen und anpassen. Eigenes Papier (70×25 pt ≈ 25×9 mm, Rand 0), ein Band je Etikett; im Stapeldruck
kommen die Etiketten als Liste unter `stickers` (select), je Datensatz eine Seite.

Links der QR-Code mit der Inventarnummer (`device.asset_number`, 23×23 pt samt vier Modulen Ruhezone,
Fehlerkorrektur L wie in V1), rechts daneben dieselbe Nummer als Klarschrift (8 pt, linksbündig, verkleinert sich
bei langen Nummern). Der QR-Code trägt wie in V1 die Nummer selbst, nicht den Geräte-Link: ein Handscanner liest sie
als Text. Wer den Link auf die Geräteseite will, nimmt `STICKER-INV-40X30MM-QR-CALSERVER`. Ohne Inventarnummer bleibt
das Etikett leer.

Das Paket hat keine Jasper-Vorlage zum Vergleich (die `*-JSON-SAMPLE`-Reihe wird nicht weitergeführt) und steht
darum nicht in `engine-compare/cases.json`.

| Datei | Zweck |
|-------|-------|
| `layout.json` | die Vorlage als Layout (Format `calserver.report-layout` Version 1, Maße in pt) |
| `main.typ` | setzt `layout.json` mit `design.typ` (Kopie von `engine-compare/typst-lib/layout-main.typ`) |
| `design.typ`, `jr.typ`, `codes.typ`, `vendor/tiaoma/` | Interpreter des Layouts und gemeinsame Bausteine (Kopien aus `engine-compare/typst-lib/`, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog (leer: das Etikett hat keine Parameter) |
| `sample-data.json` | Beispieldatensatz; aus ihm kennt der Editor die Felder |

Ändern: `layout.json` bearbeiten, `python3 scripts/check_layouts.py` und `python3 scripts/sync_typst_lib.py --check`
laufen lassen. In calServer: Bericht mit Grid `inventory` anlegen, das ZIP dieses Ordners hochladen; der Dialog
**Report-Paket** zeigt „calServer-Vorlage“. PDF barrierefrei getaggt (PDF/UA-1).
