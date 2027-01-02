# 📑 calServer Reports

> **Neu seit Dezember 2026:** Die Vorlagen gibt es im **calServer Hub**
> (devices.calserver.com): ansehen mit Vorschau für alle, herunterladen
> kostenlos nach Anmeldung im Portal und Freischaltung. Der Workflow
> `publish-downloads.yml` legt dafür Pakete, Info-Seiten, Vorschaubilder
> (`scripts/build_previews.py`) und den Katalog `hub.json`
> (`scripts/build_hub_catalog.py`) auf den Zweig `hub`. Mit der
> Repository-Variable `PAGES_DOWNLOADS=off` zeigt GitHub Pages statt der
> Downloads nur noch einen Hinweis auf den Hub; Runner-Spiegel und Schemata
> bleiben dort.

**Willkommen beim Community-Projekt für calServer Reportvorlagen!**  
In diesem Repository liegen die Standardberichte und Etiketten für calServer V2 (calServer Version 6), dazu Prüfplan-, Wiki-, Kategorie-, Status- und Ticket-Pakete. Die JasperReports-Vorlagen (JRXML) für calServer V1 werden hier weiter mit Bugfixes gepflegt.

> **Hinweis:** Dieses Projekt richtet sich an alle calServer-Kund:innen und Anwender:innen, die Reports erstellen, anpassen oder verbessern möchten. Ziel ist es, die Qualität, Vielfalt und Praxistauglichkeit der Reports kontinuierlich zu steigern.

---

## 🌟 Übersicht

