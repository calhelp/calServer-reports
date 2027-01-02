# Vorlagen als Layout: Maßblatt

Seit 2026-12-19 werden die Standardberichte `<NAME>-CALSERVER` nach und nach
zu **Vorlagen als Layout**: Der Bericht steht als `layout.json` im Format
`calserver.report-layout` Version 1 im Paket, dem Format, das der
KI-Berichtseditor von calServer schreibt. `design.typ` setzt es mit den
Bausteinen aus `jr.typ`; `main.typ` ist nur noch `layout-main.typ`. Damit
öffnet der Editor einen importierten Standardbericht wie einen eigenen,
mit seinen Parametern, und eine Anpassung bleibt beim nächsten Paketstand
erhalten (calServer speichert sie als Unterschied zur Vorlage).

Entschieden von René am 2026-12-19: alle Vorlagen kommen in diese Form,
„alle mit klarem Layout, gleiche DIN-konforme Maße“, und die Bibliothek ist
die eine Quelle für Layouts und Bausteine (ADRs in calServer-yii unter
`laravel/docs/adr/`, 2026-12-19).

## Was wo liegt

| Datei in `typst-lib/` | Zweck |
|---|---|
| `design.typ` | Interpreter des Layouts; calServer trägt eine byte-gleiche Kopie (`laravel/resources/report-editor/package/design.typ`) |
| `layout-main.typ` | `main.typ` jeder Vorlage als Layout |
| `jr.typ`, `codes.typ`, `results.typ`, `price-list.typ`, `certificate.typ`, `kalibriermarke.typ`, `kalibriermarke/`, `vendor/tiaoma/` | Bausteine; ein Paket bekommt nur, was sein Layout nutzt |
| `blocks.json` | Parameter-Module der Bausteine; calServer trägt eine byte-gleiche Kopie (`laravel/resources/report-editor/blocks.json`) |

`scripts/sync_typst_lib.py` verteilt die Dateien in die Pakete,
`scripts/check_layouts.py` prüft die Layouts gegen dieses Maßblatt. Wer eine
Datei hier ändert, zieht die Kopie in calServer im selben Zug nach.

Die Parameter stehen nur in `parameters.json` des Pakets, nicht in
`layout.json`; calServer liest sie beim Öffnen im Editor dazu. Nutzt ein
Layout einen Baustein mit eigenen Parametern (Kalibrierzeichen,
Ergebnistabelle, Preisabschnitte, Falzmarken, Seitenzählung, Umgebung,
Konformitätslegende), stehen dessen Einträge unverändert wie in
`blocks.json` in `parameters.json`.

## Maße

Alle Maße im Layout sind Punkt (1 mm = 2,835 pt). Der Interpreter rechnet
A4 als 595 x 842 pt. Oben und unten bleiben je 30 mm frei: dort liegt der
Briefkopf, den calServer unter jeden Bericht legt (Logo, Firmenangaben).

### Datenblatt (Geräte-Datenblatt, Kontrollblatt, Untergeräte, Reparatur, Wartung, Preisliste)

| Maß | mm | pt |
|---|---|---|
| Rand links | 25 | 70,87 |
| Rand rechts | 20 | 56,69 |
| Rand oben | 30 | 85,04 |
| Rand unten | 30 | 85,04 |
| Inhaltsbreite | 165 | 467,44 |

- Kopfband 52 pt: Überschrift (`role` h1) 15 pt fett, darunter die
  Unterzeile 10 pt (etwa Inventarnummer · Bezeichnung), Linie bei 42 pt.
- Abschnitt: Zwischenüberschrift (`role` h2) 10 pt fett, darunter Zeilen
  mit Bezeichnung (8 pt fett, 0 bis 130 pt) und Wert (9 pt, ab 130 pt bis
  zum rechten Rand), 16 pt Zeilenabstand. Eine Angabe je Zeile: Was früher
  zusammengesetzt war („Muster GmbH, Musterstadt“), steht in zwei Zeilen,
  damit kein Trenner ohne Wert stehen bleibt.
- Tabelle: 8 pt, Kopf 8 pt fett mit Linie, wiederholt sich auf jeder Seite.
- Datum als TT.MM.JJJJ (Format `date`).
- Wahlweise Zeile: Bezeichnung und Wert tragen dieselbe Regel (`show`).
  Ist sie aus und liegt nichts anderes in der Zeile, fällt die Zeile weg und
  alles darunter im Band rückt hoch. Mehrere Bedingungen stehen als Liste in
  `show` und müssen alle gelten.
