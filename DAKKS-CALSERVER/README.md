# DAKKS-CALSERVER: DAkkS-Kalibrierschein

Der DAkkS-Kalibrierschein, Standardbericht für calServer V2; löst `DAKKS-JSON-SAMPLE` (V0.8.2) ab
(ab Runner 2.5.0, Stempelplätze für die Freigabe ab Runner 2.6.0).

| Datei | Zweck |
|-------|-------|
| `layout.json` | die Vorlage als Layout (Deckblatt, Seitenkopf, Abschnitte), Format `calserver.report-layout` |
| `main.typ`, `design.typ`, `jr.typ` | setzen das Layout (in allen Standardberichten gleich, zentral gepflegt, nicht hier ändern) |
| `certificate.typ` | Bausteine des Scheins: Textbausteine mit Bildern, Umgebungsbedingungen, Normale, Konformitätslegende |
| `results.typ` | die Ergebnistabelle mit allen Messwertvarianten, Nachbau von `subreports/Results.jrxml` |
| `kalibriermarke.typ` | die DAkkS-Kalibriermarke (quer/hoch, mit Symbol, nächster Kalibrierung, QR-Code) |
| `kalibriermarke/` | DAkkS-Symbol, farbig und schwarz-weiß (siehe unten) |
| `vendor/tiaoma/` | QR-Code-Erzeugung: tiaoma 0.4.0 (MIT und BSD-3-Clause, zint als WebAssembly), unverändert übernommen |
| `parameters.json` | Parameter-Katalog, nur die Parameter, die die Vorlage wirklich liest |
| `sample-data.json` | Beispieldatensatz (Vertrag `calibration-certificate`), für den Bau ohne calServer |
| `exports.json` | Zeilen und Spalten für CSV, CSVMeta und XLSX (schreibt calServer selbst) |

## Als Layout

Seit 2026-12-20 steht der Schein als `layout.json` im Paket, wie die übrigen Standardberichte. Der KI-Berichtseditor
von calServer öffnet ihn damit mit allen Parametern; eine Anpassung bleibt beim nächsten Paketstand erhalten. Maße,
Texte und Parameter sind die der handgeschriebenen Fassung davor: im Vergleich aller Fälle und Parametervarianten
gleiche Seiten und gleiche Wörter. Kleine Abweichungen zur Fassung davor: mehrzeilige Angaben auf dem Deckblatt stehen
bis 3 pt tiefer, Fließtext driftet um höchstens 1 pt, die Linie des kompakten Kopfs steht bei 41 statt 44 pt, die
Seitenzahl in der Kopfmitte neben dem Kalibrierzeichen steht mittig auf der Seite, der Versionsvermerk am linken Rand,
`/n` in einem Text mit HTML bricht jetzt die Zeile um (vorher ein Leerzeichen), zwischen HTML-Absätzen steht eine
Zeile Abstand, und ein mehrzeiliges `ExpUncType` macht den Ergebniskopf 2 pt höher.

## In calServer einsetzen

1. Administration › Berichte: einen Kalibrierbericht anlegen (Grid `calibration`, Format PDF).
2. Das ZIP dieses Ordners hochladen. Der Dialog **Report-Paket** zeigt unter **Vorlagen-Engine**
   „calServer-Vorlage“.
3. Auf einer Kalibrierung den Bericht öffnen. Mit dem Recht `report_management_admin` gibt es
   neben der Vorschau **Parameter anpassen**: die Werte aus dem Katalog, Vorschau live.

Der Bericht erzeugt PDF (PDF/UA-1, getaggt) sowie CSV, CSVMeta und XLSX (`exports.json`) und liest immer den JSON-Datensatz, kein SQL.

## Parameter

Werte kommen in dieser Reihenfolge, das Spätere gewinnt: Vorgabe aus `parameters.json`,
`/_runner/params.json` (Berichtsvariablen, Werte am Dokument), einzelne `--input Name=Wert`.