- [Was ist dieses Projekt?](#was-ist-dieses-projekt)
- [Standardberichte für calServer V2](#standardberichte-für-calserver-v2)
- [Projektstruktur & Beispielberichte](#projektstruktur--beispielberichte)
- [Voraussetzungen](#voraussetzungen)
- [Berichte im calServer hochladen](#berichte-im-calserver-hochladen)
- [Skripte für Upload und Automatisierung](#skripte-für-upload-und-automatisierung)
- [Repository klonen & Arbeiten mit GitHub Actions](#repository-klonen--arbeiten-mit-github-actions)
- [Download der aktuellen Vorlagenpakete](#-download-der-aktuellen-vorlagenpakete)
- [Contributing & Community](#contributing--community)
- [Fehler melden & Support](#fehler-melden--support)
- [Lizenz](#lizenz)
- [Kontakt & Dank](#kontakt--dank)

---

## Was ist dieses Projekt?

Dieses Repository ist der zentrale Ort zur **gemeinsamen Entwicklung, Pflege und Verbesserung der Vorlagen** für calServer.

Es bietet:

- **Standardberichte und Etiketten für calServer V2** (Pakete `<NAME>-CALSERVER`), fertig zum Hochladen und im Berichtseditor von calServer anpassbar
- **Pakete für weitere Bereiche von calServer V2**: Prüfpläne, Wiki-Vorlagen, Kategoriebäume, Statusmodelle, Ticketmanagement
- **JasperReports-Vorlagen (JRXML) für calServer V1** als stabilen Stand, mit Bugfixes
- **Community-getriebene Fehlerbehebung** (Bugfixing) und Feature-Requests
- **Hilfestellung beim Hochladen, Testen und Deployen von Reports**

---

## Standardberichte für calServer V2

Die Pakete `<NAME>-CALSERVER` sind seit Dezember 2026 die Standardberichte von calServer V2 (report-runner ab 2.5.0):

| Bericht | Paket | Vorgänger |
|---------|-------|-----------|
| DAkkS-Kalibrierschein | [`DAKKS-CALSERVER`](DAKKS-CALSERVER/) | `DAKKS-JSON-SAMPLE` |
| Kalibrierkontrollblatt | [`KALIBRIERKONTROLLBLATT-CALSERVER`](KALIBRIERKONTROLLBLATT-CALSERVER/) | `KALIBRIERKONTROLLBLATT-JSON-SAMPLE` |
| Geräte-Datenblatt | [`INVENTORY-CALSERVER`](INVENTORY-CALSERVER/) | `INVENTORY-JSON-SAMPLE` |
| Gerät mit untergeordneten Geräten | [`SUBORDINATE-INVENTORY-CALSERVER`](SUBORDINATE-INVENTORY-CALSERVER/) | `SUBORDINATE-INVENTORY-JSON-SAMPLE` |
| Auftragsbeleg (Angebot, Bestätigung, Lieferschein, Rechnung) | [`ORDER-CALSERVER`](ORDER-CALSERVER/) | `ORDER-JSON-SAMPLE` |
| Lieferschein | [`DELIVERY-CALSERVER`](DELIVERY-CALSERVER/) | `DELIVERY-JSON-SAMPLE` |
| Versandschein (ohne Auftrag) | [`FREE-DELIVERY-CALSERVER`](FREE-DELIVERY-CALSERVER/) | `FREE-DELIVERY-JSON-SAMPLE` |
| Leihschein | [`LOCATION-CALSERVER`](LOCATION-CALSERVER/) | `LOCATION-JSON-SAMPLE` |
| Preisliste | [`PRICE-LIST-CALSERVER`](PRICE-LIST-CALSERVER/) | `PRICE-LIST-JSON-SAMPLE` |
| Reparaturbericht | [`REPAIR-CALSERVER`](REPAIR-CALSERVER/) | `REPAIR-JSON-SAMPLE` |
| Wartungsprotokoll | [`MAINTENANCE-CALSERVER`](MAINTENANCE-CALSERVER/) | `MAINTENANCE-JSON-SAMPLE` |
| DAkkS-Aufkleber 12 / 18 mm | [`STICKER-DAKKS-12MM-CALSERVER`](STICKER-DAKKS-12MM-CALSERVER/), [`STICKER-DAKKS-18MM-CALSERVER`](STICKER-DAKKS-18MM-CALSERVER/) | `STICKER-DAKKS-12MM/18MM-JSON-SAMPLE` |
| DAkkS-Aufkleber 40×30 mm mit QR | [`STICKER-DAKKS-40X30MM-QR-CALSERVER`](STICKER-DAKKS-40X30MM-QR-CALSERVER/) | `STICKER-DAKKS-40X30MM-QR-JSON-SAMPLE` |
| Geräteetikett 40×30 mm mit QR | [`STICKER-INV-40X30MM-QR-CALSERVER`](STICKER-INV-40X30MM-QR-CALSERVER/) | `STICKER-INV-40X30MM-QR-JSON-SAMPLE` |
| Kalibrieraufkleber 12 mm mit QR | [`STICKER-CAL-12MM-QR-CALSERVER`](STICKER-CAL-12MM-QR-CALSERVER/) | V1 `Kalibrieraufkleber_12mm` (neu, ohne JSON-Vorgänger) |
| QR-Etikett 9 mm | [`STICKER-INV-9MM-QR-CALSERVER`](STICKER-INV-9MM-QR-CALSERVER/) | V1 `QR_Code_View 9mm` (neu, ohne JSON-Vorgänger) |
| Runder Aufkleber „Kalibriert bis“ 20 mm | [`STICKER-CAL-ROUND-20MM-CALSERVER`](STICKER-CAL-ROUND-20MM-CALSERVER/) | neu, Hintergrundfarbe als Parameter |
| Zebra Inventar-/Kalibrier-Sticker | [`STICKER-CAL-INV-ZEBRA-CALSERVER`](STICKER-CAL-INV-ZEBRA-CALSERVER/) | `STICKER-CAL-INV-ZEBRA-JSON-SAMPLE` |

**Was in einem Paket steckt**

- `layout.json` beschreibt den Bericht im Format des Berichtseditors. Ein importierter Standardbericht lässt sich dort mit seinen Parametern anpassen, und die Anpassung bleibt beim nächsten Paketstand erhalten. Alle Standardberichte sind solche Vorlagen als Layout und folgen einem Maßblatt nach DIN 5008 (Briefe Form B mit Anschriftfeld und Falzmarken): [Maßblatt und Format](engine-compare/typst-lib/LAYOUT.md).
- `main.typ`, `design.typ`, `jr.typ` und je nach Bericht weitere Bausteine setzen das Layout. Sie sind in allen Paketen gleich und werden zentral unter [`engine-compare/`](engine-compare/) gepflegt, nicht im Paket.
- `parameters.json` ist der Parameter-Katalog, `sample-data.json` der Beispieldatensatz.
- `exports.json` (in den meisten Berichten, nicht in den Etiketten) nennt Zeilen und Spalten für CSV, CSVMeta und XLSX. Diese Formate schreibt calServer selbst aus demselben Datensatz ([Tabellenformate](https://doc.calserver.com/v2/admin/berichte/report-pakete/#tabellenformate-csv-csvmeta-xlsx)).

**Woher die Daten kommen:** Ein Standardbericht liest den JSON-Datensatz, den calServer V2 liefert, mit lesbaren Feldnamen (`serial_number`, `next_calibration_date`) statt der Metrologie-Codes (`I4202`, `C2303`). Er enthält kein SQL und ist damit unabhängig vom Datenbank-Backend (MySQL, PostgreSQL, MSSQL). PDF entsteht barrierefrei getaggt (PDF/UA-1).

**Systemberichte:** Ein paar Berichte erzeugt calServer V2 von sich aus, ohne dass jemand sie aus einem Menü wählt. Für jeden davon gibt es auf jeder Installation eine feste, nicht löschbare Zeile in der Berichtsverwaltung, den Platzhalter für sein Paket: Leihschein (`LOCATION-CALSERVER`), Preisliste (`PRICE-LIST-CALSERVER`), Auftragsbeleg (`ORDER-CALSERVER`, auch Quelle der E-Rechnung nach ZUGFeRD/EN 16931) und Versandschein (`FREE-DELIVERY-CALSERVER`). Details: [Systemberichte](https://doc.calserver.com/v2/admin/berichte/systemberichte/).

**Und die älteren Vorlagen?**

- Die Pakete mit eingebettetem SQL (`DAKKS-SAMPLE`, `ORDER-SAMPLE`, `INVENTORY-SAMPLE`, …) sind der stabile Stand für calServer V1. Sie laufen unverändert auf allen V1-Systemen und bekommen nur noch Bugfixes.
- Bestehende V1-Vorlagen bitte **nicht** auf SQL gegen das V2-Schema umschreiben. Eigene Berichte für V2 entstehen im [Berichtseditor](https://doc.calserver.com/v2/admin/berichte/berichtseditor/) oder lesen den [JSON-Datensatz](https://doc.calserver.com/v2/admin/berichte/v2-json-reports/). Beim Übersetzen zwischen alten Codes und neuen Feldnamen hilft der [FIELD-NAMES-Report](FIELD-NAMES/).
- Die `*-JSON-SAMPLE`-Pakete (JasperReports mit JSON-Datenquelle) sind durch die Standardberichte abgelöst, werden nicht weitergeführt und nicht mehr veröffentlicht. Sie bleiben im Repository, weil die CI die Standardberichte gegen sie vergleicht ([`engine-compare`](engine-compare/)).

---

## Projektstruktur & Beispielberichte

Die bereitgestellten Verzeichnisse gliedern sich wie folgt:

```text
*-CALSERVER/            # Standardberichte und Etiketten für calServer V2
├── layout.json         # der Bericht als Layout (Format des Berichtseditors)
├── main.typ, design.typ, jr.typ, ...  # gemeinsame Bausteine, zentral gepflegt
├── parameters.json     # Parameter-Katalog
├── sample-data.json    # Beispieldatensatz
├── exports.json        # Tabellenformate (nicht in jedem Paket)
└── README.md

*-JSON-SAMPLE/
└── ...                 # abgelöste Vorgänger, nur noch für den Vergleich in der CI

DAKKS-SAMPLE/           # ab hier bis STICKERS/: V1-Vorlagen mit eingebettetem SQL
├── fonts/              # Schriftarten (DejaVu) für konsistente PDF-Ausgabe
├── main_reports/       # Hauptberichte, z. B. vollständige Kalibrierscheine
├── subreports/         # Unterberichte, z. B. Tabellen, Fußzeilen, Messwerte
└── preview.jpg         # Vorschaubild des Beispielreports

DCC/
├── fonts/              # Schriftarten für den DCC-Report
├── main_reports/       # Digitaler Kalibrierschein (DCC) mit XML-Schema
└── subreports/         # Unterberichte analog zum DCC-Hauptreport

DELIVERY-STANDALONE/
├── main_reports/       # Eigenständiger Lieferschein-Report
└── subreports/         # Unterbericht für Kopf-/Adressblock

FIELD-NAMES/
├── main_reports/       # Übersichten zu Feldbezeichnungen & Sprachvarianten
└── subreports/         # Platz für optionale Detail- oder Ergänzungsreports

INVENTORY-SAMPLE/
├── main_reports/       # Messmittelberichte & Inventarlisten
└── subreports/         # Unterberichte für Messwerte, Historien usw.

KALIBRIERKONTROLLBLATT/
├── main_reports/       # Kalibrierkontrollblatt (Geräte- und Kundendaten)
└── subreports/         # Kalibrierhistorie als Unterbericht

ORDER-SAMPLE/
├── main_reports/       # Berichte für Aufträge, z. B. Angebots- oder Auftragsdokumente
└── subreports/         # Unterberichte wie Positionslisten oder Summenfelder

TRACE-FORWARD/
├── main_reports/       # Wirkungsanalyse: betroffene Geräte bei Normalen-Abweichung
│   └── Forward_Trace.jrxml
└── subreports/

TRACE-BACKWARD/
├── main_reports/       # Rückführungskette: lückenloser Audit-Nachweis
│   └── Backward_Trace.jrxml
└── subreports/

STICKERS/
└── ...                 # Aufkleber- und Etikettenvorlagen (versch. Formate)

CATEGORY-INVENTORY-DAKKS/
├── categories.json     # Inventar-Kategoriebaum (Messgröße → Normalstufe)
├── manifest.json       # sha256 je Datei
└── README.md

STATUS-CALIBRATION-DAKKS/, STATUS-CALIBRATION-METTEAM/,
STATUS-CALIBRATION-METTEAM-MINIMAL/, STATUS-INVENTORY-DAKKS/,
STATUS-REPAIR-DAKKS/, STATUS-BOOKING-DAKKS/, STATUS-LOCATION-DAKKS/,
STATUS-TICKETS-DAKKS/
├── statuses.json       # Statusmodell samt Feldfunktionen je Status
├── manifest.json
└── README.md

TICKET-CONFIG-DAKKS/, TICKET-CONFIG-DAKKS-3D/
├── ticket-config.json  # Ticketmanagement nach ISO/IEC 17025: Vorgangsarten,
│                       # Themenfelder, Prioritäten, Risikoskalen, Matrix, Formel
├── manifest.json       # (3D wird aus 2D abgeleitet, siehe scripts/)
└── README.md

PRUEFPLAN-*/
└── ...                 # Prüfplan-Pakete für calServer V2, kein Jasper
                        # (calserver.procedure-package, robots.md §0.3)

WIKI-*/
└── ...                 # Wiki-Vorlagen für calServer V2, kein Jasper
                        # (calserver.wiki-package, robots.md §0.4)

engine-compare/
└── ...                 # gemeinsame Bausteine der Standardberichte, Maßblatt
                        # und Vergleich mit den Vorgängern (README dort)

runner/
└── versions.json       # Versionen des calServer Runners auf GitHub Pages

downloads/
└── index.html, assets/ # Downloads-Seite für GitHub Pages (Inhalte baut der Workflow)

pages/
└── index.html          # Projekt-Landing-Page für GitHub Pages

schema/
├── report-parameters.schema.json   # JSON-Schema für parameters.json (V2-Pakete)
├── procedure-package.schema.json   # Manifest-Schema der Prüfplan-Pakete
├── category-package.schema.json    # Manifest-Schema der Kategorie-Pakete
├── status-package.schema.json      # Manifest-Schema der Status-Pakete
├── ticket-config-package.schema.json # Manifest-Schema der Ticketmanagement-Pakete
└── wiki-package.schema.json        # Manifest-Schema der Wiki-Vorlagen

scripts/
├── check_layouts.py                # CI-Validator für layout.json (Maßblatt, Felder, Parameter)
├── check_parameters_manifest.py    # CI-Validator für parameters.json-Manifeste
├── check_exports.py                # CI-Validator für exports.json (Tabellenformate der *-CALSERVER-Pakete)
├── compare_engines.py              # Vergleich der Standardberichte mit ihren Vorgängern (engine-compare/)
├── build_previews.py               # Vorschaubilder der Vorlagen für den calServer Hub
├── build_hub_catalog.py            # Katalog hub.json für den calServer Hub
├── build_report_collection.py      # Sammelpaket all-reports.zip
├── hub_notice.py                   # Hinweisseite auf den Hub, wenn die Downloads auf Pages abgeschaltet sind
├── build_pruefplan_manifest.py     # Manifest-Werkzeug der Prüfplan-Pakete (--write/--check)
├── build_wiki_manifest.py          # Manifest-Werkzeug der Wiki-Pakete (--write/--check)
├── build_config_manifest.py        # Manifest-Werkzeug der Kategorie-/Status-/Ticketmanagement-Pakete (--write/--check)
├── build_ticket_config_3d.py       # Leitet TICKET-CONFIG-DAKKS-3D aus der 2D-Fassung ab (--write/--check)
├── check_jasper_version.sh         # Prüft JRXML-Versionen auf 6.20.6
├── check_barcode_guards.py         # CI-Validator: kein Barcode ohne Leer-Wächter (JRXML)
├── generate_parameters_manifest.py # Erzeugt ein parameters.json-Gerüst aus einem Haupt-JRXML
├── build_dakks_json_clone.py       # Leitet DAKKS-JSON-SAMPLE aus DAKKS-SAMPLE ab
├── dakks_upload_sample.bat         # Beispielskript für den automatisierten Report-Upload (V1)
├── dcc_upload_sample.bat           # Upload-Beispiel für DCC-Reports (V1)
├── dcc_xml_writer.py               # Hilfsskript zum Erzeugen von DCC-XML
├── dcc330_writer.py                # DCC 3.3.0 (PTB) aus dem JSON-Datensatz des Kalibrierscheins
└── check_dcc330.py                 # CI-Check dazu
```

Das Skript, das die gemeinsamen Bausteine in die Pakete verteilt, steht mit seinem Ablauf in der [Anleitung zu `engine-compare`](engine-compare/README.md#gemeinsame-bausteine-pflegen).

**Hinweis:** Die Beispiele sind bewusst generisch gehalten. Sie können direkt als Grundlage für eigene Anpassungen verwendet werden.

### Parameterreferenz für den DAkkS-Report

Für calServer V2 steht der Parameter-Katalog in [`DAKKS-CALSERVER/parameters.json`](DAKKS-CALSERVER/parameters.json), erklärt im [README des Pakets](DAKKS-CALSERVER/README.md#parameter).

In der V1-Vorlage akzeptiert der Hauptbericht `DAKKS-SAMPLE/main_reports/dakks-sample.jrxml` alle gängigen calServer-Parameter (z. B. `P_CTAG`, `Reportpath`, `Sprache`, optionale Textbausteine). Eine detaillierte Tabelle mit Pflichtfeldern, Standardwerten und Unterbericht-Parametern findest du im [README des DAkkS-Berichts](DAKKS-SAMPLE/README.md#4-parameter).

---

## Voraussetzungen

* Aktive calServer-Instanz (Cloud oder On-Premise)
* Zugang zur **Reportverwaltung** im calServer (Admin-Berechtigung)
* **Für Standardberichte (V2):** kein zusätzliches Programm. Angepasst wird im Berichtseditor von calServer oder direkt in der `layout.json` des Pakets.
* **Für V1-Vorlagen:** ein JasperReports-Editor (z. B. Jaspersoft Studio) zur Bearbeitung der JRXML-Dateien.
  Stelle sicher, dass die Vorlagen mit **JasperReports Library 6.20.6** exportiert werden.
  Das Skript `scripts/check_jasper_version.sh` bricht andernfalls mit der Meldung
  `Expected JasperReports Library version 6.20.6` ab.
* Grundkenntnisse in Git und (optional) GitHub Actions

---

## Berichte im calServer hochladen

### calServer V2

1. **Administration > Berichte** öffnen und mit **Neuer Bericht** einen Eintrag anlegen: **Grid** (`calibration`, `inventory`, `booking`, …) und **Schaltflächen-Name** genügen. Systemberichte haben ihre Zeile schon.
2. Im Menü **Aktionen** der Zeile **Datei hochladen** wählen und das ZIP des Pakets angeben. Jeder Upload wird eine neue Version, frühere stehen in der **Versionshistorie**.
3. **Paket-Info** zeigt danach „calServer-Vorlage“ als Vorlagen-Engine.
4. Anpassen: Texte, Spalten und Parameter im Berichtseditor (**Administration > Dokumente & Kommunikation > Berichtseditor**).

Mehrere Berichte auf einmal: **Alle Berichtsdateien aktualisieren** nimmt das Sammelpaket `all-reports.zip` und ordnet über den Dateinamen zu.

Prüfpläne, Wiki-Vorlagen, Kategorien, Status und Ticketmanagement werden in ihrem eigenen Bereich importiert; der Weg steht im README des jeweiligen Pakets. Ausführlich: [Report-Pakete in der calServer-Doku](https://doc.calserver.com/v2/admin/berichte/report-pakete/).

### calServer V1

1. **Navigiere ins Admin-Backend** → **Reportverwaltung**.
2. Lade die gewünschte(n) JRXML-Datei(en) hoch und ergänze die Metadaten:

   * **Grid Name**: Modulzuordnung, z. B. INVENTORY, CALIBRATION, ORDER.
   * **Schaltflächenname**: Bezeichnung des Report-Buttons im Frontend.
   * **Vorlagenname / Verzeichnisname / Dateiname**: Pfad zur JRXML- oder PDF-Vorlage auf dem Server.
   * **Format**: z. B. `pdf` (weitere Formate wie HTML, XLSX nach Bedarf).
   * **Enabled**: Nur aktivierte Reports sind für Nutzer\:innen sichtbar.
3. **Speichern** und die physischen Dateien im angegebenen Verzeichnis ablegen.

   * **Statische PDFs** können direkt im Dialog „Vorlagendateien“ per Drag & Drop hochgeladen werden.
   * **Erweiterte Einstellungen** wie Variablen, Unterschriftenfelder oder Freigaberegeln lassen sich ebenfalls hier verwalten.

**Praxis-Tipp:**
Nutze Versionierung für Reports, um bei Fehlern jederzeit auf eine frühere Variante zurückzugreifen!

---

## Skripte für Upload und Automatisierung

Im Ordner `scripts` liegen die Prüfungen, die auch in jedem Pull Request laufen (Workflow „Validate Reports“), und ein paar Hilfen. Die vollständige Liste steht unter [Projektstruktur](#projektstruktur--beispielberichte), die wichtigsten:

- `check_layouts.py` prüft die `layout.json` der Standardberichte: Maßblatt, Geometrie, Felder aus `sample-data.json`, Parameter aus `parameters.json`.
- `check_exports.py` prüft die `exports.json` gegen den Beispieldatensatz.
- `check_jasper_version.sh` prüft alle JRXML-Dateien auf die erwartete JasperReports-Version 6.20.6.
- `check_barcode_guards.py` prüft, dass jedes barcode4j-Symbol (DataMatrix, Code128, Code39, EAN) nur gedruckt wird, wenn sein Wert nicht leer ist. barcode4j wirft sonst `NullPointerException: Parameter msg must not be empty`, und das bricht den ganzen Lauf ab statt nur die eine Seite (beim Stapeldruck also alle Etiketten). Läuft auch als CI-Check.
- `check_parameters_manifest.py` validiert `parameters.json`-Manifeste gegen das Schema und die Vorlage des Pakets (siehe unten).
- `generate_parameters_manifest.py` erzeugt ein `parameters.json`-Gerüst aus den `<parameter>`-Deklarationen eines Haupt-JRXML.
- `dcc_upload_sample.bat` zeigt einen Upload-Workflow für DCC-Reports.
- `dcc_xml_writer.py` unterstützt bei der Erzeugung von DCC-XML.

### Parameter beschreiben (`parameters.json`, nur V2-Pakete)

V2-Pakete (Pakete **ohne eingebettetes SQL**, die der report-runner aus
einem JSON-Datensatz füllt, erkennbar am Suffix `-CALSERVER`) beschreiben ihre
konfigurierbaren Parameter in einem **Manifest `parameters.json`** an der
Bundle-Wurzel (gleiche Ebene wie die README). calServer V2 liest
das Manifest direkt aus dem hochgeladenen ZIP und bietet die Parameter beim
Anlegen von Berichtsvariablen mit Label, Beschreibung, Typ und Standardwert
zur Auswahl an. Referenzbeispiel: [`DAKKS-CALSERVER/parameters.json`](DAKKS-CALSERVER/parameters.json).

**Wichtig:** Klassische V1/JDBC-Bundles (mit eingebettetem SQL) bekommen
**kein** Manifest — calServer ignoriert es dort, und der CI-Check bricht mit
einem Fehler ab.

Workflow für Berichtsentwickler:

1. Parameter deklarieren. Bei einem Standardbericht ist `parameters.json` die
   einzige Quelle, das Layout verweist nur darauf; bei einer JRXML-Vorlage mit
   JSON-Datenquelle stehen sie zusätzlich im JRXML. Namen konfigurierbarer
   Parameter **mit Großbuchstaben beginnen** (`Company_footer`, nicht
   `company_footer`) — calServer injiziert Berichtsvariablen als
   `ucfirst(variable_name)` (im JRXML `$P{…}`), kleingeschriebene Parameternamen sind von
   Variablen nicht erreichbar.
2. Nur bei JRXML: Gerüst erzeugen mit `python3 scripts/generate_parameters_manifest.py MEIN-BUNDLE -o MEIN-BUNDLE/parameters.json`
3. Labels und Beschreibungen (deutsch **und** englisch), Rollen
   (`variable`/`prompt`/`system`), Scope-Empfehlungen und Eingabetypen
   ergänzen — Format siehe [`schema/report-parameters.schema.json`](schema/report-parameters.schema.json).
   Bei Auswahllisten (`input: select`) kann jede Option zusätzlich eine
   `description` (was die Auswahl ändert) und eine `preview` tragen: eine
   kleine Beispieltabelle aus `columns` und `rows`, die calServer an der
   Variablenauswahl anzeigt. Sinnvoll überall, wo ein Wert wie `21` oder `51`
   für sich nichts sagt; Referenz ist `MeasurementDetails` im DAkkS-Bundle.
4. Lokal prüfen: `python3 scripts/check_parameters_manifest.py MEIN-BUNDLE`
   — derselbe Check läuft in jedem Pull Request (Workflow „Validate Reports“).

Der Paket-Build nimmt das Manifest automatisch in das Bundle-ZIP auf.

### Report-Upload per Skript (V1)

`dakks_upload_sample.bat` packt einen Bericht und lädt ihn über die API hoch.

**Vorbereitung:** Bearbeite vor Ausführung die folgenden Variablen im Skript:

```bat
set DOMAIN=deine.domain.tld
set HTTP_X_REST_USERNAME=deinUser
set HTTP_X_REST_PASSWORD=deinPasswort
set HTTP_X_REST_API_KEY=deinApiKey
set REPORT_ID=cd5797da-e7a9-0bc6-fc73-dedc595bd59b
```

Die benötigte **Report-ID** kannst du direkt im calServer ermitteln: In der
Berichtsübersicht öffnest du beim gewünschten Eintrag das Menü
„**Actions**" und klickst auf **Copy ID**. Damit wird die eindeutige ID in
deine Zwischenablage kopiert und lässt sich in der Variablen `REPORT_ID`
einfügen.

**Ausführung:**

```cmd
dakks_upload_sample.bat
```

Das Skript erstellt automatisch ein ZIP-Archiv und lädt es via `curl` zur API deiner calServer-Instanz hoch.

## Repository klonen & Arbeiten mit GitHub Actions

1. **Repository klonen:**

   ```bash
   git clone https://github.com/calhelp/calServer-reports.git
   ```

2. **Vorlagen bearbeiten** – Standardberichte (V2) in der `layout.json` ihres Pakets, V1-Vorlagen (JRXML) in Jaspersoft Studio oder einem anderen Editor.

3. **Änderungen committen & pushen** – Schicke deine Anpassungen per Pull Request (siehe [Contributing](#contributing--community)).

4. **Automatisiertes Deployment:**
   Der Workflow `.github/workflows/package-reports.yml` erstellt bei jedem Push auf `main` ZIP-Archive aller Pakete und lädt einige V1-Vorlagen – sofern eingerichtet – über die API an eine calServer-Instanz hoch.
   **Regel für V1-Pakete ohne Subreports:** Das ZIP enthält immer einen `subreports/`-Ordner. Wenn es keine Unterberichte gibt, wird ein Platzhalter `subreports/.keep` erzeugt, damit der Ordner im Archiv vorhanden bleibt.
   Die dafür notwendigen Zugangsdaten werden sicher als GitHub Secrets verwaltet:

   * `DOMAIN`
   * `HTTP_X_REST_USERNAME`
   * `HTTP_X_REST_PASSWORD`
   * `HTTP_X_REST_API_KEY`

---

## 📦 Download der aktuellen Vorlagenpakete

Der Ort für Vorlagen ist der **calServer Hub**: [devices.calserver.com/vorlagen](https://devices.calserver.com/vorlagen). Ansehen kann sie dort jeder, herunterladen ist nach Anmeldung im Portal und Freischaltung kostenlos. Berichte sind ein Teil davon, daneben stehen dort Sticker und Etiketten, Prüfpläne, Kategoriebäume, Statusmodelle und Wiki-Vorlagen. Sortiert wird thematisch. calServer V2 ist der Standard und wird nicht eigens gekennzeichnet; die V1-Vorlagen mit eingebettetem SQL stehen gesammelt in der Kategorie **„calServer V1 (Legacy)"** am Ende.

Dieselben Pakete liegen auf der [Downloads-Seite](https://calhelp.github.io/calServer-reports/downloads/) von GitHub Pages, bis sie dort mit `PAGES_DOWNLOADS=off` abgeschaltet wird; dann steht an ihrer Stelle ein Hinweis auf den Hub.

Alle aktuellen und früheren ZIP-Archive stehen zusätzlich als Release-Pakete zur Verfügung:

- [Latest Downloads (immer aktuelle Artefakte)](https://calhelp.github.io/calServer-reports/downloads/)
- [Alle Berichtspakete als ein ZIP (immer aktuell)](https://calhelp.github.io/calServer-reports/downloads/files/all-reports.zip): alle V2-Standardberichte und -Etiketten (Pakete `*-CALSERVER`) flach in einem Archiv, ohne V1-Vorlagen, Prüfpläne, Wiki-, Kategorie-, Status- und Ticket-Pakete. In calServer V2 unter **Administration > Berichte** mit **Alle Berichtsdateien aktualisieren** hochladen; zugeordnet wird über den Dateinamen. Gebaut von `scripts/build_report_collection.py` im Workflow `publish-downloads`, dasselbe Archiv hängt als `all-reports.zip` an jedem Release.
- [Letztes Release herunterladen (empfohlen)](https://github.com/calhelp/calServer-reports/releases/latest)
- [Alle Releases durchsuchen](https://github.com/calhelp/calServer-reports/releases)

**Hinweis für GitHub Pages:** Die Downloads-Seite wird vom Workflow `publish-downloads` gebaut und über die GitHub-Actions-Pages-Quelle (`actions/deploy-pages`) veröffentlicht — die Pages-Quelle muss in den Repo-Einstellungen auf **„GitHub Actions"** stehen (kein `gh-pages`-Branch nötig). Der Workflow muss mindestens einmal erfolgreich gelaufen sein.

**Die Seite zeigt immer den Stand von `main`.** Eine Änderung in einem offenen Pull Request liegt dort erst nach dem Merge, rund zwei Minuten später (`Package Reports`, danach `Publish Downloads`). Welcher Stand ausgeliefert wird, steht im Kopf der Seite (Commit und Build-Zeit), in [`downloads/latest.json`](https://calhelp.github.io/calServer-reports/downloads/latest.json) (`commitSha`, `generatedAt`) und in der `LIESMICH.txt` des Sammelpakets.

**Troubleshooting-Checkliste (optional):**
- Ist die Änderung schon in `main` gemergt?
- War der letzte `publish-downloads`-Run erfolgreich?
- Steht die Pages-Quelle auf „GitHub Actions“? Ein Branch `gh-pages` wird nicht gelesen; ein alter Stand dort ist kein Stand der Seite.

Für Entwickler:innen und zum Testen der jeweils frisch gebauten Version gibt es zusätzlich temporäre „Artifacts“ im Bereich  
[GitHub Actions](https://github.com/calhelp/calServer-reports/actions).

---

## Contributing & Community

**Wir freuen uns auf deine Beiträge!**
Egal ob Bugfix, Feature, Report-Idee oder Feedback – jede Unterstützung ist willkommen.

**So bringst du dich ein:**

1. Forke das Repository.
2. Erstelle einen neuen Branch für deine Änderungen.
3. Sende einen Pull Request mit einer kurzen, aussagekräftigen Beschreibung.
4. Nutze die GitHub-Issue-Funktion, um Bugs zu melden oder Wünsche zu äußern.

**Verhaltenskodex:**
Wir legen Wert auf einen freundlichen, offenen und respektvollen Umgang. Bitte beachte die üblichen Community-Regeln.

---

## Fehler melden & Support

Bei Fragen oder Problemen:

* **Nutze die GitHub Issues:**
  Beschreibe dein Anliegen so detailliert wie möglich (Schritte, Screenshot, ggf. calServer-Version).

* **Support:**
  Für individuellen Support, Anpassungen oder Schulungen rund um calServer-Reports kannst du dich gern an [calHelp](https://calhelp.de) wenden.

---

## Lizenz

Dieses Projekt und die darin enthaltenen Beispielvorlagen stehen unter der [MIT-Lizenz](LICENSE), sofern im jeweiligen Unterordner oder in einzelnen Dateien nichts anderes vermerkt ist.

---

## Kontakt & Dank

**calHelp / René Buske**
Web: [calhelp.de](https://calhelp.de)
E-Mail: [info@calhelp.de](mailto:info@calhelp.de)

---

**Danke an alle Mitwirkenden und an die gesamte calServer-Community für Ideen, Feedback und gemeinsames Vorankommen!**

---

*Letzte Aktualisierung: 2027-01-02*
