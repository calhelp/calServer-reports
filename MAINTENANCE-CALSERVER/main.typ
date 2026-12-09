// Wartungsprotokoll als Vorlage (MAINTENANCE-CALSERVER).
// Nachbau von MAINTENANCE-JSON-SAMPLE, Vertrag "repair-report" v1.1 mit Block
// "maintenance": Prüfmittel, Wartungsplan, Ergebnis des Wartungslaufs (farbig,
// nie nur Farbe), Prüfpunkte je Abschnitt (Unterbericht points.jrxml),
// Anlass, Arbeiten und Unterschriften.

#import "jr.typ": *

#let s(path) = get(path)
#let n(path, from: d) = get(path, from: from, fallback: none)
#let dmy(v) = (if v == none or v.len() < 10 { if v == none { "" } else { v } }
  else { v.slice(8, 10) + "." + v.slice(5, 7) + "." + v.slice(0, 4) })

#let footer-band(p) = band(36pt, (
  hline(0pt, 0pt, 561pt),
  el(0pt, 4pt, 400pt, 12pt, [Wartungsprotokoll · calServer V2], size: 7pt),
  el(420pt, 4pt, 110pt, 12pt, "Seite " + str(p) + " von ", size: 7pt, ha: right),
  el(530pt, 4pt, 31pt, 12pt, h(0.318em) + page-total(), size: 7pt),
  el(0pt, 18pt, 561pt, 12pt, param("Company_footer"), size: 7pt, param: "Company_footer"),
))

#show: jr-page.with(left: 17pt, right: 17pt, top: 12pt, bottom: 12pt,
  footer: (36pt, footer-band), title: "Wartungsprotokoll " + s("device.asset_number"))

#let label(x, y, w, t) = el(x, y, w, 13pt, t, size: 8pt, weight: "bold")
#let value(x, y, w, t) = el(x, y, w, 13pt, t, size: 9pt)
#let section(y, t, float: false) = el(0pt, y, 561pt, 14pt, t, size: 10pt, weight: "bold", float: float)
#let row(y, l1, v1, l2, v2) = (label(0pt, y, 130pt, l1), value(130pt, y, 150pt, v1),
  label(290pt, y, 120pt, l2), value(410pt, y, 151pt, v2))

#let run = "maintenance.run."
#let status = n(run + "status")
#let open-run = status != none and status != "completed"
#let result = n(run + "result")
#let verdict = n(run + "verdict")
#let result-color = (if result == "failed" or (result == none and verdict == "Fail") { rgb("#B00020") }
  else if result == "conditional" or (result == none and verdict == "Conditional") { rgb("#8A5A00") }
  else if result == "passed" or (result == none and verdict == "Pass") { rgb("#1E6B34") } else { black })
#let result-text = (if n(run + "result_label") != none { n(run + "result_label") }
  else if n(run + "verdict_label") != none { n(run + "verdict_label") + (if open-run { " (Lauf nicht abgeschlossen)" } else { "" }) }
  else { "Kein Wartungslauf erfasst" })
#let total = n(run + "summary.total")
#let cnt(k) = n(run + "summary." + k)
#let more(k, word) = if cnt(k) != none and int(cnt(k)) > 0 { ", " + cnt(k) + " " + word } else { "" }
#let summary = if total == none { "" } else {
  (total + (if int(total) == 1 { " Prüfpunkt: " } else { " Prüfpunkte: " }) + s(run + "summary.passed")
    + " in Ordnung, " + s(run + "summary.failed") + " nicht in Ordnung"
    + more("conditional", "bedingt") + more("recorded", "erfasst") + more("open", "offen"))
}
#let completed = n(run + "completed_at")
#let rtime = n("repair.repair_time")

// title-Band (298)
#band(298pt, (
  el(0pt, 0pt, 561pt, 22pt, [Wartungsprotokoll], size: 15pt, weight: "bold", ha: center),
  el(0pt, 24pt, 561pt, 14pt, s("device.asset_number") + "  ·  " + s("device.description"), size: 10pt, ha: center),
  hline(0pt, 44pt, 561pt),
  section(52pt, [Prüfmittel]),
  ..row(70pt, [Inventar-Nr.], s("device.asset_number"), [Serien-Nr.], s("device.serial_number")),
  ..row(86pt, [Hersteller / Typ], (s("device.manufacturer") + " " + s("device.model")).trim(),
    [Nächste Kalibrierung], dmy(n("device.next_calibration_date"))),
  label(0pt, 102pt, 130pt, [Kunde]),
  value(130pt, 102pt, 431pt, s("customer.name")
    + (if s("customer.customer_number") == "" { "" } else { "  (" + s("customer.customer_number") + ")" })
    + (if s("customer.city") == "" { "" } else { ", " + s("customer.city") })),
  hline(0pt, 124pt, 561pt),
  section(132pt, [Wartung]),
  label(0pt, 150pt, 130pt, [Wartungsplan]), value(130pt, 150pt, 431pt, s("maintenance.plan.procedure")),
  label(0pt, 166pt, 130pt, [Prüfplan]),
  value(130pt, 166pt, 431pt, s(run + "checklist")
    + (if s(run + "checklist_version") == "" { "" } else { "  (Version " + s(run + "checklist_version") + ")" })),
  ..row(182pt, [Intervall], s("maintenance.plan.interval"), [Nächste Fälligkeit], dmy(n("maintenance.plan.next_due_on"))),
  ..row(198pt, [Wartungsdatum], dmy(n("repair.repair_date"))
    + (if rtime == none or rtime.len() < 5 { "" } else { " " + rtime.slice(0, 5) }), [Status], s("repair.status")),
  ..row(214pt, [Durchgeführt von], s(run + "completed_by"), [Abgeschlossen am],
    if completed == none or completed.len() < 16 { if open-run { "Lauf noch offen" } else { "" } }
    else { dmy(completed) + " " + completed.slice(11, 16) }),
  el(0pt, 240pt, 561pt, 48pt, none, kind: "rect", stroke: 0.75pt),
  el(8pt, 248pt, 120pt, 16pt, [Ergebnis], size: 8pt, weight: "bold", va: horizon),
  el(130pt, 246pt, 423pt, 20pt, result-text, size: 12pt, weight: "bold", fill: result-color, va: horizon),
  value(130pt, 268pt, 423pt, summary),
))