Angebunden: Kalibrierzeichen (`ShowCalibrationMark` Y/V/N, `MarkNumber1`, `MarkNumber2`, Folgeseiten,
kompakter Kopf), Seitenzählung (Position samt „keine“, zweisprachig, mit Gesamtzahl, Versatz),
alle `ShowGroup1*`-Abschnitte, die drei `*_override`, die Textbausteine (`Cert_description`,
`Cert_description_1`, `Asset_description`, `Results_description` mit `{0}` für die Startseite der Ergebnisse,
`Uncertainty_description`, `Conformity_description_1`, `Additional_information`,
`Calibration_procedure_1`, `Calibration_document`), `Results_end_note`, `sign_names`,
`ReportVersion` (leer oder „-“ druckt keinen Vermerk, Vorgabe), `environmental_conditions`, `ShowWorkstation`. Textbausteine dürfen HTML tragen wie bei Jasper; die
Vorlage setzt Absatz, Zeilenumbruch, fett, kursiv, unterstrichen, durchgestrichen, hoch- und
tiefgestellt sowie Listen um (Punkt bzw. Nummer, je Eintrag eine Zeile).

Textbausteine mit Bildern: Enthält ein Baustein von Kalibriergegenstand, Kalibrierverfahren,
Verfahrensanweisung, Messbedingungen, Messunsicherheiten oder Weiteren Hinweisen ein Bild, setzt
calServer `Text_blocks_item`, `Text_blocks_method`, `Text_blocks_document`,
`Text_blocks_conditions`, `Text_blocks_uncertainty` bzw. `Text_blocks_notes` (JSON-Liste aus
Text- und Bildeinträgen). Die Vorlage druckt sie in
der Reihenfolge, Bilder verhältnistreu auf ihren Breitenanteil (25 bis 100 %) mit
Bildunterschrift; ohne Bild bleibt der Abschnitt wie bisher. Ab Vertrag 1.20 trägt jedes Bild
seine Lage (`position`): `left` (Vorgabe), `center`, `right`, `left_with_text` bzw.
`right_with_text` (der folgende Texteintrag steht in einer Spalte neben dem Bild, 12 pt Abstand)
und `beside_previous` (in derselben Zeile wie das Bild davor, zu breite Zeilen schrumpfen
gemeinsam). Die Vorschau im Textbaustein-Dialog von calServer rechnet dieselben Zeilen nach;
wer `html()` (`jr.typ`) oder `text-blocks()` (`certificate.typ`) ändert, ändert sie mit. Reine Textbausteine der vier
Prozedur-Abschnitte setzt calServer direkt in den `procedure`-Block des Datensatzes (Vertrag
ab 1.19 für Gegenstand, Verfahrensanweisung und Messbedingungen). Den Prozedur-Block findet
calServer auch ohne die Variable `procedure_field`.

`MarkNumber1` ersetzt die erste Zeile des Kalibrierzeichens (erstes Wort), leer steht dort die
Scheinnummer. Die Umgebungsbedingungen kommen aus dem Klimabereich des Messplatzes der Kalibrierung,
sonst aus dem Messplatz oder der Ressource, die `environmental_conditions` benennt
(`environment.working_hours`, „Temp|Feuchte“, ab calServer 2026-12-21); trägt der Parameter selbst einen Text
mit `|`, gilt er als Rückfall wie im JRXML, sonst die an der Kalibrierung erfassten Werte. Ist an der Kalibrierung ein
Luftdruck eingetragen (`calibration.pressure`), steht er als dritte Zeile darunter (ohne Einheit im
Wert: hPa), sonst fällt die Zeile weg.

Ort der Kalibrierung: ab Vertrag 1.18 druckt die Vorlage `calibration.place_display`, den Ort,
den calServer aus Labor und Messplatz rechnet (Kalibrierort des Bearbeitenden Labors, bei einem
Messplatz im Außeneinsatz „Vor Ort: Kunde, PLZ Ort“), sonst wie bisher `calibration.place`.
`ShowWorkstation` = Y hängt den Messplatz an („…, Messplatz Druck 2“; trägt der Name das Wort
schon, nur der Name), außer im Außeneinsatz; calServer verlangt dann in der Abschlussprüfung
einen Messplatz an jeder Kalibrierung. `CalibrationPlace_override` gewinnt weiter über alles.

