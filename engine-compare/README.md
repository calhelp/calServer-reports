# Gemeinsame Bausteine und Engine-Vergleich

Dieser Ordner hat zwei Aufgaben:

1. **Bausteine:** [`typst-lib/`](typst-lib/) ist die eine Quelle für alles, was die
   Standardberichte `<NAME>-CALSERVER` gemeinsam haben.
2. **Vergleich:** Der Workflow
   [`compare-engines.yml`](../.github/workflows/compare-engines.yml) rendert die
   Standardberichte und ihre Jasper-Vorgänger (`<NAME>-JSON-SAMPLE`) mit
   denselben Daten und vergleicht beide.

Die Standardberichte haben ihre Vorgänger am 2026-12-08 abgelöst. Die
`*-JSON-SAMPLE`-Vorlagen werden seitdem nicht weitergeführt. Gleichheit ist
deshalb kein Ziel mehr, der Vergleich schützt nur noch vor ungewollten
Rückschritten.

## Gemeinsame Bausteine pflegen

| Datei in `typst-lib/` | Zweck |
|---|---|
| [`LAYOUT.md`](typst-lib/LAYOUT.md) | Maßblatt und Format der Vorlagen als Layout |
| `layout-main.typ` | `main.typ` jeder Vorlage als Layout |
| `design.typ` | setzt `layout.json` |
| `jr.typ` | Grundbausteine (Bänder, Elemente, Formate) |
| `codes.typ`, `vendor/tiaoma/` | Barcodes und QR-Codes |
| `results.typ`, `certificate.typ`, `kalibriermarke.typ`, `kalibriermarke/` | Ergebnistabelle, Abschnitte und Kalibrierzeichen des Kalibrierscheins |
| `price-list.typ` | Abschnitte der Preisliste |
| `blocks.json` | Parameter der Bausteine |

Jedes Paket ist für sich vollständig und trägt eine Kopie der Dateien, die sein
Layout nutzt. Geändert wird nur hier, nie im Paket:

```bash
python3 scripts/sync_typst_lib.py            # Kopien in die Pakete verteilen
python3 scripts/sync_typst_lib.py --check    # nur prüfen (läuft auch in der CI)
python3 scripts/check_layouts.py             # Layouts gegen Maßblatt, Felder und Parameter
python3 scripts/check_parameters_manifest.py # parameters.json
python3 scripts/check_exports.py             # exports.json
```

calServer trägt eigene Kopien der Bausteine und der `blocks.json`
(`laravel/resources/report-editor/`), weil der Berichtseditor mit ihnen
arbeitet. Wer eine Datei hier oder dort ändert, zieht die andere Seite im
selben Zug nach, sonst sieht die Vorschau im Editor anders aus als der Bericht.

## Was verglichen wird

| Prüfung | Wie | Grenze |
|---------|-----|--------|
| Seitenzahl und Format | `pdfinfo` je Seite (A4 hoch/quer) | muss gleich sein |
| Text | Wortliste des ganzen Dokuments (`pdftotext`), auch je Seite im Bericht | `max_missing_words`, `max_extra_words` (Vorgabe 0) |
| Bild je Seite | Tinte beider Seiten bei 50 dpi, um 3 px verbreitert, Schnitt durch Vereinigung | `min_page_similarity` (Vorgabe 0,6) |

Beim Text zählt Inhalt, nicht Satz: Silbentrennung, ein Umbruch am Bindestrich
in nur einer Engine, Nullbreitenzeichen, geschütztes Leerzeichen und reine
Aufzählungszeichen gleichen sich vorher an. Vorzeichen an Zahlen bleiben.

Die Bildähnlichkeit verzeiht Verschiebungen um wenige Punkte, aber keine
fehlende Zeile, keine andere Schriftgröße und keinen anderen Seitenumbruch.
Ein Wert um 0,9 heißt „deckungsgleich bis auf Kanten“, unter 0,5 steht etwas
deutlich woanders.

## Wie gerendert wird