// detail-Band (200): Prüfpunkte (Unterbericht), Anlass, Arbeiten, Unterschriften.
#let points = get(run + "points", fallback: ())
#let no-points = total == none or int(total) == 0
#band(34pt, (
  section(0pt, [Prüfpunkte]),
  if no-points { el(0pt, 18pt, 561pt, 14pt, [Zu dieser Wartung wurde kein Prüfplan abgearbeitet.], float: true) }
  else { gap(0pt, 18pt, 561pt, 14pt, float: true) },
))
#let small(x, w, t, ..a) = el(x, 1pt, w, 13pt, t, size: 8pt, ..a)
#let status-style(st) = (if st == "failed" { (fill: rgb("#B00020"), weight: "bold") }
  else if st == "conditional" { (fill: rgb("#8A5A00"), weight: "bold") }
  else if st == "open" { (fill: rgb("#5F5F5F"), style: "italic") } else { (:) })
#let point-row(p) = band(17pt, (
  small(0pt, 36pt, get("number", from: p)),
  small(36pt, 201pt, get("description", from: p), stretch: true),
  small(241pt, 86pt, get("value", from: p), stretch: true),
  small(331pt, 80pt, get("status_label", from: p), ..status-style(get("status", from: p))),
  small(411pt, 150pt, get("remark", from: p), stretch: true),
  hline(0pt, 16pt, 561pt, float: true, stroke: (paint: rgb("#CCCCCC"), thickness: 0.5pt)),
))
// Abschnittskopf; minHeightToStartNewPage="40": unter 40 pt Rest beginnt der
// Abschnitt auf der nächsten Seite.
#let section-head(t) = {
  block(height: 40pt, width: 100%, breakable: false, above: 0pt, below: 0pt)
  v(-40pt)
  band(18pt, (el(0pt, 2pt, 561pt, 14pt, t, size: 8pt, weight: "bold", va: horizon, kind: "box"),))
}
#if points.len() > 0 {
  reserve-here(14pt)
  let rows = ()
  let last = none
  for (i, p) in points.enumerate() {
    let sec = n("section", from: p)
    if i == 0 or sec != last { rows.push(section-head(box(width: 561pt, height: 14pt, fill: rgb("#EEEEEE"),
      align(horizon, jr(8pt, if sec == none { "" } else { sec }, weight: "bold"))))) }
    last = sec
    rows.push(point-row(p))
  }
  rows-with-header(band(16pt, (
    el(0pt, 0pt, 36pt, 13pt, [Nr.], size: 8pt, weight: "bold"),
    el(36pt, 0pt, 205pt, 13pt, [Prüfpunkt], size: 8pt, weight: "bold"),
    el(241pt, 0pt, 90pt, 13pt, [Wert], size: 8pt, weight: "bold"),
    el(331pt, 0pt, 80pt, 13pt, [Urteil], size: 8pt, weight: "bold"),
    el(411pt, 0pt, 150pt, 13pt, [Bemerkung], size: 8pt, weight: "bold"),
    hline(0pt, 14pt, 561pt),
  )), rows)
}
// Rest des detail-Bands (splitType="Stretch"): reißt der Unterbericht über
// die Seite, teilt Jasper den Rest; Textfelder brechen zeilenweise um.
#band(32pt, (section(14pt, [Anlass]),))
#flow-text(el(0pt, 0pt, 561pt, 14pt, s("repair.description"), stretch: true))
#band(28pt, (section(10pt, [Durchgeführte Arbeiten und Bemerkungen]),))
#flow-text(el(0pt, 0pt, 561pt, 14pt, s("repair.notes"), stretch: true))
#band(64pt, (
  hline(0pt, 44pt, 220pt),
  el(0pt, 46pt, 220pt, 12pt, [Datum, Unterschrift Techniker], size: 7pt),
  hline(341pt, 44pt, 220pt),
  el(341pt, 46pt, 220pt, 12pt, [Datum, Unterschrift Freigabe], size: 7pt),
))
