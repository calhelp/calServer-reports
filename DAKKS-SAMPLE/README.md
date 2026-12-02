# DAkkS-Kalibrierschein (`DAKKS-SAMPLE`)

> **Artefakt:** `dakks-sample`  
> **Hauptbericht:** `DAKKS-SAMPLE/main_reports/dakks-sample.jrxml`  
> **Unterberichte:** `DAKKS-SAMPLE/subreports/Standard.jrxml`, `DAKKS-SAMPLE/subreports/Results.jrxml`, `DAKKS-SAMPLE/subreports/TextBlocks.jrxml`

---

## 1. Zweck des Berichts

Der Bericht erzeugt einen vollständig **DAkkS-konformen Kalibrierschein** im
calServer. Er kombiniert:

- Stammdaten des kalibrierten Messmittels (Bezeichnung, Typ, Serien-/Inventarnummer),
- Auftraggeberdaten (Kunde, Adresse, interne Referenzen),
- Kalibrier­ergebnisse inklusive Toleranzen, Messunsicherheit und Konformitäts­symbolik,
- die normativ vorgeschriebenen Textbausteine (Rückführbarkeit, Messunsicherheit,
  Konformität, Zusatz­hinweise, Verfahren) sowie
- den DAkkS-Akkreditierungs­block (Markennummer, Logo, Unterschriften).

Damit deckt der Bericht den typischen Anwendungs­fall einer akkreditierten
Kalibrierstelle ab und ist gleichzeitig flexibel genug, um über Parameter an
Kundenwünsche, Sprachen und Messmittel­varianten angepasst zu werden – ohne den
Report selbst zu verändern.

| Zielgruppe | Nutzen |
| --- | --- |
| **Anwender:innen** | Erzeugt mit wenigen Parametern einen druckfertigen, mehrsprachigen Kalibrierschein. |
| **Administrator:innen / Entwickler:innen** | Dokumentierte SQL-Abfrage, Parameter­steuerung und Subreport-Struktur als Basis für individuelle Erweiterungen. |

---

## 2. Schritt-für-Schritt: Kalibrierschein erzeugen

1. **Report öffnen** – im calServer oder lokal via JasperStarter.
2. **Kalibrierung wählen** – den Pflicht­parameter `P_CTAG` mit der gewünschten
   Kalibrier-ID füllen. Die Abfrage zieht anschließend alle verknüpften Geräte-
   und Kundendaten.
3. **Pfad & Sprache setzen** – `Reportpath` auf das Verzeichnis mit den
   Unterberichten zeigen lassen und bei Bedarf `Sprache` (`Deutsch` /
   `Englisch`) anpassen.
   * Für JasperStarter steht unter
     `DAKKS-SAMPLE/main_reports/dakks-sample_params.properties` eine
     Vorlage bereit (je Parameter eine `key=value`-Zeile).
4. **Textbausteine prüfen** – optionale Parameter wie
   `Cert_description`, `Measurements_description` oder
   `Conformity_description_*` enthalten bereits DAkkS-konforme Standardtexte
   und lassen sich bei Bedarf überschreiben.
5. **Report ausgeben** – typischerweise als PDF, alternativ in jedem von
   JasperReports unterstützten Format.

---

## 3. Inhalt des Berichts

* **Titel- und Kopfbereich** – dynamischer Titel (`Kalibrierschein` /
  `Calibration Certificate`) inkl. Zertifikatsnummer aus `C2396`,
  optional über `Cert_field` überschreibbar.
* **Messmittel-Stammdaten** – Bezeichnung, Typ, Serien- und Inventarnummern
  (`I4204`, `I4203`, `I4202`, `I4201`) sowie optionaler QR-/Barcode-Wert.
* **Auftraggeber:in** – Kund:innenname und Adresse (`customer`), Datum der
  Kalibrierung (`C2301`) sowie interne Referenzen (`C2307`, `C2327`). Eine
  Anschrift mit mehr als vier Zeilen setzt die Vorlage kleiner, statt sie über
  das Datum der Kalibrierung laufen zu lassen (`textAdjust="ScaleFont"`).
* **Kalibrierstatus** – Informationen zu letzter und nächster Kalibrierung
  (`C2308`, `C2311`, `C2312`) inklusive Hervorhebung der beteiligten Personen.
* **Normative Textblöcke** – vordefinierte Absätze zu Rückführbarkeit,
  Messunsicherheit, Konformität und Zusatzinformationen, um DAkkS-Anforderungen
  zu erfüllen.
* **Unterberichte** – Abschnitt „Eingesetzte Normale“ (Subreport
  `Standard.jrxml`) und die mehrseitige Ergebnisdokumentation (Subreport
  `Results.jrxml`).

### Hinweise für den Alltag

* **Sprachwechsel & Textblöcke:** Über `Sprache` werden alle Labels und Absätze
  automatisch auf Deutsch oder Englisch gesetzt. Die JRXML-Datei enthält die
  vollständigen Standard­formulierungen inline, sodass keine externe
  `messages.properties` notwendig ist und Sonderzeichen unverfälscht erhalten
  bleiben.
* **QR-Code & Bilder:** `QR_Code_Value` sowie `P_Image_Path` erlauben das
  Einbinden von QR-Codes und Logos (z. B. DAkkS-Logo in der Fußzeile).
* **Unicode-Schrift:** Der Report nutzt die von JasperStarter mitgelieferten
  **DejaVu-Schriften** mit Identity-H-Encoding, sodass Umlaute und Sonderzeichen
  ohne eingebettete TTF-Datei erhalten bleiben.
* **Seitenzahlen im Fließtext:** Der Platzhalter `{0}` in `Results_description`
  wird durch die Seite ersetzt, auf der die Messergebnisse beginnen. Die Zahl
  steht erst fest, wenn der Unterbericht gelaufen ist; der Satz mit dem
  Platzhalter wird deshalb als eigene Zeile am Berichtsende ausgewertet, der
  restliche Text folgt darunter. Bis dahin druckte der Schein an dieser Stelle
  immer „ab Seite 1“. Ein Text ohne `{0}` erscheint unverändert und ohne
  Seitenzahl.

---

## 4. Parameter

Alle Parameter sind Strings, sofern nicht anders angegeben. Defaults stammen aus
der JRXML-Datei und greifen automatisch, wenn der Parameter beim Aufruf nicht
gesetzt wird. Die Spalte „Pflicht“ verwendet ✅ für zwingend erforderliche und ➖
für optionale Parameter.

### 4.1 Pflichtparameter {#params-required}

