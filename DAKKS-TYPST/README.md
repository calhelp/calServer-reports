# DAKKS-TYPST: DAkkS-Kalibrierschein als Typst-Vorlage

Der DAkkS-Kalibrierschein aus `DAKKS-JSON-SAMPLE` (V0.8.2, Standardvariante), neu gesetzt in
[Typst](https://typst.app) für die zweite Engine des report-runners (ab Runner 2.5.0,
ADR `2026-12-08-report-runner-zweite-engine-typst` in calServer-yii).

| Datei | Zweck |
|-------|-------|
| `main.typ` | die Vorlage, rund 380 Zeilen (das JRXML hat 6.800 in vier Dateien) |
| `parameters.json` | Parameter-Katalog, nur die Parameter, die die Vorlage wirklich liest |
| `sample-data.json` | Beispieldatensatz (Vertrag `calibration-certificate`), für den Bau ohne calServer |

## In calServer einsetzen

1. Administration › Berichte: einen Kalibrierbericht anlegen (Grid `calibration`, Format PDF).
2. Das ZIP dieses Ordners hochladen. Der Dialog **Report-Paket** zeigt unter **Vorlagen-Engine**
   „Typst“.
3. Auf einer Kalibrierung den Bericht öffnen. Mit dem Recht `report_management_admin` gibt es
   neben der Vorschau **Parameter anpassen**: die Werte aus dem Katalog, Vorschau live.

Der Bericht erzeugt nur PDF (PDF/UA-1, getaggt) und liest immer den JSON-Datensatz, kein SQL.

## Parameter

Werte kommen in dieser Reihenfolge, das Spätere gewinnt: Vorgabe aus `parameters.json`,
`/_runner/params.json` (Berichtsvariablen, Werte am Dokument), einzelne `--input Name=Wert`.

Angebunden: Kalibrierzeichen (`ShowCalibrationMark` Y/V/N, `MarkNumber2`, Folgeseiten,
kompakter Kopf), Seitenzählung (Position samt „keine“, zweisprachig, mit Gesamtzahl, Versatz),
alle `ShowGroup1*`-Abschnitte, die drei `*_override`, die Textbausteine (`Cert_description`,
`Asset_description`, `Results_description`, `Uncertainty_description`,
`Conformity_description_1`, `Additional_information`, `Calibration_procedure_1`,
`Calibration_document`, `Measurements_description`), `Results_end_note`, `sign_names`,
`ReportVersion`. Textbausteine dürfen HTML tragen wie bei Jasper; die Vorlage setzt Absatz,
Zeilenumbruch, fett, kursiv, unterstrichen und Listenpunkte um.

Noch nicht: Messwertvarianten (`MeasurementDetails`), englische Fassung, Briefpapier,
Stempelplätze für Freigabe-Unterschriften, Konformitätslegende aus
`Conformity_description_2`/`_3`.

## Lokal bauen

```sh
typst compile --font-path <ordner mit DejaVu Sans> --ignore-system-fonts --pdf-standard ua-1 main.typ
```

Ohne `--input data=…` nimmt die Vorlage `sample-data.json`. Einen Parameter setzt man mit
`--input ShowCalibrationMark=N`.