- Zustände (Ergebnis, Urteil) dürfen farbig stehen (`highlight`), nie nur
  farbig: Rot `#b00020` für nicht in Ordnung, Braun `#8a5a00` für bedingt,
  Grün `#1e6b34` für in Ordnung, Grau kursiv für offen.
- Abschnitte einer Liste (Prüfpunkte, Aufträge eines Sammelbelegs) als
  Gruppenkopf der Tabelle (`group`), grau hinterlegt.
- Ein Band, das über die Seite reißen könnte, teilt sich nicht: Titel und
  wachsender Text bilden ein Band, die Unterschriften ein eigenes.
- Angaben, die fehlen können, in einer Zeile („Name · Straße · PLZ Ort“):
  das Feld trägt `sep` (Trenner, steht nur zwischen zwei gedruckten
  Stücken) und wahlweise `prefix`/`suffix` (stehen nur, wenn das Feld etwas
  hat, etwa „USt-IdNr. “). So bleibt kein Trenner ohne Wert stehen.
- Zwei Sprachen: die zweite steht kursiv und nicht fett hinter der ersten
  („**Preisgruppe** / *Price group*“), als eigenes Stück mit `style` und
  `weight`, das nur mit seinem Feld erscheint (`prefix` " / ").
- Preisliste: Kopf mit Überschrift links und Preisgruppe, Stichtag, Währung,
  Sprache rechts (Bezeichnung 110 pt ab 258 pt, Wert rechtsbündig bis zum
  Rand, 14 pt Zeilenabstand), Ableitung vom Listenpreis links (Format
  `signed`: Vorzeichen auch bei Plus), Linie bei 57 pt. Stichtag als
  JJJJ-MM-TT wie im Datensatz: die Liste geht auch an Kunden im Ausland.
  Die Preise in den Abschnitts-Bausteinen `price_calibration`,
  `price_services`, `price_articles` und `price_conditions`
  (`price-list.typ`): vier Betragsspalten zu 54 pt im Abstand von 57 pt,
  rechts davon 34 pt für „abgel.“ und „geerbt“, links die Bezeichnung.

### Brief (Lieferschein, Versandschein, Auftragsbeleg, Leihschein) nach DIN 5008 Form B

Ränder wie das Datenblatt, dazu:

| Maß | vom Blattrand | im Layout (erstes Band) |
|---|---|---|
| Anschriftfeld (Baustein `address`) | 25 mm links, 45 mm oben, 80 x 45 mm | x 0, y 42,52, w 226,77, h 127,56 |
| Informationsblock | 125 mm links, 50 mm oben | x 283,46, y 56,69, Breite bis zum rechten Rand |
| Betreff (`role` h1) | 98,46 mm oben | y 194,06 |
| Falzmarken, Lochmarke | 105 / 210 mm, 148,5 mm | `page.fold_marks: true`, abschaltbar mit `Show_fold_marks` |

Das Anschriftfeld setzt die Rücksendeangabe an den Fuß der Zusatz- und
Vermerkzone (17,7 mm) und die Anschrift darunter, fehlende Zeilen rücken
auf, das Land nur, wenn es von dem des Absenders abweicht.

Die Rücksendeangabe kommt aus einem Datensatz (`sender`, etwa der
Mandant) oder, wo der Bericht keinen trägt, aus den Parametern:
`sender: "@parameters"` nimmt `Company_sender_line` oder setzt sie aus
`Company_name`, `Company_street`, `Company_zip` und `Company_city` zusammen;
`Company_country` ist das Heimatland. Die Parameter stehen im Modul
`address_sender` von `blocks.json`. Die Ansprechperson nimmt das Feld aus
`contact_field`, sonst die Ansprechperson der Anschrift.

Informationsblock: Zeilen 13 pt, Bezeichnung 8 pt fett (85 pt breit), Wert
9 pt. Eine wahlweise Zeile, die ausfällt, schließt sich nur in der Spalte des
Informationsblocks; das Anschriftfeld daneben bleibt, wo es ist. Was nur
gilt, wenn zwei Felder sich unterscheiden (Kontakt neben der Anschrift,
abweichende Liefer- oder Rechnungsadresse), vergleicht die Regel mit
`value_field` statt mit einem festen Wert. Zusatzfelder eines Belegs setzt
der Baustein `custom_fields` (Modul in `blocks.json`, Parameter
`Info_fields_top`/`Info_fields_bottom`): `place: top` unter die Zeilen des
Informationsblocks, `place: bottom` nach den Summen.