| Parameter | Pflicht | Standardwert | Beschreibung |
| --- | --- | --- | --- |
| `P_CTAG` | ✅ | – | Schlüssel (CTAG) der Kalibrierung in der calServer-Datenbank. Steuert sämtliche Datenbank­abfragen im Haupt- und in den Unterberichten und entscheidet damit, welche Kalibrierung gedruckt wird. |
| `Reportpath` | ✅ | `""` | Absolutes Basis­verzeichnis, in dem Haupt- und Unterberichte als `.jrxml`/`.jasper` liegen (typischerweise `.../DAKKS-SAMPLE`). Wird vom Hauptreport benötigt, um die Subreports `Standard` und `Results` zur Laufzeit auflösen zu können. |

### 4.2 Mandanten-, Sprach- und Anzeige­parameter {#params-locale}

| Parameter | Pflicht | Standardwert | Beschreibung |
| --- | --- | --- | --- |
| `PageNumberPosition` | ➖ | `HeaderLeft` | Position der Seitenzahl »Seite x von y« (Sprachwahl über `Sprache`). Erlaubte Werte: `HeaderLeft`, `HeaderCenter`, `HeaderRight`, `FooterLeft`, `FooterCenter`, `FooterRight` oder `None` (Seitenzahl ausblenden). `HeaderLeft` (Default) entspricht der bisherigen Anzeige oben links. **`Header*`-Positionen erscheinen erst ab Seite 2** – die Titelseite (Seite 1) hat keinen Seitenkopf und weist dort nur die Gesamtseitenzahl (»Anzahl Seiten des Kalibrierscheins«) aus; **`Footer*`-Positionen** werden auch auf Seite 1 in der Fußzeile gedruckt. |
| `PageNumberBilingual` | ➖ | `Y` | Zweisprachige Seitenzahl. `Y` (Default) = zweizeilig: primäre Sprache (gemäß `Sprache`) oben, die andere Sprache darunter (kleiner/kursiv), z. B. »Seite 3 von 7« über »Page 3 of 7«. `N` = nur eine Sprache gemäß `Sprache`. Wirkt an der über `PageNumberPosition` gewählten Position; `None` blendet weiterhin alles aus. Wie bei `PageNumberPosition` erscheint die Zahl bei `Header*`-Positionen erst ab Seite 2 (Titelseite ohne Seitenkopf). |
| `PageNumberShowTotal` | ➖ | `Y` | Gesamtseitenzahl in der Seitenzahl. `Y` (Default) = »Seite x von y / Page x of y«, `N` = nur »Seite x / Page x« wie im früheren Layout. Gilt für alle Positionen aus `PageNumberPosition`. Links platzierte Seitenzahlen fluchten mit dem Fließtext. |
| `PageNumberOffsetY` | ➖ | `0` | Vertikaler Versatz der Seitenzahl in Punkt (1 pt = 0,35 mm), ergänzt `PageNumberPosition` um die Höhe. `0` (Default) = bisherige Lage, größere Werte schieben nach unten, etwa `30` auf die Höhe eines Logos im Briefpapier. Im Kopf (bis 300) rücken Trennlinie und Seiteninhalt um denselben Betrag mit; im Fuß (bis 22) bleibt die Seitenzahl in der Fußzeile. Leer, negativ oder keine Zahl = `0`. |
| `PrefixTable` | ➖ | `""` | Tabellen­präfix für mandanten­fähige Installationen (z. B. `cal_`). Wird per `$P!{PrefixTable}` direkt in die SQL-Statements eingesetzt und gilt zugleich für die Unterberichte. |
| `Sprache` | ➖ | `Deutsch` | Sprache aller Labels und eingebetteten Textbausteine. Erlaubte Werte: exakt `Deutsch` oder `Englisch`; abweichende Werte fallen auf `Deutsch` zurück. |
| `ReportVersion` | ➖ | `V0.8.2` | Versions­kennzeichnung, die im Titelbereich des Berichts ausgegeben wird. |
| `ReportVariantCode` | ➖ | `""` | Ressourcenname für die Layout­steuerung. Steht in `resource.report_template` für diesen Namen der Wert `1`, wird Variante `1` (mit Lücken) aktiviert; sonst läuft Variante `0` (Standard). Leer = Variante `0`. |

### 4.3 Bilder, Codes und Akkreditierungs­block {#params-images}

| Parameter | Pflicht | Standardwert | Beschreibung |
| --- | --- | --- | --- |
| `ShowMarkOnFollowingPages` | ➖ | `Y` | Blendet den Kennzeichnungs-/Akkreditierungsblock (`MarkNumber1`, `MarkNumber2`, Kalibrierdatum oben rechts) auf Folgeseiten ein/aus. `Y` = auf allen Seiten anzeigen (Default). `N` = nur auf Seite 1 anzeigen, ab Seite 2 ausblenden. |
| `ShowCalibrationMark` | ➖ | `Y` | Steuert den Kalibrierzeichen-Kasten (`MarkNumber1`, `MarkNumber2`, Kalibriermonat) samt Beschriftung „Kalibrierzeichen / Calibration mark“. `Y` = Kasten, Beschriftung und Werte drucken (Default). `V` = nur die drei Werte drucken, ohne Rahmen und Beschriftung: für Briefpapier, das das komplette Kalibrierzeichen (DAkkS-Symbol, Kasten, Beschriftung) mit leerem Kasten trägt. `N` = auf allen Seiten ausblenden, auch auf dem Deckblatt: für Scheine ohne Kalibrierzeichen. `N` hat Vorrang vor `ShowMarkOnFollowingPages`; bei `V` entscheidet `ShowMarkOnFollowingPages` weiter über die Folgeseiten. |
| `CompactHeaderWithoutMark` | ➖ | `N` | Seitenkopf ohne Kalibrierzeichen verkürzen. `N` (Default) = der Kopf behält seine Höhe. `Y` = auf Seiten ohne Kalibrierzeichen (`ShowCalibrationMark` = `N`, oder `ShowMarkOnFollowingPages` = `N` ab Seite 2) entfällt der Platz des Kastens: Die Trennlinie sitzt knapp unter der Seitenzahl (y 56 statt y 95), der Inhalt beginnt rund 40 pt höher. Mit `PageNumberOffsetY` wandern Seitenzahl, Linie und Inhalt gemeinsam. |
| `P_Image_Path` | ➖ | `""` | Pfad zu Logos/Siegeln, die im Kopf- und Fußbereich (z. B. DAkkS-Logo) eingeblendet werden. Wird auch an den Subreport `Results` durchgereicht. |
| `QR_Code_Value` | ➖ | `""` | Inhalt für das QR-/Barcode-Element (z. B. URL zum digitalen Zertifikat). Bleibt der Wert leer, wird kein QR-Code gerendert. |
| `MarkNumber1` | ➖ | `""` | Laufende Nummer im Kalibrierzeichen. Leer (Default): Die Nummer kommt aus der Kalibrierscheinnummer (`cert_field`, siehe `Cert_field`), jeder Schein trägt damit seine eigene. Ein gesetzter Wert geht vor. In beiden Fällen wird nur der erste durch Leerzeichen getrennte Teil gedruckt, sodass z. B. `123456 (intern)` zu `123456` wird. Vorher war der Standardwert der Platzhalter `123456`. |
| `MarkNumber2` | ➖ | `D-K-\nYYYYY-ZZ-N` | Zweite Markennummer (Akkreditierungs­kennung). `\n` erzeugt einen Zeilenumbruch im gedruckten Block. |
| `sign_names` | ➖ | `Y` | Steuert die Anzeige der Namen im Unterschriftsbereich. Werte: `Y` (anzeigen, Default auch bei fehlendem Parameter) oder `N` (ausblenden). |

