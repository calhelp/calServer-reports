# MAINTENANCE-JSON-SAMPLE — Wartungsprotokoll (V2 / APEX)

Wartungsprotokoll als **V2-Bundle** im Sinne von
[ADR-009](https://github.com/calhelp/calServer-yii/blob/develop/docs-v2/entwicklung/adr/009-report-data-contract-statt-sql-templates.md):
gefüllt aus dem Report-Data-Contract `repair-report` (JSON), ab **v1.1** mit
dem Block `maintenance`.

Eine Wartung ist in calServer eine Reparaturzeile mit Wartungsplan
(ADR 2026-12-08 „Wartung mit Prüfplan läuft als gespeicherter Probelauf“).
Darum gibt es keinen eigenen Contract: Das Protokoll liest denselben
Datensatz wie der Reparaturbericht (`REPAIR-JSON-SAMPLE`) und druckt dazu
Wartungsplan, Wartungslauf und jeden abgearbeiteten Prüfpunkt.

## Aufbau

| Datei | Zweck |
|-------|-------|
| `main_reports/maintenance-json-sample.jrxml` | Hauptbericht: Prüfmittel-Grid (Inventar-/Serien-Nr., Hersteller/Typ, nächste Kalibrierung, Kunde), Abschnitt Wartung (Wartungsplan, Prüfplan mit Version, Intervall, nächste Fälligkeit, Wartungsdatum, Status, durchgeführt von, abgeschlossen am), Ergebniskasten mit Zusammenfassung, Prüfpunkte als Subreport, Anlass (`repair.description`), durchgeführte Arbeiten (`repair.notes`), Signaturzeilen, Seiten-Footer |
| `subreports/points.jrxml` | Prüfpunkte aus `maintenance.run.points`, gruppiert nach Abschnitt: Nummer, Prüfpunkt, erfasster Wert, Urteil je Punkt, Bemerkung. Spaltenköpfe wiederholen sich auf jeder Folgeseite |
| `main_reports/sample-data.json` | Beispiel-Datensatz (Contract `repair-report` **v1.1**): Jahreswartung eines Klimaprüfschranks, ein Punkt nicht in Ordnung, Ergebnis „Bedingt einsatzbereit“ |
| `main_reports/maintenance-json-sample_adapter.xml` | Mitgelieferter Jaspersoft-Studio-**JSON-Data-Adapter** auf `sample-data.json` |
| `parameters.json` | Parameter-Manifest (`Company_footer`) |

## Ergebnis und Urteile

- **Ergebnis** im Kasten ist die Entscheidung beim Abschluss des Laufs
  (`run.result_label`: Bestanden, Bedingt einsatzbereit, Nicht einsatzbereit).
  Fehlt sie, steht das gerechnete Gesamturteil der Punkte
  (`run.verdict_label`), bei einem offenen Lauf mit dem Zusatz
  „Lauf nicht abgeschlossen“. Ohne Lauf steht dort „Kein Wartungslauf erfasst“.
- **Urteil je Punkt** (`points[].status_label`): in Ordnung, nicht in Ordnung,
  bedingt, erfasst (Wert ohne Grenze), offen. „Nicht in Ordnung“ ist rot und
  fett, „bedingt“ ocker, „offen“ grau kursiv; der Text steht immer dabei,
  die Farbe trägt nie allein.
- Ein Bericht für eine Reparatur ohne Wartungsplan (`maintenance` = `{}`)
  rendert trotzdem: Die Wartungsfelder bleiben leer, unter „Prüfpunkte“ steht
  ein Hinweis statt der Tabelle.

## Datenanbindung

- **Kein** `<queryString>`, **keine** `REPORT_CONNECTION`.
- Der Runner füllt den Hauptbericht mit einer `JsonDataSource`; der Bericht
  ist genau ein Datensatz (Wurzelobjekt). Die Prüfpunkte kommen über
  `subDataSource("maintenance.run.points")`, der Subreport über
  `$P{Reportpath} + "/subreports/points.jasper"`.
- Den Datensatz erzeugt das calServer-V2-Backend (`RepairReportDataBuilder`).

Aktivierung in calServer: dem Report-Setting (grid_name `repair`, Ordner
`repairs`) eine Report-Variable `data_contract = repair-report` zuweisen
(Details siehe V2-Doku „V2-Berichte mit JSON-Datenquelle“). Am
abgeschlossenen Wartungslauf bietet calServer den Bericht direkt an
(„Bericht“, „In Dokumente ablegen“, „Unterschreiben“, sofern der Bericht
Unterschriftsplätze hat).

## Contract `repair-report` (v1.1)

| Block | Felder |
|-------|--------|
| `meta` | `contract`, `schema_version`, `generated_at`, `locale` |
| `repair` | `description`, `notes`, `repair_date`, `repair_time`, `status_code`, `status`, `custom_fields{}` |
| `device` | `asset_number`, `serial_number`, `description`, `manufacturer`, `model`, `type_code`, `next_calibration_date`, `custom_fields{}` |
| `customer` | `name`, `customer_number`, `street`, `zip`, `city`, `custom_fields{}` |
| `maintenance.plan` | `procedure`, `interval`, `interval_count`, `interval_unit`, `last_done_on`, `next_due_on`, `notes` |
| `maintenance.run` | `checklist`, `checklist_version`, `status` (`open`/`completed`), `started_by`, `started_at`, `completed_by`, `completed_at`, `verdict`, `verdict_label`, `result`, `result_label`, `summary{total, passed, failed, conditional, recorded, open}`, `points[]` |
| `maintenance.run.points[]` | `number`, `section`, `description`, `kind`, `captured`, `value`, `status`, `status_label`, `remark` |

`maintenance` ist `{}`, wenn die Reparatur keinen Wartungsplan hat;
`maintenance.run` ist `{}`, solange zur Wartung kein Lauf gestartet wurde.

> **Status:** Referenz-/Beispielvorlage. JasperReports **6.20.6** bleibt
> verbindlich (siehe `robots.md`).

## Parameter-Katalog (`parameters.json`)

| Parameter | Rolle | Wirkung |
|-----------|-------|---------|
| `Company_footer` | variable (type) | Optionale Fußzeile am unteren Rand jeder Seite. Leerer Default → keine zusätzliche Zeile; nur wenn gesetzt (Berichtsvariable `company_footer`), erscheint sie. |
