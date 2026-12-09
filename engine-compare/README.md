# Engine-Vergleich: Typst-Vorlage gegen Jasper-Vorlage

Etappe 3 des Plans „Runner mit zwei Engines“: Eine Typst-Vorlage
(`<NAME>-CALSERVER`) ersetzt eine Jasper-Vorlage erst, wenn sie über alle
ihre Fälle dasselbe Dokument liefert. Der Workflow
[`compare-engines.yml`](../.github/workflows/compare-engines.yml) rendert dafür
jeden Fall mit beiden Engines und vergleicht.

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

- **Typst** wie im report-runner (`TypstEngine`): Paket als `--root`, Daten und
  Parameter unter `/_runner/data.json` und `/_runner/params.json`,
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

[`cases.json`](cases.json) nennt je Typst-Paket die Jasper-Vorlage, gegen die
es abgenommen wird, und die Fälle (Daten, Parameter, Locale). Zusätzliche
Datensätze liegen in [`data/`](data/); `dakks-rich.json` erweitert die
Beispieldaten des DAkkS-Scheins um Messzeilen, die jede Messwertvariante
fordern (°C, mod1, asymmetrische Toleranz, Bemerkungszeile, kΩ, E-Notation,
fixq 0, %rF, nicht-numerische Werte).

- `accepted`: `false`, solange das Paket in Arbeit ist. Der Bericht ist dann
  die Arbeitsliste, der Lauf bleibt grün. Mit `true` ist das Paket abgenommen
  und jede Abweichung über den Grenzen bricht den Lauf (Schutz vor
  Rückschritten). Erst ein abgenommenes Paket darf in calServer die
  Jasper-Vorlage als Vorgabe ablösen (Etappe 5).
- `detached`: das Paket geht bewusst eigene Wege (Verbesserungen, die Jasper
  nicht hatte); der Text nennt Datum und Grund. Der Vergleich läuft weiter und
  zeigt die Abweichungen, bricht aber nichts. Seit die `*-JSON-SAMPLE`-Vorlagen
  nicht mehr weitergeführt werden (2026-12-08), ist Parität kein Ziel mehr,
  sondern nur noch Schutz vor ungewollten Rückschritten.
- `limits`: Grenzen je Paket oder je Fall.
- `known_differences`: bewusst hingenommene Wortabweichungen mit Begründung,
  zum Beispiel wo Jasper in einer schmalen Spalte mitten im Wort umbricht.

Neues Paar: Typst-Paket `<NAME>-CALSERVER` anlegen, Eintrag in `cases.json`
mit `jasper`, `jasper_main` und mindestens einem Fall je Variante.

## Lokal

```bash
mvn -q -f engine-compare/jasper/pom.xml package
python3 scripts/compare_engines.py --typst typst \
  --jasper-cp "engine-compare/jasper/target/classes:engine-compare/jasper/target/lib/*" \
  --out engine-compare-out [--only DAKKS-CALSERVER/variante-5]
```

Voraussetzungen: Java 21, Maven, `typst` 0.15.1, `pdftotext`/`pdftoppm`/`pdfinfo`
(poppler-utils), Python mit `numpy` und `pillow`. Ergebnis in
`engine-compare-out/`: `report.md`, `report.json` und je Fall beide PDFs und
ein Vergleichsbild je Seite (Jasper | Typst | Überlagerung, rot nur Jasper,
blau nur Typst).