#### Briefpapier: was der Bericht frei lässt {#letterhead-areas}

Der Bericht druckt weder Logo noch Titel noch Laboranschrift. Das trägt das
Briefpapier, das calServer unter jede Seite legt (Berichtseinstellungen,
PDF-Vorlage mit einer Seite für das Deckblatt und einer für die Folgeseiten).
Wer eines baut, braucht die Flächen, die der Bericht selbst belegt. Angaben in
Punkten von der oberen linken Blattecke, Blatt 595 × 842:

| Seite | Der Bericht belegt | Frei für das Briefpapier |
| --- | --- | --- |
| Deckblatt | Inhalt von y 358 bis 760. Kalibrierzeichen-Kasten x 512–569, y 271–345, Beschriftung x 412–502, y 308–334 | y 22–350 über die ganze Breite (mit Kalibrierzeichen: rechts nur bis y 265), Fuß ab y 770 |
| Folgeseiten | Kopf y 12–100: Seitenzahl je nach `PageNumberPosition` links, mittig oder rechts (y 20–52), Kalibrierzeichen-Kasten x 510–567, y 19–93, Linie auf y 95. Fuß y 767–830, nur bei `Footer*`-Seitenzahl | im Kopf, was Seitenzahl und Kasten übrig lassen; im Fuß alles neben der Seitenzahl |

Drei Dinge, die dabei regelmäßig schiefgehen:

* Ein Logo oben links auf den Folgeseiten liegt unter der Seitenzahl, solange
  `PageNumberPosition` auf `HeaderLeft` steht. `FooterRight` räumt den Kopf.
* Ein Siegel oder Kopffeld für das Kalibrierzeichen gehört bündig über den
  Kasten (Unterkante y 271), dann wirkt beides wie ein Element.
* Trägt das Briefpapier das komplette Kalibrierzeichen, also DAkkS-Symbol,
  Kasten und Beschriftung, `ShowCalibrationMark` auf `V` setzen: Der Bericht
  druckt dann nur noch die drei Werte, und zwar an dieselbe Stelle wie mit
  `Y`. Der Kasten im Briefpapier muss deshalb genau auf den Flächen der
  Tabelle oben liegen, mit den Trennlinien auf y 291 und y 324 (Deckblatt)
  bzw. y 39 und y 72 (Folgeseiten): oben die laufende Nummer, in der Mitte
  die D-K-Nummer, unten der Kalibriermonat. Mit `ShowMarkOnFollowingPages` =
  `N` druckt der Bericht die Werte nur auf dem Deckblatt; dann darf die
  Folgeseite des Briefpapiers keinen leeren Kasten tragen.
* Trägt das Briefpapier auch die Nummern oder soll der Schein gar kein
  Kalibrierzeichen zeigen, `ShowCalibrationMark` auf `N` setzen. Mit
  `CompactHeaderWithoutMark` = `Y` gewinnt der Inhalt der Folgeseiten dann den
  Platz des Kastens (Linie auf y 56 statt y 95).
* Soll die Seitenzahl auf der Höhe eines Logos stehen, `PageNumberOffsetY`
  setzen (Punkt nach unten, links/mittig/rechts weiter über
  `PageNumberPosition`). Linie und Inhalt rücken im Kopf mit.
* Das Briefpapier liegt unter dem Bericht. Eine Fläche im Briefpapier verdeckt
  nie Berichtstext, ein Logo unter einer Tabelle scheint aber durch.

### 4.4 Zertifikats- und Inhaltssteuerung {#params-content}

| Parameter | Pflicht | Standardwert | Beschreibung |
| --- | --- | --- | --- |
| `Cert_field` | ➖ | `""` | Quelle der Zertifikats­nummer und des Kalibrier­kennzeichens. Erlaubte Werte: `C2396`, `C2395`, `C2364` oder `C2356`; andere Werte fallen auf `C2356` zurück. Wird zugleich an den Subreport `Standard` durchgereicht. |
| `MeasurementDetails` | ➖ | `1` | Wählt eines der Messwert-Layouts im Subreport `Results` (`1` Basis­darstellung, `2`/`22` formatierte Eingaben, `21` Kurzform ohne Spezifikations­spalten, `3` autoformatierte Anzeige, `4` ISO-konforme Unsicherheit, `5` MET/CAL-Layout für DAkkS-Scheine, `51` MET/CAL-Layout für Werkskalibrierscheine, `52` MET/CAL-Layout mit Konformitätssymbolen statt Pass/Fail und Messunsicherheit im technischen Format). Leere, nicht-numerische **und unbekannte** Eingaben werden als `1` behandelt — eine unbekannte Zahl druckte bis dahin eine komplett leere Ergebnistabelle, ohne Kopf und ohne Hinweis. **Die Variante entscheidet über das Layout, nicht darüber, ob Zahlen erscheinen** – Sollwert und Messwert greifen auf das jeweils andere Spaltenpaar zurück (siehe Abschnitt 5.2). |
| `ModernResultsHeader` | ➖ | `Y` | Tabellenkopf-Stil im `Results`-Unterbericht. Standard ist der moderne Kopf ohne umlaufende Rahmen (gilt auch für leere oder unbekannte Werte); nur ein explizites `N` schaltet auf den klassischen Kopf mit Rahmen zurück. Beide Stile sind je `MeasurementDetails`-Variante an den Datenspalten ausgerichtet. |
| `ExpUncType` | ➖ | `""` | Freitext für ergänzende Hinweise zur erweiterten Messunsicherheit (z. B. `k=2`-Anmerkungen). |
| `environmental_conditions` | ➖ | `""` | Name der Ressource, deren Klimabereich gedruckt wird. Der Bericht joint `resource.name = $P{environmental_conditions}` und liest deren Feld „Umgebungs­bedingungen“ (`environment_resources`) – ein Text mit `\|` als Trenner, links die Temperatur, rechts die Feuchte, jeweils mit Einheit, z. B. `21,0 ... 23,0 °C\|40 ... 60 %`. **Jede Hälfte fällt für sich zurück:** bleibt sie leer, druckt der Schein den an der Kalibrierung erfassten Wert (`C2311` + ` °C` bzw. `C2312` + ` %`). So steht der Klimabereich des Labors einmal an der Ressource statt in jedem Bericht erneut. |

