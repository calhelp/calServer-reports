# PRICE-LIST-CALSERVER: Preisliste

Standardbericht für calServer V2, löst `PRICE-LIST-JSON-SAMPLE` ab (ab Runner 2.5.0). Vertrag `price-list`. Ein- oder zweisprachig über list.captions; Leitlinie zur Blockspalte abschaltbar (Leader_style none).

Seit 2026-12-20 eine **Vorlage als Layout**: Gestaltet wird in `layout.json`, nicht in Typst, und zwar im selben
Format, das der KI-Berichtseditor von calServer schreibt. Ein in der Berichtsverwaltung importierter Bericht aus
diesem Paket lässt sich dort im Editor öffnen und anpassen, mit seinen Parametern. Maße nach dem Maßblatt
(`engine-compare/typst-lib/LAYOUT.md`), Familie Datenblatt: Ränder 25/20/30/30 mm, darin hat das Briefpapier
oben Platz (der frühere Parameter `Letterhead_space` entfällt). Der Engine-Vergleich gegen die Jasper-Vorlage
läuft weiter, das Paket geht aber eigene Wege (`detached` in `engine-compare/cases.json`).

Kopf als Elemente des Layouts: Überschrift (`List_title` oder die Beschriftung des Datensatzes, darunter die
zweite Sprache), Preisgruppe (ohne Gruppe „Listenpreise“), Stichtag, Währung und Sprache rechts, die Ableitung
vom Listenpreis (Prozent oder Betrag, Format `signed`) links. Beschriftungen in zwei Sprachen setzen die
zweite kursiv dahinter (Stück mit `style`). Die Preise stehen in vier Abschnitts-Bausteinen der Bibliothek
(`engine-compare/typst-lib/price-list.typ`), die ihre Überschrift mitbringen und wegfallen, wenn ihre Liste
leer ist:

| Baustein | Liste | Inhalt |
|----------|-------|--------|
| `price_calibration` | `list.calibration` | Kalibrierpreise je Preisklasse in vier Betragsspalten, Ausnahmen je Gerätetyp, „abgel.“/„geerbt“, „auf Anfrage“ ohne Betrag |
| `price_services` | `list.services` | Zusatzleistungen mit Staffeln |
| `price_articles` | `list.articles` | Standardartikel mit Währung und Einheit |
| `price_conditions` | `list.surcharges` | Konditionen (Auf- und Abschläge) |

Die Betragsspalten richten sich nach der Inhaltsbreite, ihre Köpfe (`slot_1_label` … `slot_4_label`) sind
gleich hoch und stehen unten bündig mit der Überschrift. Eine Preisklasse der Ebene 0 bleibt mit ihrer ersten
Zeile auf einer Seite. Der Hinweis auf gekürzte Kalibrierarten steht am Ende, wenn `complexities_truncated` gilt.

| Datei | Zweck |
|-------|-------|
| `layout.json` | die Vorlage als Layout (Format `calserver.report-layout` Version 1, Maße in pt) |
| `main.typ` | setzt `layout.json` mit `design.typ` (Kopie von `engine-compare/typst-lib/layout-main.typ`) |
| `design.typ`, `jr.typ`, `price-list.typ` | Interpreter des Layouts, gemeinsame Bausteine und die Abschnitte der Preisliste (Kopien aus `engine-compare/typst-lib/`, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog (`List_title`, `Company_footer`, `Leader_style`), einzige Quelle der Parameter |
| `sample-data.json` | Beispieldatensatz; aus ihm kennt der Editor die Felder |
| `exports.json` | Zeilen und Spalten für CSV, CSVMeta und XLSX (schreibt calServer selbst) |

`Leader_style` gehört zum Parameter-Modul der Bausteine `price_calibration` und `price_services`
(`engine-compare/typst-lib/blocks.json`). Fußzeile: Titel, Preisgruppe und Stichtag, „Seite n“ in der Sprache
der Liste, darunter `Company_footer`.

Ändern: `layout.json` bearbeiten, `python3 scripts/check_layouts.py` und `python3 scripts/sync_typst_lib.py --check`
laufen lassen. In calServer: Bericht mit Grid `price_list` anlegen, das ZIP dieses Ordners hochladen; der Dialog
**Report-Paket** zeigt „calServer-Vorlage“. PDF barrierefrei getaggt (PDF/UA-1).