Bewusst nicht übernommen aus DAKKS-JSON-SAMPLE: `Calibration_procedure_2`, `Cert_field`,
`Measurements_description(_1)`, `ReportVariantCode`, `ShowGroup1Spacer` (im JRXML ohne
Wirkung), `P_CTAG`, `P_Image_Path`, `PrefixTable`, `Reportpath` (Systemreste) und
`QR_Code_Value` (weißer QR auf dem Deckblatt; den QR-Code setzt `CalibrationMarkQr`).

Wie im JRXML gehen bei Kalibrierverfahren und Verfahrensanweisung die Felder der Prüfprozedur
vor, die Variablen sind nur Rückfall (über Kreuz benannt: `Calibration_document` speist das
Kalibrierverfahren, `Calibration_procedure_1` die Verfahrensanweisung).

### DAkkS-Kalibriermarke

`CalibrationMarkStyle` wählt zwischen dem bisherigen Kasten (`classic`, Vorgabe) und der
DAkkS-Kalibriermarke mit Haken-Symbol nach der DAkkS-Vorlage, quer (`horizontal`) oder hoch
(`vertical`). Die Marke trägt Scheinnummer, Akkreditierungszeichen (`MarkNumber2`) und
Kalibrierdatum, mit `CalibrationMarkNextCalibration` = Y auch die nächste Kalibrierung.
`CalibrationMarkSymbol` setzt das Symbol farbig, schwarz-weiß oder lässt es weg.
`CalibrationMarkQr` stellt einen QR-Code daneben bzw. darunter: die Gerätenummer
(`asset_number`) oder den Geräte-QR-Link (`device_link`, `qr.url` aus dem Datensatz, die
öffentliche Geräteseite wie auf dem Geräteaufkleber). Auf den Folgeseiten steht die Marke quer,
ohne QR-Code, auf die Höhe des Kastens verkleinert. Die Marke gilt nur bei
`ShowCalibrationMark` = Y; „nur Werte“ bleibt beim Kasten für Briefpapier.

**Symbol-Dateien:** Das Paket bringt das DAkkS-Symbol unter `kalibriermarke/` mit, farbig
(`symbol-farbig.png`) und schwarz-weiß (`symbol-schwarz.png`, Bögen und Haken voll schwarz wie
in der DAkkS-Vorlage). Verwenden darf die Marke nur ein akkreditiertes Labor im Rahmen seiner
Akkreditierung. Wer eine eigene Fassung hat, ersetzt die Dateien im ZIP (PNG, Seitenverhältnis
etwa 1,06 : 1, freigestellt) und lädt das Paket hoch.

### Schein ohne Akkreditierung

`Accredited` = N druckt den Schein ohne Bezug auf eine Akkreditierung, etwa als
Werkskalibrierschein. Ohne Wert gilt Y: der Schein wie bisher, mit Kalibrierzeichen und
DAkkS-Texten. Mit N

- entfällt das Kalibrierzeichen auf allen Seiten, in jeder Ausführung. An seiner Stelle stehen
  `Cert_title_factory` (Vorgabe „Werkskalibrierschein“, „-“ druckt keinen Titel, etwa wenn das
  Briefpapier ihn trägt) und die Scheinnummer, auf den Folgeseiten beide neben der Seitenzahl,
- gelten eigene Textbausteine: `Cert_description_factory`, `Cert_description_1_factory` und
  `Additional_information_factory`. Leer druckt die Titelseite einen neutralen Text, der
  Abschnitt „Weitere Hinweise“ entfällt. Die Texte des akkreditierten Scheins
  (`Cert_description`, `Cert_description_1`, `Additional_information`) druckt dieser Schein nie,
- nennt der Vorgabetext zur Messunsicherheit nur den GUM. Ein eigener Text
  (`Uncertainty_description`) und die Textbausteine der Prüfprozedur gelten für beide Arten,