Belege mehrerer Arten aus einer Vorlage (Angebot, Auftrag, Lieferschein,
Rechnung): was nur zu einer Art gehört, trägt eine Regel auf
`document.type`. Summen rechtsbündig, 231 pt breit, Steuergruppen als
Tabelle darunter; der Sammelbeleg gliedert die Positionen mit `group`, dessen
eigene `show` den Datensatz fragt (`collective.is_collective`).

Geräteliste eines Briefs: erste Spalte laufende Nummer (`kind: "number"`),
letzte Spalte Kästchen zum Abhaken (`kind: "check"`), Hersteller und Modell
in eigenen Spalten. Die Empfangs- oder Rückgabebestätigung steht einmal nach
der Liste, mit Baustein `stamp`.

### Fußzeile (alle Datenblätter und Briefe)

Fußband 30 pt: Linie 0,5 pt, links Berichtsname mit Nummer (7 pt), rechts
„Seite x von y“ (7 pt), darunter der Parameter `Company_footer`. Ein
Geschäftsbrief mit Pflichtangaben des Lieferanten (Auftragsbeleg) setzt sie
dazwischen in drei Zeilen 6 pt (Anschrift und Geschäftsführung, Steuer und
Register, Bank), Fußband 56 pt.

### Logo (Baustein `logo`)

Das Logo der Installation an einer Stelle des Layouts: calServer legt es
beim Erzeugen als Datei ins Paket (`assets/logo.<endung>`) und nennt den
Pfad im Parameter `Report_logo`. Es ist das Logo aus dem Briefkopf (am
Labor, sonst global), sonst das Firmenlogo aus den Grundeinstellungen. Das
Logo füllt den Rahmen, so groß es ohne Verzerren passt, waagerecht nach
`options.align` (`left`, `center`, `right`, Vorgabe `left`), senkrecht in der
Mitte. Ohne Logo bleibt der Platz leer; die Vorschau des Editors
(`Design_preview`) zeigt dort einen gestrichelten Rahmen. Trägt ein Bericht
den Baustein, setzt calServer den Briefkopf darunter ohne Logo, damit es
nicht zweimal erscheint. Eine hochgeladene PDF-Vorlage als Briefpapier
bleibt, wie sie ist.

### Eigene Maße

Kalibrierschein (DAkkS) und Etiketten (`STICKER-*`) haben eigene Maße; für
sie prüft `check_layouts.py` nur Geometrie, Felder und Parameter.

### Kalibrierschein (`DAKKS-CALSERVER`)

Der Schein behält die Maße der DAkkS-Vorlage (Ränder 33/27/12/12 pt,
Inhaltsbreite 535 pt), weil Labore ihn so bei der DAkkS vorgelegt haben;
geändert hat sich nur, dass er jetzt ein Layout ist. Dafür kennt das Format:

- `cover`: ein eigenes Deckblatt je Datensatz ohne Kopfband (das Fußband
  bleibt). Bezeichnung deutsch 9 pt fett, darunter englisch 7,5 pt kursiv
  (0 bis 184 pt), Wert ab 186 pt mit `shrink`.
- Kalibrierzeichen `form: "auto"`: Art und Lage kommen aus
  `ShowCalibrationMark` und `CalibrationMarkStyle` (Modul `calmark_style`);
  `landscape`, `qr`, `enlarge` und `stroke` für das Zeichen im Kopf der
  Folgeseiten.
- Baustein `page_number` (Modul `page_number`): Seitenzählung im Kopf oder
  Fuß, Lage, Gesamtzahl, zweisprachig und Versatz aus den Parametern; ein
  Versatz nach unten macht das Kopfband höher.
- Abschnitte mit `break_before`/`break_after`; ein Stück mit `page_of:
  "<abschnitt>"` setzt dessen erste Seite für `{0}` ein („Ergebnisse ab
  Seite 4“).
- Fließtext: `format: "html"` an einem Stück (fett, kursiv, Absätze,
  Listen; `\n` und `/n` brechen um), `align: "justify"` für Blocksatz.
  Ein Stück trägt eine eigene Regel (`show`) und ein Parameter ein Format.
- Regeln `contains`/`not_contains` (Teiltext, Groß- und Kleinschreibung
  egal), etwa für den Kalibrierort.
- Bausteine aus `certificate.typ`: `text_blocks` (Textbausteine mit
  Bildern aus calServer, Parameter in `options.param`), `environment`
  (Umgebungsbedingungen, Modul `environment`), `standards` (Normale der
  Rückführung) und `legend` (Konformitätslegende, Modul `legend`).