### 4.5 Normative Textbausteine {#params-textblocks}

Alle Textbaustein-Parameter sind optional. Sie sind im JRXML mit DAkkS-konformen
Standard­formulierungen (de/en gemäß `Sprache`) vorbelegt; durch Übergabe eines
eigenen Werts wird der Standard überschrieben.

**Die Prozedur schlägt den Parameter.** Die drei `Calibration_*`-Bausteine sind
reine Fallbacks: Liefert die zur Kalibrierung gehörende Prozedur einen Text,
gewinnt sie. Gepflegt gehören diese Angaben deshalb an die Prozedur – sie gelten
dort je Prüfmittel, der Parameter dagegen je Bericht. Welches Kalibrierfeld den
Prozedurnamen trägt, entscheidet der Join `procedures.procedure_name = c.C2320`
(V2: die Berichtsvariable `procedure_field`); ohne treffende Prozedur bleiben
alle vier Prozedur-Abschnitte bei ihren Fallbacks.

| Abschnitt | Feld der Prozedur | Fallback |
| --- | --- | --- |
| Kalibrier­verfahren | `procedure_description` | `Calibration_procedure_1` → „Kalibrierverfahren nicht angegeben“ |
| Verfahrens­anweisung | `calibration_method` | `Calibration_document` → „Verfahrensanweisung nicht angegeben“ |
| Messbedingungen | `measurement_conditions` | „im permanenten Labor“ |
| Geltungs­bereich | `scope` | `calibration_item` → `standards` → `Calibration_procedure_2` → „--“ |

**Die Entscheidungsregel setzt den Abschnitt Konformität (calServer V2).** Hat
calServer Punkte der Kalibrierung bewertet, setzt es `Conformity_description_1`
bis `_3` nach der Entscheidungs­regel der Kalibrierung (ISO/IEC 17025:2017
7.8.6.2): Die Einleitung nennt die Regel mit ihrem Abschnitt in
ILAC-G8:09/2019 und das Schutzband, Zeichen und Legende passen zur Regel. Die
nichtbinäre Regel erklärt `?`, `!?`, `!` und `*` wie der Standardtext, die
beiden binären Regeln nur `!` und `*`. Eine Berichts­variable mit Text geht
vor, eine leere zählt als nicht gesetzt. Ohne von calServer bewertete Punkte
(importiert, ohne Toleranz) und in V1 bleibt es bei den Standardtexten. Wer
eigene Texte hinterlegt, hält die Zeichen neben ihren Absätzen: Zwischen zwei
Zeichen in `_2` stehen so viele Leerzeilen, wie der Absatz zum oberen Zeichen
in `_3` Zeilen hat.

| Parameter | Pflicht | Standardwert | Beschreibung |
| --- | --- | --- | --- |
| `Cert_description` | ➖ | sprachabhängig | Einleitender Vorspann zum Zertifikat (Geltungs­bereich, Verbreitung). |
| `Cert_description_1` | ➖ | sprachabhängig | Folgeabsatz zur Rückführbarkeit / Akkreditierung. |
| `Asset_description` | ➖ | sprachabhängig | Kurzbeschreibung des kalibrierten Messmittels (Asset). |
| `Results_description` | ➖ | sprachabhängig | Hinweistext zu den Mess­ergebnissen; nutzt `msg(..., Seite)` für dynamische Seitenverweise. |
| `Measurements_description` | ➖ | sprachabhängig | Erläuterung zur Methodik der Mess­unsicherheit (z. B. GUM). |
| `Measurements_description_1` | ➖ | sprachabhängig | Folgeabsatz zur Mess­unsicherheits­methodik. |
| `Uncertainty_description` | ➖ | sprachabhängig | Vollständiger Textblock zu Messunsicherheiten. Wird der Parameter gesetzt, ersetzt er den kompletten Standard­abschnitt. |
| `Conformity_description_1` | ➖ | sprachabhängig | Einleitung zur Konformitäts­bewertung. calServer V2 setzt sie nach der Entscheidungs­regel der Kalibrierung (siehe oben). |
| `Conformity_description_2` | ➖ | sprachabhängig | Mehrzeilige Kurzlegende zu den Konformitäts­symbolen, ein Zeichen je Absatz von `Conformity_description_3`: `?`, `!?`, `!`, `*` bei der nichtbinären Regel, `!` und `*` bei den binären. |
| `Conformity_description_3` | ➖ | sprachabhängig | Texte zu den Konformitäts­symbolen, ein Absatz je Zeichen von `Conformity_description_2`. |
| `Additional_information` | ➖ | sprachabhängig | Zusatzhinweise, u. a. zur internationalen DAkkS-Anerkennung. |
| `Calibration_procedure_1` | ➖ | sprachabhängig | Fallback für das angewendete Kalibrier­verfahren. Der bessere Ort ist das Feld „Beschreibung“ der Prozedur. |
| `Calibration_procedure_2` | ➖ | sprachabhängig | Fallback für den Geltungs­bereich, wenn weder Prozedur-Scope noch Kalibrier­gegenstand noch Normale gefüllt sind. Der bessere Ort ist das Feld „Geltungsbereich“ der Prozedur. |
| `Calibration_document` | ➖ | sprachabhängig | Fallback für die Verfahrens­anweisung bzw. das QMS-Dokument. Der bessere Ort ist das Feld „Kalibriermethode“ der Prozedur. |

**Textbausteine mit Bildern (calServer V2, Contract v1.15).** calServer V2
pflegt die Texte der Abschnitte Kalibrierverfahren, Messunsicherheiten und
Weitere Hinweise als Textbausteine an der Prüfprozedur. Ein reiner Text kommt
wie bisher als HTML im Parameter des Abschnitts an. Enthält ein Baustein ein
Bild (Formel, Diagramm, Foto), setzt calServer zusätzlich einen der drei
Systemparameter unten. Dann druckt an Stelle des Textfelds der Subreport
`TextBlocks.jrxml` die Folge aus Texten und Bildern (siehe 5.3). Ohne Bild
bleibt der Parameter leer, und der Abschnitt druckt exakt wie zuvor.

| Parameter | Pflicht | Standardwert | Beschreibung |
| --- | --- | --- | --- |
| `Text_blocks_method` | ➖ | leer | Kalibrierverfahren als JSON-Liste aus Text- und Bildeinträgen; gesetzt nur, wenn ein Baustein des Abschnitts ein Bild trägt. |
| `Text_blocks_uncertainty` | ➖ | leer | Dasselbe für die Messunsicherheiten. |
| `Text_blocks_notes` | ➖ | leer | Dasselbe für die weiteren Hinweise. |