- entfällt das Sternchen für Messwerte außerhalb des Akkreditierungsumfangs, an den Ergebnissen
  und in der Konformitätslegende. In eigenen Legendentexten trennt dafür eine Leerzeile die
  Absätze, je Zeichen einer.

Die Kalibrierscheinnummern der verwendeten Normale bleiben, wie sie erfasst sind.

In calServer wählt das Briefpapier die Fassung: Ist an der Zeile der Briefpapierliste, die zur
Kategorie der Kalibrierung gehört, „Akkreditierter Schein“ abgewählt, setzt calServer
`Accredited` = N. Kennt die Briefpapierliste diese Angabe noch nicht, setzt eine
Berichtsvariable den Wert für den ganzen Bericht.

### Ergebnistabelle

`MeasurementDetails` wählt die Spaltenvariante wie im JRXML: 1 (Rohwerte), 2 und 22 (mit
Einheiten, Sollwert aus `fixq`/`varq` bzw. `sys_actual`/`uut_ind`), 21 (kurz), 3 und 4
(Messunsicherheit aus `exp_uncert_iso_e` bzw. `_p`), 5, 51 und 52 (MET/CAL-Layout mit Test,
Bereich, Toleranz und Abweichung). Unbekannte Werte fallen auf 1 zurück, `ModernResultsHeader`
= N schaltet auf den Kopf mit Rahmen, `ExpUncType` steht über der Tabelle. Zahlen rechnet
`results.typ` wie BigDecimal im JRXML (Ziffern und Skala, keine Gleitkommazahl), damit
Rundung auf drei bzw. zwei signifikante Stellen und SI-Vorsätze dieselbe Ziffer treffen. Einzige
bekannte Abweichung: `% rel. Abw.` und `% Tol` runden bei exakter Hälfte auf die gerade Ziffer
des erfassten Dezimalwerts; Jasper rundet den Binärwert (bei 0.15 kann Jasper 0.1 drucken,
diese Vorlage 0.2).

### Konformitätslegende

Zeichen aus `Conformity_description_2` (eines je Zeile), Texte aus `Conformity_description_3`
(ein Absatz je Zeichen); calServer setzt beide nach der Entscheidungsregel der Kalibrierung.
Leer gelten die V1-Vorgaben (?, !?, !, *). Zeichen und Text stehen paarweise in einer Zeile.
Mit `Accredited` = N fehlt die Zeile zum Sternchen.

### Sprache

`Sprache` (von calServer aus der Locale gesetzt): „Deutsch“ druckt die zweisprachigen
Vorgabetexte, „Englisch“ nur die englischen und die Seitenzahl zuerst englisch. Ohne Wert
entscheidet die Locale des Auftrags. Die Beschriftungen bleiben wie im JRXML zweisprachig.

### Freigabe

Datum, Name und Unterschrift der Freigabe sind Stempelplätze (`stamp.release_date`,
`stamp.release_name`, `stamp.release_signature`, Hilfsfunktion `stamp-slot`). Ab Runner
2.6.0 meldet der Runner ihre Lage, calServer stempelt bei der Freigabe genau dorthin.

### Parameter per Klick in der Vorschau

Die Vorlage kennzeichnet jedes Element mit den Parametern, die es liest (Kalibrierzeichen,
Texte des Deckblatts, jeder Abschnitt mit seinem Schalter und Text, Umgebungsbedingungen,
Seitenzahl, Ergebniskopf), mit `param-mark` (metadata mit Label `<param-area>`). Ab Runner 2.7.0
meldet der Runner deren Lage, wenn die Vorschau im Parameter-Editor danach fragt; ein Klick
auf einen gerahmten Bereich wählt dort den Parameter aus. Im PDF ändert sich nichts.

### Briefpapier

Kommt wie bei Jasper als Hintergrund aus calServer (Berichtseinstellung Briefpapier), die
Vorlage hält das obere Drittel des Deckblatts frei. `ShowCalibrationMark` = V druckt nur die
Werte des Kalibrierzeichens für vorgedrucktes Papier.