- Schein ohne Akkreditierung: Setzt calServer `Accredited` = N
  (Briefpapierliste des Berichts), lassen `legend` und die Ergebnistabelle
  das Sternchen für Punkte außerhalb des Akkreditierungsumfangs weg. Was das
  Layout selbst druckt (Kalibrierzeichen, Texte), schaltet es mit `show` auf
  diesen Parameter um, wie in DAKKS-CALSERVER; `not_equals` N, damit ein
  fehlender Wert akkreditiert bedeutet.
- Freigabe: Ein Text mit `slot` (`stamp.release_name`,
  `stamp.release_date`, `stamp.release_signature`) ist der Platz, den
  calServer nach dem Erzeugen mit Name, Datum und Unterschrift der
  Freigabe füllt (ADR 2026-11-26, Freigabestempel).
- Band `collapse: false`: Zeilen fallen nicht weg (Deckblatt, Kopf der
  Ergebnisse), damit nichts unter der Kalibriermarke verrutscht.

### Messwerte mit Einheit (Format `quantity`)

Die Messwerte einer Kalibrierung (Liste `results`) tragen Zahl, SI-Vorsatz
und Einheit in drei Feldern: `fixq`, `fixq_p`, `fixq_u` (Sollwert), ebenso
`varq` (Messwert), `uut_ind` (Anzeige), `error` (Abweichung), `exp_uncert`
(erweiterte Messunsicherheit), `lower_limit`, `upper_limit`, `tol`,
`uut_range`. Das Format `quantity` an einem Feld oder einer Spalte setzt die
drei zusammen wie der Kalibrierschein: `10.0002 kΩ`, `35 µV`. Es nimmt
`<feld>_p` und `<feld>_u` neben dem Feld; fehlen sie, steht die Zahl allein.

Ein Feld oder eine Spalte mit `fallback` druckt das Ersatzfeld, wenn das
Feld leer ist, mitsamt dessen Vorsatz und Einheit: den Sollwert als
`{"field": "fixq", "fallback": "sys_actual"}` (gemessen vom Normal, wo keiner
vorgegeben ist), den Messwert als `{"field": "varq", "fallback": "uut_ind"}`
(abgelesen am Prüfling), wie die Ergebnistabelle der Bibliothek.

### Aufkleber und Etiketten (`STICKER-*`)

Papier `custom` in der Größe des Aufklebers, Rand 0, ein Band so hoch wie
der Aufkleber; der Stapeldruck (select `stickers`) setzt je Datensatz eine
Seite. Felder mittig (`valign: middle`) und mit `shrink`: Passt der Text
nicht, wird die Schrift kleiner (wie Jaspers ScaleFont), statt Zeilen zu
verlieren. Monate als JJJJ-MM (Format `month`), Akkreditierungszeichen mit
`first_word` (Zeile 1) und `lines` (Zeile 2, Umbruch bei `\n` oder `/n`).
Was eins von mehreren Werten sein kann (Codeart Code 128 oder Code 39),
prüft eine Regel mit einer Liste in `value`. Der Baustein Barcode nimmt die
Codeart aus den Barcode-Einstellungen des Mandanten (`code_field:
"barcode.type"`) und kennt die Fehlerkorrektur des QR-Codes (`ecc`). Eine
senkrechte Trennlinie ist die Kante eines Rahmens, dessen übrige Kanten
unter dem Außenrahmen liegen.

Runde Aufkleber: Ein Rahmen (`rect`) mit `radius` gleich der halben Breite
ist ein Kreis; `stroke: 0` zeichnet keine Kante. Die Füllfarbe kann ein
Parameter sein (`fill_param`, Wert `#rrggbb`, im Katalog `input: color`);
ist er leer oder keine Farbe, gilt `fill`. Monat und Jahr getrennt geben die
Formate `month_short` (`Nov`, englisch mit Locale `en`) und `year` (`2021`).

Die Etiketten bleiben dicht an der
Jasper-Vorlage und tragen im Engine-Vergleich kein `detached`.

## Prüfen

```bash
python3 scripts/check_layouts.py          # Maßblatt, Geometrie, Felder, Parameter
python3 scripts/sync_typst_lib.py --check # Kopien in den Paketen
python3 scripts/check_parameters_manifest.py
```

Gerendert wird jede Vorlage im Engine-Vergleich (`compare-engines.yml`).
Eine Vorlage als Layout trägt dort `detached`: Sie folgt dem Maßblatt, nicht
mehr der Jasper-Vorlage. Ausnahme sind die Etiketten und der Kalibrierschein,
die der Jasper-Vorlage weiter gleichen.
