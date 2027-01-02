# STICKER-CAL-ROUND-20MM-CALSERVER: Runder Aufkleber „Kalibriert bis“ 20 mm

Standardbericht für calServer V2 (ab Runner 2.5.0), Vertrag `calibration-certificate`, als **Vorlage als Layout**:
Gestaltet wird in `layout.json` im Format des KI-Berichtseditors von calServer; ein in der Berichtsverwaltung
importierter Bericht aus diesem Paket lässt sich dort im Editor öffnen und anpassen. Eigenes Papier (57×57 pt =
20×20 mm, Rand 0), ein Band je Aufkleber; im Stapeldruck kommen die Aufkleber als Liste unter `stickers` (select),
je Datensatz eine Seite.

Ein runder, farbiger Aufkleber mit schwarzem Ring und einer Linie durch die Mitte. Oben steht „Kalibriert bis“
(Parameter `Sticker_text`), unten die nächste Kalibrierung als Monat und Jahr in zwei Zeilen
(`calibration.next_calibration_date`, Formate `month_short` und `year`, etwa „Nov“ und „2027“; mit englischer
Locale „Mar“ statt „Mär“). Ohne Fälligkeit bleibt die untere Hälfte leer, zum Beschriften von Hand.

| Parameter | Vorgabe | Wirkung |
|-----------|---------|---------|
| `Background_color` | `#F39200` (Orange) | Farbe des Aufklebers als `#rrggbb`; leer oder keine Farbe ergibt Orange. So lassen sich Fälligkeiten nach Jahr oder Quartal farblich unterscheiden. |
| `Sticker_text` | Kalibriert bis | Text über der Linie; ein Zeilenumbruch (oder `/n`) teilt ihn, zu langer Text wird kleiner gesetzt. |

Die Farbe deckt das ganze Rund bis zur Kante. Bei gestanzten runden Etiketten von 20 mm sitzt sie damit randlos;
wer quadratische Etiketten nimmt, bekommt weiße Ecken. Eine andere Größe ist eine Änderung von Papier und Maßen in
`layout.json` (alles in pt, Mittelpunkt bei 28,5 pt).

Das Paket hat keine Jasper-Vorlage zum Vergleich (die `*-JSON-SAMPLE`-Reihe wird nicht weitergeführt) und steht
darum nicht in `engine-compare/cases.json`.

| Datei | Zweck |
|-------|-------|
| `layout.json` | die Vorlage als Layout (Format `calserver.report-layout` Version 1, Maße in pt) |
| `main.typ` | setzt `layout.json` mit `design.typ` (in allen Standardberichten gleich) |
| `design.typ`, `jr.typ` | Interpreter des Layouts und gemeinsame Bausteine (in allen Standardberichten gleich, zentral gepflegt, nicht hier ändern) |
| `parameters.json` | Parameter-Katalog (Hintergrundfarbe, Text oben) |
| `sample-data.json` | Beispieldatensatz; aus ihm kennt der Editor die Felder |

Ändern: im Berichtseditor von calServer oder direkt in `layout.json`; im Repository prüft danach
`python3 scripts/check_layouts.py` das Layout. In calServer: Bericht mit Grid `calibration` anlegen, das ZIP dieses
Ordners hochladen; der Dialog **Report-Paket** zeigt „calServer-Vorlage“. PDF barrierefrei getaggt (PDF/UA-1).
