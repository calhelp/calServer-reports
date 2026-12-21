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
In diesem Repository bündeln wir Beispielberichte (JRXML) für den calServer, schaffen einen Raum für gemeinsames Bugfixing, aktiven Austausch und die nachhaltige Weiterentwicklung von Reportvorlagen.

> **Hinweis:** Dieses Projekt richtet sich an alle calServer-Kund:innen und Anwender:innen, die Reports erstellen, anpassen oder verbessern möchten. Ziel ist es, die Qualität, Vielfalt und Praxistauglichkeit der Reports kontinuierlich zu steigern.

---

## 🌟 Übersicht

- [Was ist dieses Projekt?](#was-ist-dieses-projekt)
- [Projektstruktur & Beispielberichte](#projektstruktur--beispielberichte)
- [Voraussetzungen](#voraussetzungen)
- [Berichte im calServer hochladen](#berichte-im-calserver-hochladen)
- [Skripte für Upload und Automatisierung](#skripte-für-upload-und-automatisierung)
- [Repository klonen & Arbeiten mit GitHub Actions](#repository-klonen--arbeiten-mit-github-actions)
- [Ausblick: calServer V2 und die Zukunft der Reportvorlagen](#ausblick-calserver-v2-und-die-zukunft-der-reportvorlagen)
- [Contributing & Community](#contributing--community)
- [Fehler melden & Support](#fehler-melden--support)
- [Lizenz](#lizenz)
- [Kontakt & Dank](#kontakt--dank)

---

## Was ist dieses Projekt?

Dieses Repository ist der zentrale Ort zur **gemeinsamen Entwicklung, Pflege und Verbesserung von JasperReports-Vorlagen (JRXML)** für den calServer.  

Es bietet:

- **Beispielreports** zur Orientierung und als Startpunkt für eigene Anpassungen
- **Ordnerstrukturen für verschiedene Anwendungsfälle** (z. B. DAKKS-Berichte, Auftragsberichte)
- **Community-getriebene Fehlerbehebung** (Bugfixing) und Feature-Requests
- **Hilfestellung beim Hochladen, Testen und Deployen von Reports**

---

## Projektstruktur & Beispielberichte

Die bereitgestellten Verzeichnisse gliedern sich wie folgt:

```text
DAKKS-SAMPLE/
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
└── ...                 # Prüfplan-Pakete für calServer V2 — kein Jasper
                        # (calserver.procedure-package, robots.md §0.3)

WIKI-*/
└── ...                 # Wiki-Vorlagen für calServer V2 — kein Jasper
                        # (calserver.wiki-package, robots.md §0.4)

downloads/
└── ...                 # GitHub-Pages-Downloads (generiert durch Workflow)

pages/
└── index.html          # Projekt-Landing-Page für GitHub Pages

schema/
├── report-parameters.schema.json   # JSON-Schema für parameters.json (V2-JSON-Bundles)
├── procedure-package.schema.json   # Manifest-Schema der Prüfplan-Pakete
├── category-package.schema.json    # Manifest-Schema der Kategorie-Pakete
├── status-package.schema.json      # Manifest-Schema der Status-Pakete
├── ticket-config-package.schema.json # Manifest-Schema der Ticketmanagement-Pakete
└── wiki-package.schema.json        # Manifest-Schema der Wiki-Vorlagen

scripts/
├── check_jasper_version.sh         # Prüft JRXML-Versionen auf 6.20.6
├── check_barcode_guards.py         # CI-Validator: kein Barcode ohne Leer-Wächter
├── check_parameters_manifest.py    # CI-Validator für parameters.json-Manifeste
├── check_exports.py                # CI-Validator für exports.json (Tabellenformate der *-CALSERVER-Pakete)
├── build_config_manifest.py        # Manifest-Werkzeug der Kategorie-/Status-/Ticketmanagement-Pakete (--write/--check)
├── build_ticket_config_3d.py       # Leitet TICKET-CONFIG-DAKKS-3D aus der 2D-Fassung ab (--write/--check)
├── generate_parameters_manifest.py # Erzeugt ein parameters.json-Gerüst aus dem Haupt-JRXML
├── dakks_upload_sample.bat         # Beispielskript für den automatisierten Report-Upload
├── dcc_upload_sample.bat           # Upload-Beispiel für DCC-Reports
└── dcc_xml_writer.py               # Hilfsskript zum Erzeugen von DCC-XML
````

**Hinweis:** Die Beispiele sind bewusst generisch gehalten. Sie können direkt als Grundlage für eigene Anpassungen verwendet werden.

### Parameterreferenz für den DAkkS-Report

Der Hauptbericht `DAKKS-SAMPLE/main_reports/dakks-sample.jrxml` akzeptiert alle gängigen calServer-Parameter (z. B. `P_CTAG`, `Reportpath`, `Sprache`, optionale Textbausteine). Eine detaillierte Tabelle mit Pflichtfeldern, Standardwerten und Unterbericht-Parametern findest du im [README des DAkkS-Berichts](DAKKS-SAMPLE/README.md#4-parameter).

---

## Voraussetzungen

* Aktive calServer-Instanz (Cloud oder On-Premise)
* Zugang zur **Reportverwaltung** im calServer (Admin-Berechtigung)
* JasperReports Editor (z. B. Jaspersoft Studio) zur Bearbeitung der JRXML-Dateien. 
  Stelle sicher, dass die Vorlagen mit **JasperReports Library 6.20.6** exportiert werden. 
  Das Skript `scripts/check_jasper_version.sh` bricht andernfalls mit der Meldung 
  `Expected JasperReports Library version 6.20.6` ab.
* Grundkenntnisse in Git und (optional) GitHub Actions

---

## Berichte im calServer hochladen

Um eigene Reports in den calServer zu integrieren, befolge diese Schritte:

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

Im Ordner `scripts` findest du neben dem Batch-Skript `dakks_upload_sample.bat` weitere Hilfen:

- `check_jasper_version.sh` prüft alle JRXML-Dateien auf die erwartete JasperReports-Version 6.20.6.
- `check_barcode_guards.py` prüft, dass jedes barcode4j-Symbol (DataMatrix, Code128, Code39, EAN) nur gedruckt wird, wenn sein Wert nicht leer ist. barcode4j wirft sonst `NullPointerException: Parameter msg must not be empty`, und das bricht den ganzen Lauf ab statt nur die eine Seite (beim Stapeldruck also alle Etiketten). Läuft auch als CI-Check.
- `check_parameters_manifest.py` validiert `parameters.json`-Manifeste gegen das Schema und das Haupt-JRXML (läuft auch als CI-Check, siehe unten).
- `generate_parameters_manifest.py` erzeugt ein `parameters.json`-Gerüst aus den `<parameter>`-Deklarationen eines Haupt-JRXML.
- `dcc_upload_sample.bat` zeigt einen Upload-Workflow für DCC-Reports.
- `dcc_xml_writer.py` unterstützt bei der Erzeugung von DCC-XML.

### Parameter beschreiben (`parameters.json`, nur V2-Pakete)

V2-Pakete (Pakete **ohne eingebettetes SQL**, die der report-runner aus
einem JSON-Datensatz füllt, erkennbar am Suffix `-CALSERVER`) können ihre
konfigurierbaren Parameter in einem **Manifest `parameters.json`** an der
Bundle-Wurzel beschreiben (gleiche Ebene wie die README). calServer V2 liest
das Manifest direkt aus dem hochgeladenen ZIP und bietet die Parameter beim
Anlegen von Berichtsvariablen mit Label, Beschreibung, Typ und Standardwert
zur Auswahl an. Referenzbeispiel: [`DAKKS-CALSERVER/parameters.json`](DAKKS-CALSERVER/parameters.json).

**Wichtig:** Klassische V1/JDBC-Bundles (mit eingebettetem SQL) bekommen
**kein** Manifest — calServer ignoriert es dort, und der CI-Check bricht mit
einem Fehler ab.

Workflow für Berichtsentwickler:

1. Parameter wie gewohnt im JRXML deklarieren. Namen konfigurierbarer
   Parameter **mit Großbuchstaben beginnen** (`Company_footer`, nicht
   `company_footer`) — calServer injiziert Berichtsvariablen als
   `$P{ucfirst(variable_name)}`, kleingeschriebene Parameternamen sind von
   Variablen nicht erreichbar.
2. Gerüst erzeugen: `python3 scripts/generate_parameters_manifest.py MEIN-BUNDLE -o MEIN-BUNDLE/parameters.json`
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

### Vorbereitung:

Bearbeite vor Ausführung die folgenden Variablen im Skript:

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

### Ausführung:

```cmd
dakks_upload_sample.bat
```

Das Skript erstellt automatisch ein ZIP-Archiv und lädt es via `curl` zur API deiner calServer-Instanz hoch.

## Repository klonen & Arbeiten mit GitHub Actions

1. **Repository klonen:**

   ```bash
   git clone https://github.com/calhelp/calServer-reports.git
   ```

2. **JRXML-Dateien bearbeiten** – Nutze Jaspersoft Studio oder einen anderen Editor.

3. **Änderungen committen & pushen** – Schicke deine Anpassungen per Pull Request (siehe [Contributing](#contributing--community)).

4. **Automatisiertes Deployment:**
   Der Workflow `.github/workflows/package-reports.yml` erstellt bei jedem Push automatisch ZIP-Archive der Haupt- und Unterberichte und lädt diese – sofern eingerichtet – über die API an deine calServer-Instanz hoch.
   **Regel für Reportpakete ohne Subreports:** Das ZIP enthält immer einen `subreports/`-Ordner. Wenn es keine Unterberichte gibt, wird ein Platzhalter `subreports/.keep` erzeugt, damit der Ordner im Archiv vorhanden bleibt.
   Die dafür notwendigen Zugangsdaten werden sicher als GitHub Secrets verwaltet:

   * `DOMAIN`
   * `HTTP_X_REST_USERNAME`
   * `HTTP_X_REST_PASSWORD`
   * `HTTP_X_REST_API_KEY`

---

## 📦 Download der aktuellen Vorlagenpakete

Die [Downloads-Seite](https://calhelp.github.io/calServer-reports/downloads/) ist die Vorlagenseite für calServer: Berichte sind ein Teil davon, daneben stehen dort Sticker und Etiketten, Prüfpläne, Kategoriebäume, Statusmodelle und Wiki-Vorlagen. Sortiert wird thematisch. calServer V2 ist der Standard und wird nicht eigens gekennzeichnet; die V1-Vorlagen mit eingebettetem SQL stehen gesammelt in der Kategorie **„calServer V1 (Legacy)"** am Ende der Seite.

Alle aktuellen und früheren ZIP-Archive stehen zusätzlich als Release-Pakete zur Verfügung:

- [Latest Downloads (immer aktuelle Artefakte)](https://calhelp.github.io/calServer-reports/downloads/)
- [Alle Berichtspakete als ein ZIP (immer aktuell)](https://calhelp.github.io/calServer-reports/downloads/files/all-reports.zip): alle V2-Standardberichte und -Etiketten (Pakete `*-CALSERVER`) flach in einem Archiv, ohne V1-Vorlagen, Prüfpläne, Wiki-, Kategorie-, Status- und Ticket-Pakete. In calServer V2 unter Administration › Berichte › „Alle Berichtsdateien aktualisieren“ hochladen; zugeordnet wird über den Dateinamen. Gebaut von `scripts/build_report_collection.py` im Workflow `publish-downloads`, dasselbe Archiv hängt als `all-reports.zip` an jedem Release.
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

## Ausblick: calServer V2 und die Zukunft der Reportvorlagen

calServer V2 verwendet ein neues Datenbankschema mit **lesbaren Feldnamen** (`serial_number`, `next_calibration_date`) statt der bisherigen Metrologie-Codes (`I4202`, `C2303`). Für die Reportvorlagen bedeutet das:

- **Die bestehenden Bundles in diesem Repository bleiben der stabile V1-Stand** (eingebettetes SQL über JDBC mit den Codespalten). Sie laufen unverändert auf allen V1-Systemen und werden weiter mit Bugfixes gepflegt.
- **V2-Standardberichte sind die Pakete `<NAME>-CALSERVER`** (seit 2026-12, report-runner ab 2.5.0). Sie lesen denselben berichtsförmigen JSON-Datensatz mit lesbaren API-Feldnamen, den calServer V2 liefert, enthalten kein SQL und sind damit unabhängig vom Datenbank-Backend (MySQL, PostgreSQL, MSSQL). Ein solches Paket ist flach (`main.typ`, `jr.typ`, `parameters.json`, `sample-data.json`, README; Etiketten zusätzlich `codes.typ` und `vendor/tiaoma/` für Barcodes und QR; Tabellenberichte `exports.json`). PDF entsteht getaggt (PDF/UA-1); CSV, CSVMeta und XLSX schreibt calServer selbst aus demselben Datensatz, Zeilen und Spalten stehen in `exports.json` (Format: calServer-Doku „Report-Pakete“, Abschnitt Tabellenformate; `scripts/check_exports.py` prüft jede Datei in der CI gegen `sample-data.json`). Auf der [Downloads-Seite](https://calhelp.github.io/calServer-reports/downloads/) sind sie der Standardfall und thematisch einsortiert (Kalibrier- & Zertifikatsberichte, Geräte & Inventar, Aufträge & Belege, Sticker & Etiketten); das Sammelpaket `all-reports.zip` enthält genau diese Pakete. Die Bausteine in `jr.typ` kennzeichnen mit `el(..., param: "Name")` (oder `band(..., param: ...)`, `param-area(names, body)`) die Stellen, die ein Parameter prägt; die Vorschau im Parameter-Editor macht sie ab report-runner 2.7.0 anklickbar und wählt damit den Parameter aus. Die V1-Vorlagen sammeln sich am Seitenende in der Kategorie **„calServer V1 (Legacy)"**.

  | V2-Bericht | Paket | abgelöst |
  |------------|-------|----------|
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

  Die abgelösten `*-JSON-SAMPLE`-Pakete (JasperReports mit JSON-Datasource) werden nicht weitergeführt und nicht mehr veröffentlicht. Sie bleiben nur als Vergleichsorakel im Repository: jedes `*-CALSERVER`-Paket wird in der CI gegen seine Jasper-Vorlage verglichen ([`engine-compare`](engine-compare/), Workflow `compare-engines`). Gemeinsame Bausteine liegen unter [`engine-compare/`](engine-compare/) und werden per Skript in die Pakete kopiert.
- **Vorlagen als Layout** (seit 2026-12-19): Die Pakete `<NAME>-CALSERVER` werden nach und nach zu Vorlagen als Layout. Der Bericht steht dann als `layout.json` im Format des KI-Berichtseditors von calServer im Paket, `design.typ` setzt ihn; in der Berichtsverwaltung importiert, lässt er sich im Editor mit seinen Parametern anpassen. Alle folgen einem Maßblatt nach DIN 5008 (Briefe Form B mit Anschriftfeld und Falzmarken): [`engine-compare/typst-lib/LAYOUT.md`](engine-compare/typst-lib/LAYOUT.md). Umgestellt sind Geräte-Datenblatt, Kalibrierkontrollblatt, Gerät mit untergeordneten Geräten, Reparaturbericht, Wartungsprotokoll, Lieferschein, Versandschein ohne Auftrag, Leihschein, Auftragsbeleg, Preisliste, die Aufkleber und Etiketten (`STICKER-*`) und der DAkkS-Kalibrierschein; damit sind alle Standardberichte Vorlagen als Layout. `scripts/check_layouts.py` prüft sie in der CI.
- **Systemberichte:** Ein paar Berichte erzeugt calServer V2 von sich aus, ohne dass jemand sie aus einem Menü wählt. Für jeden davon gibt es auf jeder Installation eine feste, nicht löschbare Zeile in der Berichtsverwaltung — den Platzhalter, der auf sein Paket wartet: Leihschein (`LOCATION-CALSERVER`), Preisliste (`PRICE-LIST-CALSERVER`), Auftragsbeleg (`ORDER-CALSERVER`, auch Quelle der E-Rechnung nach ZUGFeRD/EN 16931) und Versandschein (`FREE-DELIVERY-CALSERVER`). Details: [Systemberichte](https://github.com/calhelp/calServer-yii/blob/develop/docs-v2/admin/berichte/systemberichte.md).
- Bestehende Vorlagen bitte **nicht** auf das V2-Schema-SQL umschreiben — die Strategie und der Migrationspfad sind hier dokumentiert: [Evaluierung: JasperReports-Strategie für calServer V2](https://github.com/calhelp/calServer-yii/blob/develop/docs/evaluierung-jasper-reports-v2.md).
- Als Übersetzungshilfe zwischen alten Codes und neuen Feldnamen dient weiterhin der [FIELD-NAMES-Report](FIELD-NAMES/) sowie die Mapping-Referenz in der Strategie-Dokumentation.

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

*Letzte Aktualisierung: 2026-07-15*

```