### 4.6 Abschnittsumschalter (`ShowGroup1*`) {#params-showgroup}

Alle Abschnitts­parameter sind Strings (Default bzw. fehlender Parameter: `Y`)
und können auf `Y` (anzeigen) oder `N` (ausblenden) gesetzt werden. Die Werte
`0`, `false` oder `no` werden ebenfalls als „nicht anzeigen“ interpretiert.

| Parameter | Pflicht | Standardwert | Beschreibung |
| --- | --- | --- | --- |
| `ShowGroup1CalibrationItem` | ➖ | `Y` | Abschnitt „Kalibriergegenstand / Unit under test“. |
| `ShowGroup1IncomingDate` | ➖ | `Y` | Abschnitt „Datum der Anlieferung / Incoming Date“. |
| `ShowGroup1Condition` | ➖ | `Y` | Abschnitt „Zustand bei Eingang/Ausgang“. |
| `ShowGroup1Spacer` | ➖ | `Y` | Optionaler Abstand vor dem Verfahren. |
| `ShowGroup1Procedure` | ➖ | `Y` | Abschnitt „Kalibrierverfahren“ (Text aus der Prozedur, siehe 4.5). |
| `ShowGroup1ProcedureDocument` | ➖ | `Y` | Abschnitt „Verfahrens­anweisung / QMS-Dokument“ (Kalibriermethode der Prozedur, siehe 4.5). |
| `ShowGroup1MeasurementConditions` | ➖ | `Y` | Abschnitt „Messbedingungen“ (Feld „Messbedingungen“ der Prozedur, siehe 4.5). |
| `ShowGroup1CalibrationPlace` | ➖ | `Y` | Abschnitt „Ort der Kalibrierung“. |
| `ShowGroup1EnvironmentalConditions` | ➖ | `Y` | Abschnitt „Umgebungsbedingungen“ (Ressource aus `environmental_conditions`, siehe 4.4). |
| `ShowGroup1StandardsTraceability` | ➖ | `Y` | Abschnitt „Verwendete Normale / Rückführung“. |
| `ShowGroup1ResultsIntro` | ➖ | `Y` | Einleitung zu den Mess­ergebnissen. |
| `ShowGroup1MeasurementUncertainty` | ➖ | `Y` | Abschnitt „MESSUNSICHERHEITEN / UNCERTAINTY OF MEASUREMENTS“. |
| `ShowGroup1Conformity` | ➖ | `Y` | Abschnitt „KONFORMITÄT / CONFORMITY“. |
| `ShowGroup1AdditionalInformation` | ➖ | `Y` | Abschnitt „WEITERE HINWEISE / ADDITIONAL INFORMATION“. |
| `ShowGroup1ResultsDetails` | ➖ | `Y` | Tabellen­abschnitt „MESSERGEBNISSE / MEASUREMENTS RESULTS“. |

---

## 5. Unterberichte

Beide Unterberichte verwenden die gleiche Datenbank­verbindung wie der
Hauptreport und teilen sich die Parameter `PrefixTable`, `Sprache`, `P_CTAG`
sowie optional `P_Image_Path`. `Cert_field` wird zusätzlich an
`Standard.jrxml` durchgereicht.

### 5.1 `subreports/Standard.jrxml`

* **Zweck:** Tabelle der eingesetzten Normale (Referenz­geräte) inklusive
  Inventar­nummer, Beschreibung, Hersteller, Typ sowie letztem und nächstem
  Kalibrier­datum und Kalibrier­kennzeichen.
* **SQL-Grundlage:**
  ```sql
  SELECT DISTINCT i.I4201, i.I4202, i.I4203, i.I4204,
                  c.C2301, c.C2303, c.C2364
  FROM $P!{PrefixTable}standards t
  LEFT JOIN $P!{PrefixTable}inventory  i ON t.C2430 = i.MTAG
  LEFT JOIN $P!{PrefixTable}calibration c ON c.MTAG = i.MTAG AND c.C2339 = 1
  WHERE t.CTAG = $P{P_CTAG};
  ```
* **Layout:** Querformat-Tabelle mit sieben Spalten (`Inv.Nr`, `Beschreibung`,
  `Hersteller`, `Typ`, `letzte Kal.`, `nächste Kal.`, `Kalibrier­kennzeichen`).
  Die Spaltenüberschriften richten sich nach `Sprache`.

### 5.2 `subreports/Results.jrxml`

* **Zweck:** Listet die Mess­ergebnisse der gewählten Kalibrierung. Je Zeile
  werden Beschreibung, Sollwert, Messwert, zulässige Abweichungen, Mess­unsicher­heit
  und Status­symbol ausgegeben.
* **SQL-Grundlage:** Liest direkt aus `$P!{PrefixTable}results` und reduziert
  alle Felder per `COALESCE(...)` auf Strings. Filter: `WHERE ctag = $P{P_CTAG}`.
* **Woher Sollwert und Messwert kommen:** Beide stehen je nach Erfassungsweg in
  einem von zwei Spaltenpaaren — `fixq`/`varq` (Sollwert des Prüfschritts und
  Ablesung) oder `sys_actual`/`uut_ind` (Wert des Normals und Anzeige des
  Prüflings). MET/CAL liefert beide Paare; die calServer-Messwertaufnahme füllt
  `sys_actual`/`uut_ind` nur für numerische Schritte mit gesetztem `tol_ref`.
  Jede Layout-Variante band früher genau ein Paar und druckte eine leere Spalte,
  wenn der Wert im anderen stand — sichtbar als Ergebnistabelle ohne Zahlen bei
  ungesetztem `MeasurementDetails`. Heute greifen die Variablen `FixqValue` /
  `SysActualValue` / `VarqValue` / `UutIndValue` auf die Schwesterspalte zurück,
  wenn die eigene leer ist; Präfix und Einheit folgen der Spalte, aus der der
  Wert stammt. **Sind beide Paare gefüllt, druckt jede Variante unverändert das
  Paar, das sie schon immer gedruckt hat.**
* **Messbedingungen (`test_desc`):** Die erste Spalte trägt die Bezeichnung des
  Prüfschritts aus der Prozedur. Wer sie sprechend haben will („Kanal 1,
  Anzeigeabweichung bei 15 °C“), pflegt sie in der Prozedur — der Bericht
  formatiert sie nur.