- **Standardbericht** wie im report-runner (`TypstEngine`): Paket als `--root`,
  Daten und Parameter unter `/_runner/data.json` und `/_runner/params.json`,
  `--ignore-system-fonts`, keine Pakete aus dem Netz, PDF/UA-1. Das Programm
  kommt aus demselben Image wie im Runner (`TYPST_IMAGE` im Workflow).
- **Jasper** mit [`jasper/`](jasper/), einem kleinen Füller auf dem Weg des
  Runners (`ReportProcessor`): alle JRXML des Pakets frisch übersetzt
  (mitgelieferte `.jasper` zählen nicht), Parameter auf die deklarierten Typen,
  `SUBREPORT_DIR`, `Reportpath`, `REPORT_LOCALE`, `JsonDataSource`, getaggtes
  PDF. JasperReports 6.21.5 wie im Runner.
- **Schriften**: beide Engines setzen die DejaVu-Schnitte aus
  `jasperreports-fonts`.

## Fälle

[`cases.json`](cases.json) nennt je Standardbericht den Vorgänger, gegen den er
verglichen wird, und die Fälle (Daten, Parameter, Locale). Zusätzliche
Datensätze liegen in [`data/`](data/); `dakks-rich.json` erweitert die
Beispieldaten des DAkkS-Scheins um Messzeilen, die jede Messwertvariante
fordern (°C, mod1, asymmetrische Toleranz, Bemerkungszeile, kΩ, E-Notation,
fixq 0, %rF, nicht-numerische Werte).

Stand 2027-01-02: 16 Paare, alle abgenommen.

| Gruppe | Pakete | Abweichung |
|---|---|---|
| eigenständig (`detached`) | die elf Dokumentberichte | steht im Bericht, der Lauf bleibt grün |
| weiter gebunden | `STICKER-CAL-INV-ZEBRA`, `STICKER-DAKKS-12MM`, `STICKER-DAKKS-18MM`, `STICKER-DAKKS-40X30MM-QR`, `STICKER-INV-40X30MM-QR` | bricht den Lauf |
| ohne Vergleich (kein Vorgänger) | `STICKER-CAL-12MM-QR`, `STICKER-INV-9MM-QR`, `STICKER-CAL-ROUND-20MM` | entfällt |

Schlüssel je Paar:

- `accepted`: mit `true` ist das Paket abgenommen, und jede Abweichung über den
  Grenzen bricht den Lauf. Mit `false` ist der Bericht nur eine Arbeitsliste.
- `detached`: das Paket geht bewusst eigene Wege (Verbesserungen, die Jasper
  nicht hatte); der Text nennt Datum und Grund. Der Vergleich läuft weiter und
  zeigt die Abweichungen, bricht aber nichts.
- `limits`: Grenzen je Paket oder je Fall.
- `known_differences`: bewusst hingenommene Wortabweichungen mit Begründung,
  zum Beispiel wo Jasper in einer schmalen Spalte mitten im Wort umbricht.

Ein neuer Standardbericht braucht kein Paar, weil er keinen Vorgänger hat.
Weicht ein gebundenes Etikett künftig mit Absicht ab, bekommt es `detached` mit
Datum und Grund.

## Lokal

```bash
mvn -q -f engine-compare/jasper/pom.xml package
python3 scripts/compare_engines.py --typst typst \
  --jasper-cp "engine-compare/jasper/target/classes:engine-compare/jasper/target/lib/*" \
  --out engine-compare-out [--only DAKKS-CALSERVER/variante-5]
```

Voraussetzungen: Java 21, Maven, das Satzprogramm in der Fassung des Runners
(0.15.1, Pfad hinter `--typst`), `pdftotext`/`pdftoppm`/`pdfinfo`
(poppler-utils), Python mit `numpy` und `pillow`. Ergebnis in
`engine-compare-out/`: `report.md`, `report.json` und je Fall beide PDFs und
ein Vergleichsbild je Seite (Jasper | Standardbericht | Überlagerung, rot nur
Jasper, blau nur Standardbericht).
