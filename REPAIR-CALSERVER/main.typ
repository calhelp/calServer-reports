// Reparaturbericht als Vorlage (calServer-reports REPAIR-CALSERVER).
// Nachbau von REPAIR-JSON-SAMPLE, Vertrag "repair-report" v1.0, für die
// zweite Engine des report-runners. Bänder und Feldlagen wie im JRXML.

#import "jr.typ": *

#let s(path) = get(path)
#let footer-band(n) = band(36pt, (
  hline(0pt, 0pt, 561pt),
  el(0pt, 4pt, 400pt, 12pt, [Reparaturbericht · calServer V2], size: 7pt),
  el(420pt, 4pt, 110pt, 12pt, "Seite " + str(n) + " von ", size: 7pt, ha: right),
  el(530pt, 4pt, 31pt, 12pt, page-total(), size: 7pt),
  el(0pt, 18pt, 561pt, 12pt, param("Company_footer"), size: 7pt, param: "Company_footer"),
))

#show: jr-page.with(left: 17pt, right: 17pt, top: 12pt, bottom: 12pt,
  footer: (36pt, footer-band),
  title: "Reparaturbericht " + s("device.asset_number"))

#let label(x, y, w, t) = el(x, y, w, 13pt, t, size: 8pt, weight: "bold")
#let value(x, y, w, t) = el(x, y, w, 13pt, t, size: 9pt)

// title-Band
#band(170pt, (
  el(0pt, 0pt, 561pt, 22pt, [Reparaturbericht], size: 15pt, weight: "bold", ha: center),
  el(0pt, 24pt, 561pt, 14pt, s("device.asset_number") + "  ·  " + s("device.description"), size: 10pt, ha: center),
  hline(0pt, 44pt, 561pt),
  el(0pt, 52pt, 561pt, 14pt, [Prüfmittel], size: 10pt, weight: "bold"),
  label(0pt, 70pt, 130pt, [Inventar-Nr.]),
  value(130pt, 70pt, 150pt, s("device.asset_number")),
  label(290pt, 70pt, 120pt, [Serien-Nr.]),
  value(410pt, 70pt, 151pt, s("device.serial_number")),
  label(0pt, 86pt, 130pt, [Hersteller / Typ]),
  value(130pt, 86pt, 150pt, s("device.manufacturer") + " " + s("device.model")),
  label(290pt, 86pt, 120pt, [Nächste Kalibrierung]),
  value(410pt, 86pt, 151pt, s("device.next_calibration_date")),
  label(0pt, 102pt, 130pt, [Kunde]),
  value(130pt, 102pt, 431pt, s("customer.name")
    + (if present(s("customer.customer_number")) { "  (" + s("customer.customer_number") + ")" } else { "" })
    + (if present(s("customer.city")) { ", " + s("customer.city") } else { "" })),
  hline(0pt, 124pt, 561pt),
  label(0pt, 132pt, 130pt, [Reparaturdatum]),
  value(130pt, 132pt, 150pt, s("repair.repair_date")
    + (if present(s("repair.repair_time")) { " " + s("repair.repair_time") } else { "" })),
  label(290pt, 132pt, 120pt, [Status]),
  value(410pt, 132pt, 151pt, s("repair.status")),
))

// detail-Band
#band(180pt, split: true, (
  el(0pt, 0pt, 561pt, 14pt, [Fehlerbeschreibung], size: 10pt, weight: "bold"),
  el(0pt, 18pt, 561pt, 14pt, s("repair.description"), stretch: true),
  el(0pt, 48pt, 561pt, 14pt, [Reparaturaktion], size: 10pt, weight: "bold", float: true),
  el(0pt, 66pt, 561pt, 14pt, s("repair.notes"), stretch: true, float: true),
  hline(0pt, 130pt, 220pt, float: true),
  el(0pt, 132pt, 220pt, 12pt, [Datum, Unterschrift Techniker], size: 7pt, float: true),
  hline(341pt, 130pt, 220pt, float: true),
  el(341pt, 132pt, 220pt, 12pt, [Datum, Unterschrift Freigabe], size: 7pt, float: true),
))
