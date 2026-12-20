# ORDER-CALSERVER: Auftragsbeleg (Angebot, Auftragsbestätigung, Lieferschein, Rechnung, Sammelbeleg)

Standardbericht für calServer V2, löst `ORDER-JSON-SAMPLE` ab (ab Runner 2.5.0). Vertrag `order-document`. Belegart aus document.type; die E-Rechnung (ZUGFeRD) bettet calServer nachträglich ein, die Vorlage bleibt reines PDF.

Seit 2026-12-20 eine **Vorlage als Layout**: Gestaltet wird in `layout.json`, nicht in Typst, und zwar im selben
Format, das der KI-Berichtseditor von calServer schreibt. Ein in der Berichtsverwaltung importierter Bericht aus
diesem Paket lässt sich dort im Editor öffnen und anpassen, mit seinen Parametern. Maße nach dem Maßblatt
(`engine-compare/typst-lib/LAYOUT.md`), Familie Brief (DIN 5008 Form B). Eine Vorlage für alle Belegarten:
Was nur zu einer Art gehört, steht mit einer Regel auf `document.type` (Summen und Preise nicht auf dem
Lieferschein, Zahlungsbedingungen nur auf der Rechnung, Empfangsbestätigung nur auf dem Lieferschein).
Leere Zeilen im Informationsblock rücken zu, ohne das Anschriftfeld zu verschieben; Kontakt, Liefer- und
Rechnungsadresse stehen nur, wenn sie vom Kunden abweichen (`value_field`). Der Sammelbeleg gliedert die
Positionen nach Auftrag (`group` mit Regel auf `collective.is_collective`). Der Engine-Vergleich gegen die
Jasper-Vorlage läuft weiter, das Paket geht aber eigene Wege (`detached` in `engine-compare/cases.json`).

| Datei | Zweck |
|-------|-------|
| `layout.json` | die Vorlage als Layout (Format `calserver.report-layout` Version 1, Maße in pt) |
| `main.typ` | setzt `layout.json` mit `design.typ` (Kopie von `engine-compare/typst-lib/layout-main.typ`) |
| `design.typ`, `jr.typ` | Interpreter des Layouts und gemeinsame Bausteine (Kopien aus `engine-compare/typst-lib/`, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog (`Info_fields_top`, `Info_fields_bottom`, `Company_footer`, `Show_fold_marks`, `Show_supplier_footer`), einzige Quelle der Parameter |
| `sample-data.json` | Beispieldatensatz; aus ihm kennt der Editor die Felder |
| `sample-data-collective.json` | Sammelbeleg mit Positionen aus zwei Aufträgen |
| `exports.json` | Zeilen und Spalten für CSV, CSVMeta und XLSX (schreibt calServer selbst) |

Zusatzfelder des Auftrags: Baustein `custom_fields` (Modul in `engine-compare/typst-lib/blocks.json`).
`Info_fields_top` setzt sie in den Informationsblock (Baustein mit `place: top`), `Info_fields_bottom` unter
die Summen (`place: bottom`), je in der angegebenen Reihenfolge (Feldname wie gedruckt oder Feldcode,
`*` = alle übrigen, `-` = keine). Vorgabe wie bisher: alle unten. Leere Zusatzfelder druckt der Beleg nicht.

Fußzeile: Belegart und Nummer, „Seite x von y“, darunter die Angaben des Lieferanten in drei Zeilen (Anschrift
und Geschäftsführung, Steuer und Register, Bank; abschaltbar mit `Show_supplier_footer`) und `Company_footer`.

Ändern: `layout.json` bearbeiten, `python3 scripts/check_layouts.py` und `python3 scripts/sync_typst_lib.py --check`
laufen lassen. In calServer: Bericht mit Grid `booking` anlegen, das ZIP dieses Ordners hochladen; der Dialog
**Report-Paket** zeigt „calServer-Vorlage“. PDF barrierefrei getaggt (PDF/UA-1).
