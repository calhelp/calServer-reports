# Kalibrierstatus mit MET/TEAM-Abgleich (minimal)

Das kleinste Statusmodell, mit dem calServer den Arbeitsstatus in MET/TEAM
führt. Die ausführliche Fassung mit Eingang, Messung und Freigabestufe liegt
daneben in `STATUS-CALIBRATION-METTEAM`.

## Der Ablauf

| Reihenfolge | Status in calServer | MET/TEAM-Status | Pflichtfelder in diesem Status |
|-------------|---------------------|-----------------|--------------------------------|
| 10 | In Arbeit | `In Work` | — |
| 20 | Abgeschlossen | `Complete` | **Prüfentscheid**, Kalibrierdatum, Kalibrierscheinnummer |
| — | METTEAM Rückgabe (mitgeliefert) | `Closed` | Kalibrierscheinnummer, Folgetermin |

Dazu die Zeitvariable **Durchlaufzeit Kalibrierung** von „In Arbeit" bis
„Abgeschlossen" (Format `d:h:m`).

## Warum nicht weniger

- **„In Arbeit"** ist der Startstatus. Ein neues CallSheet bekommt damit
  sofort einen Status; ohne ihn bliebe es bis zum Abschluss leer.
- **„Abgeschlossen"** ist der Punkt, an dem calServer die Pflichtfelder
  prüft. `Complete` ist zugleich ein Status, den der Abruf aus MET/TEAM ab
  Werk holt (`IN_condition`).
- **„METTEAM Rückgabe"** setzt `Closed` über `spl_CallSheets_CLOSE`, samt
  „Returned by" und Rückgabedatum. Der Status ist in calServer mitgeliefert,
  aber ab Werk deaktiviert; unter **Administration → Statusverwaltung**
  freischalten.

Kein „Storniert": Ein zurückgezogener Auftrag wird gelöscht. Wer Eingang oder
Vier-Augen-Prüfung in der Liste sehen will, nimmt die ausführliche Fassung.

## Import

**Administration → Statusverwaltung**, Schaltfläche **Paket** (Berechtigung
`status_import`). Wiedererkannt wird ein Status über Bereich und Titel;
Feldfunktionen und MET/TEAM-Status werden in beiden Modi geschrieben.

Die Zuordnung zum MET/TEAM-Status braucht calServer ab der Version mit der
Spalte „MET/TEAM-Status" in der Statusverwaltung. Ältere Versionen
importieren Status und Feldfunktionen und übergehen sie.

## Anpassen

```bash
python3 scripts/build_config_manifest.py --write STATUS-CALIBRATION-METTEAM-MINIMAL
python3 scripts/build_config_manifest.py --check
```