* **Einheiten in den Wertespalten:** Die Varianten `2`, `21`, `22`, `3` und `4`
  setzen jede Wertespalte nach derselben Regel zusammen — Wert, SI-Vorsatz,
  Einheit, Vorsatz und Einheit zusammengeschrieben (`9.9 mg`, nicht `9.9 m g`).
  Trägt der Wert die Einheit schon im Text (`10 V`, `i.O.`), kommt nichts dazu;
  geprüft wird der Rest hinter der Zahl, damit das `E` einer
  Exponentialschreibweise nicht für eine Einheit gehalten wird. Variante `1` ist
  die Basisdarstellung und druckt bewusst die Rohwerte ohne Vorsatz und Einheit;
  ihre Spalten sind 54 px breit und nehmen keine Einheit mehr auf. Wer Einheiten
  im Ausdruck braucht, nimmt `2` oder `22` — dieselben Spalten, formatiert.
* **Die Varianten auf einen Blick:**

  | Variante | Spalten (links nach rechts) | Sollwert / Messwert aus | Einheiten in den Wertespalten |
  | --- | --- | --- | --- |
  | `1` | Messbedingungen · Sollwert · untere Spez. · Messwert · obere Spez. · % rel. Abw. · erw. MU · % Tol · Konformität | `fixq` / `varq` | nein (Basisdarstellung, Rohwerte) |
  | `2` | wie `1`, breitere Spalten | `fixq` / `varq` | ja |
  | `22` | wie `2` | `sys_actual` / `uut_ind` | ja |
  | `21` | Messbedingungen · Sollwert · Messwert · % rel. Abw. · erw. MU | `sys_actual` / `uut_ind` | ja |
  | `3` | Messbedingungen · Sollwert · Messwert · % rel. Abw. · erw. MU · % Tol · Konformität | `fixq` / `varq` | ja |
  | `4` | wie `3`, Unsicherheit aus `exp_uncert_iso_p` statt `exp_uncert_iso_e` | `fixq` / `varq` | ja |
  | `5` | Test · Bereich · Richtiger Wert / Messbedingung · Anzeige · Toleranz · Abweichung · erw. MU · % Tol. / Hinweise | `sys_actual` / `uut_ind` | ja |
  | `51` | Test · Bereich · Richtiger Wert / Messbedingung · Anzeige · Toleranz · Abweichung · % Tol. · erw. MU · Hinweise | `sys_actual` / `uut_ind` | ja |
  | `52` | wie `5`; % Tol. ohne die Wörter Pass/Fail, erw. MU mit zwei signifikanten Stellen und SI-Vorsatz | `sys_actual` / `uut_ind` | ja |

  Jede Spalte jeder Variante hat eine Datenzelle, und jede Datenzelle steht
  exakt unter ihrem Spaltenkopf — in beiden Kopfstilen. `21` und `22` drucken
  bewusst das andere Spaltenpaar; welches von beiden der Sollwert ist, hängt am
  Toleranzbezug der Prozedur, deshalb gibt es die Varianten überhaupt.

* **Varianten `5`, `51` und `52` (MET/CAL-Layout):** Alle drei folgen dem Aufbau der
  MET/CAL-Kalibrierscheine und lesen dafür Spalten, die die anderen Varianten
  nicht brauchen. Jede davon darf leer sein.

  | Spalte | Quelle | Rückfall |
  | --- | --- | --- |
  | Test | Hauptnummer aus `test_step` (`1.001` wird `0001`); nicht-numerische Werte unverändert | leer |
  | Bereich | `uut_range` (+`_p`/`_u`) | leer |
  | Richtiger Wert | `sys_actual` (+`_p`/`_u`) | `fixq` |
  | Messbedingung (zweite Zeile) | `condition2` | `@` + `mod1` (+`_p`/`_u`) |
  | Anzeige | `uut_ind` (+`_p`/`_u`) | `varq` |
  | Toleranz | `tol_pos` / `tol_neg` (+`_p`/`_u`) | `tol` (+`_p`/`_u`), sonst halbe Spanne aus `upper_limit` − `lower_limit` |
  | Abweichung | `error` (+`_p`/`_u`) | Anzeige − richtiger Wert, wenn beide dieselbe Einheit tragen |
  | erw. MU | `exp_uncert` (+`_p`/`_u`), `°C` wird `K` | leer |
  | % Tol. | `tol_err`, drei signifikante Stellen, dahinter `Pass` oder `Fail` aus `pass_fail` | leer |
  | Hinweise | `?`, `!?`, `!` aus `pass_fail`, dazu `*` aus `accred` | leer |

  Toleranz und Abweichung druckt Variante `5` wie MET/CAL mit drei
  signifikanten Stellen und dem passenden SI-Vorsatz (`0.63 °C` wird `630 mK`,
  `0.0000105 V` wird `10.5 µV`); als Temperaturdifferenz steht `K` statt `°C`.
  Einheiten ohne Vorsatz (`%rH`, `%`, `dB`) bleiben, wie sie erfasst sind. Eine
  asymmetrische Toleranz steht zweizeilig als `+…` und `-…`. Variante `51`
  druckt die Toleranz in der erfassten Einheit ohne Umrechnung (`0.63 °C`), die
  Abweichung wie Variante `5`. `test_desc` hat in diesen Layouts keine Spalte;
  Zwischenüberschriften kommen wie bei MET/CAL aus `remark`-Zeilen und stehen
  in Normalschrift statt fett.

  Variante `52` ist Variante `5` mit zwei Unterschieden:

  * **Konformität nur als Symbol.** Hinter der Toleranzausnutzung steht kein
    `Pass` oder `Fail`. Die Aussage tragen allein die Symbole der Legende im
    Abschnitt Konformität: kein Symbol heißt innerhalb der Spezifikation, `?`
    innerhalb, aber wegen der Messunsicherheit nicht eindeutig, `!?` außerhalb,
    aber nicht eindeutig, `!` außerhalb. `*` kennzeichnet weiter die Zeilen
    nach `accred`. Die Zuordnung aus `pass_fail` ist dieselbe wie in `5`.
  * **Erweiterte Messunsicherheit im technischen Format.** Der Zahlenwert wird
    auf zwei signifikante Stellen gerundet (EA-4/02 M:2022, Abschnitt 6.3;
    DAkkS-DKD-3) und mit einem SI-Vorsatz in Dreierschritten gedruckt, sodass
    die Zahl zwischen 1 und 999 liegt: `0.31 K` wird `310 mK`, `0.000058 V`
    wird `58 µV`, `0.003 mV` wird `3.0 µV`. `°C` wird wie bisher `K`. Gerundet
    wird kaufmännisch; bei zwei Stellen verkleinert das den Wert nie um mehr
    als 5 %, die Grenze, ab der EA-4/02 aufzurunden verlangt. Einen Vorsatz
    bekommen nur Einheiten, die ihn tragen (`V`, `A`, `Ω`, `Hz`, `W`, `F`,
    `H`, `S`, `K`, `s`, `m`, `g`, `Pa`, `bar`, `N`, `VA`); `%rH`, `%`, `dB`
    und alles andere bleiben in ihrer Einheit und werden nur gerundet. Ist
    `exp_uncert` keine Zahl, steht der Wert wie in Variante `5`.

  Was Variante `52` nicht tut: Sie rundet Anzeige und richtigen Wert nicht auf
  die letzte Stelle der Messunsicherheit. Die Messwerte stehen, wie sie
  erfasst sind; die Stellenzahl gibt die Prozedur vor.
