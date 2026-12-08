# Kalibrierstatus mit MET/TEAM-Abgleich

Startvorlage für Labore, deren calServer mit MET/TEAM abgleicht und dabei
führt. Dieselben Status und Feldfunktionen wie die DAkkS-Vorlage
(`STATUS-CALIBRATION-DAKKS`), dazu je Status der MET/TEAM-Status, den das
verknüpfte CallSheet bekommt (`CallSheets.cCallSheetStatus`). Die Fassung
mit nur vier Status liegt in `STATUS-CALIBRATION-METTEAM-MINIMAL`.

## Der Ablauf

| Reihenfolge | Status in calServer | MET/TEAM-Status | Pflichtfelder in diesem Status |
|-------------|---------------------|-----------------|--------------------------------|
| 10 | Eingegangen | `Received` | — |
| 20 | In Arbeit | `In Work` | — |
| 30 | Messung abgeschlossen | `In Work` | Kalibrierdatum, Techniker |
| 40 | Freigabe ausstehend | `Complete` | — |
| 50 | Abgeschlossen (METTEAM Rückgabe) | `Closed` | **Prüfentscheid**, Kalibrierdatum, Kalibrierscheinnummer |
| 60 | Storniert | unverändert | Bemerkung |

Dazu die Zeitvariable **Durchlaufzeit Kalibrierung** von „Eingegangen" bis
„Abgeschlossen" (Format `d:h:m`).

## Wie der Status nach MET/TEAM kommt

- **Beim Anlegen** bekommt ein neues CallSheet den MET/TEAM-Status, der zum
  aktuellen Status der Kalibrierung gehört. Ohne Zuordnung bliebe es ohne
  Status, und der Abruf aus MET/TEAM übersieht es.
- **Bei jedem Statuswechsel** schreibt calServer den zugeordneten Wert. Ein
  geschlossenes CallSheet bleibt unberührt.
- **`Closed`** setzt nur der Rückgabe-Status. In dieser Vorlage ist das
  „Abgeschlossen“ (Haken **METTEAM Rückgabe**, `metteam_return`): der Wechsel
  dorthin schließt das CallSheet über `spl_CallSheets_CLOSE`, mit „Returned
  by“ und Rückgabedatum. Es darf nur einen aktiven Rückgabe-Status geben; ist
  schon ein anderer aktiv, setzt der Import den Haken nicht und nennt den
  Grund.
- **Leer** heißt: calServer lässt den MET/TEAM-Status unverändert
  („Storniert").

Die Werte `Received`, `In Work`, `Complete` und `Closed` sind die
Schreibweise, die MET/TEAM selbst verwendet. Wer andere führt, prüft vorher:

```sql
SELECT cCallSheetStatus, COUNT(*) AS n FROM CallSheets GROUP BY cCallSheetStatus ORDER BY n DESC
```

**Abruf aus MET/TEAM:** Neue CallSheets holt der Abgleich ab Werk erst im
Status `Complete` oder `Closed` (Einstellung `IN_condition`). Verknüpfte
CallSheets verfolgt er bei jedem Wechsel: Ändert jemand den Status in
MET/TEAM, bekommt die Kalibrierung den ersten Status mit diesem Wert.

## Import

**Administration → Statusverwaltung**, Schaltfläche **Paket** (Berechtigung
`status_import`). Wiedererkannt wird ein Status über Bereich und Titel; ein
zweiter Import legt keine Zwillinge an. Feldfunktionen und MET/TEAM-Status
werden in beiden Modi geschrieben, auch für Status, die es schon gibt.

Braucht calServer ab der Version, die die Spalte „MET/TEAM-Status" in der
Statusverwaltung zeigt. Ältere Versionen importieren die Status und
Feldfunktionen und übergehen die Zuordnung.

Heißen die eigenen Status anders, die Titel in `statuses.json` anpassen oder
den MET/TEAM-Status nach dem Import in der Statusverwaltung je Status
eintragen.

## Anpassen

`statuses.json` lässt sich direkt bearbeiten und ohne Archiv hochladen. Nach
Änderungen am Bundle das Manifest neu schreiben:

```bash
python3 scripts/build_config_manifest.py --write STATUS-CALIBRATION-METTEAM
python3 scripts/build_config_manifest.py --check
```

## Grenzen

- **Keine Folgeaktionen im Paket**, wie bei der DAkkS-Vorlage.
- **Nur Kalibrierstatus.** Geräte (Assets) führen in MET/TEAM keinen
  Arbeitsstatus, den calServer setzt.
- **Einsprachig (deutsch).**
