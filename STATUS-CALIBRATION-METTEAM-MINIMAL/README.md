# Kalibrierstatus mit MET/TEAM-Abgleich (minimal)

Das kleinste Statusmodell, das alle vier MET/TEAM-Stufen eines CallSheets
abbildet: `Received`, `In Work`, `Complete` und `Closed`. Die ausführliche
Fassung mit Freigabestufe und „Storniert“ liegt daneben in
`STATUS-CALIBRATION-METTEAM`.

## Der Ablauf

| Reihenfolge | Status in calServer | MET/TEAM-Status | Rückgabe | Pflichtfelder in diesem Status |
|-------------|---------------------|-----------------|----------|--------------------------------|
| 10 | Eingegangen | `Received` | — | — |
| 20 | In Arbeit | `In Work` | — | — |
| 30 | Messung abgeschlossen | `Complete` | — | Kalibrierdatum, Techniker |
| 50 | Abgeschlossen | `Closed` | ja | **Prüfentscheid**, Kalibrierdatum, Kalibrierscheinnummer |

Dazu die Zeitvariable **Durchlaufzeit Kalibrierung** von „Eingegangen“ bis
„Abgeschlossen“ (Format `d:h:m`).

## Wie die Stufen wirken

- **Received, In Work, Complete** schreibt calServer bei jedem Statuswechsel
  ins verknüpfte CallSheet. Umgekehrt übernimmt calServer einen Wechsel, den
  jemand in MET/TEAM macht: Die Kalibrierung bekommt den Status mit diesem
  Wert.
- **„Abgeschlossen“** trägt den Haken **METTEAM Rückgabe**. Der Wechsel dorthin
  schließt das CallSheet über `spl_CallSheets_CLOSE`, mit „Returned by“ und
  Rückgabedatum, und sperrt es in MET/TEAM. Das `Closed` in der Spalte
  MET/TEAM-Status ist nur Beschriftung: Am Rückgabe-Status wertet calServer
  die Zuordnung nicht aus.
- Es darf nur **einen** aktiven Rückgabe-Status geben. Ist schon ein anderer
  aktiv (etwa der mitgelieferte „METTEAM Rückgabe“), setzt der Import den
  Haken nicht und nennt den Grund im Bericht.

Fehlt bei der Rückgabe ein Pflichtwert in MET/TEAM, bleibt das CallSheet offen
und calServer meldet den Grund an der Kalibrierung.

Neue CallSheets, die in MET/TEAM angelegt werden, holt der Abgleich erst im
Status der `IN_condition` (ab Werk `Complete, Closed`). Von calServer eröffnete
oder schon verknüpfte CallSheets verfolgt er bei jedem Wechsel.

## Import

**Administration → Statusverwaltung**, Schaltfläche **Paket** (Berechtigung
`status_import`). Wiedererkannt wird ein Status über Bereich und Titel;
Feldfunktionen, MET/TEAM-Status und Rückgabe-Haken werden in beiden Modi
geschrieben.

Der Rückgabe-Haken im Paket (`metteam_return`) braucht calServer ab
calServer-yii#4763; ältere Versionen übergehen ihn, dann den Haken an
„Abgeschlossen“ von Hand setzen.

## Anpassen

```bash
python3 scripts/build_config_manifest.py --write STATUS-CALIBRATION-METTEAM-MINIMAL
python3 scripts/build_config_manifest.py --check
```