* **Besonderheiten:**
  * Variante `1` druckt den Sollwert in der Spalte `Sollwert / True Value`, die
    ihr Tabellenkopf seit jeher ausweist; bis dahin war die Spalte in beiden
    Kopfstilen ohne Datenzelle und damit immer leer.
  * `ToleranceRange` entscheidet automatisch zwischen ±-Anzeige und
    Min/Max-Spalten.
  * `RoundedRelError` rundet die relative Abweichung auf eine Nachkommastelle;
    `RoundedTolErr` rundet die Toleranzausnutzung auf ganze Prozent und deckelt
    sie bei `>500`; Werte in Exponentialschreibweise (`3.22e-011`, so schreibt
    MET/CAL eine Null) werden als Zahl gelesen statt unverändert gedruckt. Das Prozentzeichen steht im Spaltenkopf, nicht in der Zelle.
  * `FormattedUncertainty` formatiert wissenschaftliche Schreib­weisen
    (`×10ⁿ`), sofern keine HTML-Markups vorliegen.
  * `ExpUncertaintyDisplay` setzt die erweiterte Messunsicherheit aus
    `exp_uncert`, `exp_uncert_p` und `exp_uncert_u` zusammen (`°C` wird zu `K`);
    die Varianten `3`/`4` ziehen den fertigen Text aus `exp_uncert_iso_e` bzw.
    `exp_uncert_iso_p` vor, sofern er gefüllt ist.
  * Die Konformitätsspalte übersetzt `pass_fail` in die Symbolik der Legende
    (`i.T.`, `?`, `!?`, `!`). Sie erwartet MET/TEAMs Schreibweise (`Pass`,
    `Fail`, `Pass Indeterminate`, `Fail Indeterminate`); alles andere — auch
    ein bereits übersetztes Symbol — druckt eine leere Zelle.
  * **Kennzeichnung (`accred_mark`, `accred`):** Das `*` kennzeichnet
    Messergebnisse außerhalb des Akkreditierungsumfangs; was es bedeutet, sagt
    die Legende (`Conformity_description_3`). Die Vorlage entscheidet in zwei
    Stufen:

    1. **Liefert der Datensatz das Druckfeld `accred_mark`, gilt nur dieses
       Feld.** `*` kennzeichnet die Zeile, jeder andere Wert, auch der leere,
       druckt kein Zeichen. Wer den Datensatz baut, kennt die Herkunft der
       Zeile und damit die Lesart von `accred`: calServer V2 schreibt
       `accred = 1` für „im Umfang“, MET/CAL setzt das Flag für die
       gekennzeichnete Zeile. calServer liefert das Feld ab dem Vertrag
       `calibration-certificate` v1.14 (JSON-Paket `DAKKS-JSON-SAMPLE`).
    2. **Fehlt das Feld, gilt wie bisher das MET/CAL-Flag `ACCRED`**
       (Results-Tabelle, Spalte `accred`). Das ist der Weg dieses SQL-Berichts
       (die Abfrage liefert `accred_mark` als `NULL`) und jedes älteren
       Datensatzes. `ACCRED` ist in der Prozedur standardmäßig `No` (`0`) und
       wird vom Prozedurschreiber gezielt pro Test (`TSET`) oder für die
       ganze Prozedur (`VSET`) auf `Yes` (`1`) gesetzt; die Werte
       `2`…`32767` sind weitere Kennzeichnungsarten. Das Zeichen folgt dem
       Flag:

       | `accred` | Bedeutung | Druck |
       | --- | --- | --- |
       | `1`, `y`, `yes`, `ja`, `true`, `2`…`32767` | Flag gesetzt, Zeile gekennzeichnet | `*` |
       | `0`, `n`, `no`, `nein`, `false` | Flag nicht gesetzt (MET/CAL-Standard) | kein Zeichen |
       | leer / nicht erfasst | keine Aussage erfasst | kein Zeichen |

       Ein Schein, dessen Prozedur `ACCRED` nie setzt, trägt also kein
       Zeichen; die Fußnote erscheint nur in den Zeilen, die der
       Prozedurschreiber ausdrücklich gekennzeichnet hat.
  * Das Zeichen steht in den Varianten `1`, `2`, `22`, `3` und `4` hinter der
    Konformitätsaussage. Variante `21` hat keine Konformitätsspalte und hängt
    es deshalb an die Messbedingung — die Kennzeichnungspflicht gilt in jeder
    Variante.
  * **Zeilenumbruch statt Textverlust:** Jede Zelle des Detailbands wächst mit
    ihrem Inhalt (`textAdjust="StretchHeight"`), alle Zellen einer Zeile werden
    gleich hoch (`stretchType="ContainerHeight"`) und der Text sitzt oben. Ein
    langer Wert läuft damit in die nächste Zeile, statt am Spaltenrand
    abgeschnitten zu werden — betroffen waren vor allem `test_desc`
    („Messbedingungen“, 70 px in Variante `1`), Werte mit Vorsatz und
    ausgeschriebener Einheit (`1234.5678 Milli Ampere`) und die gedeckelte
    Toleranzausnutzung `>500` in der 16 px schmalen Spalte `% Tol`. Kurze
    Zeilen bleiben exakt 14 px hoch, die Seitenaufteilung bestehender Scheine
    ändert sich dadurch nicht.
  * Der Tabellenkopf existiert je `MeasurementDetails`-Variante in einer
    modernen (Standard, ohne umlaufende Rahmen) und einer klassischen
    Ausführung (`ModernResultsHeader=N`); beide sind an den Datenspalten
    der jeweiligen Variante ausgerichtet.
* **Frame-Auswahl über `MeasurementDetails`** – siehe Parameter­tabelle, Abschnitt 4.4.

### 5.3 `subreports/TextBlocks.jrxml`

Druckt einen Abschnitt aus Text und Bildern in der gepflegten Reihenfolge. Er
hat keine Datenbankverbindung: Datenquelle ist eine `JsonDataSource` über den
Parameter des Abschnitts (`Text_blocks_method`, `_uncertainty`, `_notes`),
dessen Wurzel eine Liste ist. Jeder Eintrag ist entweder

* `{"kind": "text", "html": "…"}`: ein Textstück, gedruckt mit
  `markup="html"` wie das Textfeld, das der Subreport ersetzt, oder
* `{"kind": "image", "image": "<Base64>", "width": 25|50|75|100, "caption": "…"}`:
  ein PNG-, JPEG- oder GIF-Bild in Prozent der Textbreite (535 pt), darunter
  die Bildunterschrift in 8 pt. Auf einem deutschen Schein trägt sie Deutsch
  und darunter Englisch kursiv.

Jasper kann die Breite eines Elements nicht aus den Daten nehmen. Je Breite
gibt es deshalb ein eigenes Band; das Bild skaliert darin mit `RealSize` und
behält sein Seitenverhältnis. Zwischen zwei Einträgen stehen 8 pt Abstand.
Übergeben werden nur `Sprache` und `REPORT_LOCALE`.

### 5.4 Integration & Pflege

* Subreports werden im Hauptreport als kompiliertes `.jasper` referenziert
  (`Standard.jasper` bzw. `Results.jasper`). Stelle sicher, dass die
  `.jrxml`-Dateien vor dem Ausführen kompiliert werden, damit die
  Subreport-Pfade auflösbar sind.
* Struktur- oder Parameter­änderungen sollten sowohl im Haupt- als auch im
  jeweiligen Unterreport gepflegt werden.
* Durch konsequente Nutzung von `PrefixTable` lassen sich die Reports in
  Mandanten­umgebungen mit Tabellen­präfixen wiederverwenden.

---

## 6. Datenquellen & SQL des Hauptberichts

Die Hauptabfrage kombiniert drei Kernbereiche der calServer-Datenbank:

* `$P!{PrefixTable}calibration c` – Zertifikats­daten inkl. Felder
  `C2301`, `C2307`, `C2327`, `C2308`, `C2311`, `C2312`.
* `$P!{PrefixTable}inventory  i` – Messmittel­stammdaten
  (`I4201`–`I4206`, `I4224`).
* `$P!{PrefixTable}customers cu` – Auftraggeber:in für Anschrift und Namen.

```sql
SELECT CASE UPPER(COALESCE($P{Cert_field}, ''))
         WHEN 'C2396' THEN COALESCE(c.C2396, "")
         WHEN 'C2364' THEN COALESCE(c.C2364, "")
         WHEN 'C2356' THEN COALESCE(c.C2356, "")
         ELSE COALESCE(c.C2356, "")
       END AS cert_field,
       DATE_FORMAT(C2301, '%Y-%m')   AS cal_date,
       COALESCE(i.I4204, "")          AS I4204,
       COALESCE(i.I4201, "")          AS I4201,
       COALESCE(c.C2314, "--")        AS C2314
FROM   $P!{PrefixTable}calibration c
LEFT JOIN $P!{PrefixTable}inventory  i ON i.MTAG = c.MTAG
LEFT JOIN $P!{PrefixTable}customers cu ON cu.KTAG = i.KTAG
WHERE  c.CTAG = $P{P_CTAG};
```

### Prozedurtexte tragen Auszeichnung — und zwar eine begrenzte

Die vier Prozedurfelder (`p.calibration_item`, `p.calibration_method`,
`p.procedure_description`, `p.measurement_conditions`) landen in Textfeldern
mit `markup="html"`. JasperReports schickt sie damit durch seinen
Markup-Prozessor (`JEditorPaneHtmlMarkupProcessor`), und der ist **kein
Browser**: Er parst mit Swings `HTMLEditorKit` und übernimmt aus dem Ergebnis
ausschliesslich Zeichenlauf-Attribute.

| Übernommen | Verworfen |
|------------|-----------|
| `b`/`strong`, `i`/`em`, `u`, `s`/`strike`/`del` | Tabellen, Bilder, alles Eingebettete |
| `sub`, `sup` | `text-align`, Einzüge, `class`, alle CSS-Layoutregeln |
| `br`, `p` (Zeilen- und Absatzumbruch) | `div` und Unbekanntes (Inhalt bleibt, Hülle fällt) |
| `ul`, `ol`, `li` (Aufzählungszeichen, Nummerierung) | — |
| `font`/`span` mit Farbe, Grösse, Schriftfamilie; `a href` | — |

Die letzte Zeile ist der Sonderfall: Der Prozessor kann sie, calServer
**schreibt sie trotzdem nicht** in die Spalten. Eine Schriftfamilie aus dem
Markup ersetzt die Berichtsschrift (DejaVu Sans) durch eine, die im PDF nicht
eingebettet ist — Umlaute fallen dann auf ein Ersatzglyph zurück; Überschriften
bringen über Swings Standard-Stylesheet ihre eigene Grösse mit. Der
Prozedur-Editor in calServer bietet deshalb nur die erste Hälfte der linken
Spalte an, und `App\Support\ReportHtml` setzt sie beim Speichern durch.

**Für eine eigene Befüllung dieser Spalten heisst das zweierlei:** Klartext muss
escaped sein — ein „<" verschluckt sonst still den Rest der Zeile („U < 10 V"
druckt als „U") —, und ein Zeilenumbruch muss als `<br/>` kommen, weil `\n` in
HTML ein Leerzeichen ist.

### Typische Anpassungen

* **Weitere Sprachen** – zusätzliche Locale-Logik über `Sprache` ergänzen; die
  eingebetteten Default-Texte können durch eigene Parameter­werte oder
  optionale `resourceBundles` überschrieben werden.
* **Kundenspezifische Logos** – Bildplatzhalter mit `P_Image_Path` befüllen
  oder eigene Bildkomponenten einfügen.
* **Erweiterte Datenfelder** – zusätzliche Felder via `LEFT JOIN` in der
  Hauptabfrage ergänzen und als `<field>` registrieren.
* **Digitale Signaturen** – `REPORT_CONNECTION` für Scriptlets nutzen, um
  qualifizierte Signaturen einzubetten.

---

## 7. Troubleshooting

* **Leere Ausgabe** – prüfen, ob `P_CTAG` auf eine vorhandene Kalibrierung
  zeigt und ob der angemeldete Benutzer Zugriff auf die Tabellen hat.
* **Unterberichte fehlen** – sicherstellen, dass `Reportpath` auf den Ordner mit
  den `.jrxml`-Dateien zeigt (JasperReports kompiliert sie zur Laufzeit, falls
  keine `.jasper`-Dateien bereitliegen).
* **Falsche Sprache** – der Parameterwert muss exakt `Deutsch` oder `Englisch`
  lauten; ansonsten greift der deutsche Default.
* **Zertifikatsnummer fehlt** – optionalen Text über `Cert_field` setzen oder
  den Datenbankwert in `C2396` prüfen.
* **Seitenumbrüche anpassen** – der Haupttitel nutzt `isTitleNewPage="true"`;
  bei Bedarf die Startseite über den Report-Parameter `isTitleNewPage` anpassen.
