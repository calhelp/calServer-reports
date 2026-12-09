// Kalibrierkontrollblatt als Vorlage (KALIBRIERKONTROLLBLATT-CALSERVER).
// Nachbau von KALIBRIERKONTROLLBLATT-JSON-SAMPLE, Vertrag
// "inventory-datasheet" v1.1: Stammdaten des Prüfmittels, Kunde und die
// Kalibrierhistorie (Unterbericht calibration-history.jrxml).

#import "jr.typ": *

#let s(path) = get(path)
#let footer-band(n) = band(36pt, (
  hline(0pt, 0pt, 561pt),
  el(0pt, 4pt, 400pt, 12pt, [Kalibrierkontrollblatt · calServer V2], size: 7pt),
  el(420pt, 4pt, 110pt, 12pt, "Seite " + str(n) + " von ", size: 7pt, ha: right),
  el(530pt, 4pt, 31pt, 12pt, page-total(), size: 7pt),
  el(0pt, 18pt, 561pt, 12pt, param("Company_footer"), size: 7pt, param: "Company_footer"),
))

#show: jr-page.with(left: 17pt, right: 17pt, top: 12pt, bottom: 12pt,
  footer: (36pt, footer-band),
  title: "Kalibrierkontrollblatt " + s("device.asset_number"))

#let label(x, y, w, t) = el(x, y, w, 13pt, t, size: 8pt, weight: "bold")
#let value(x, y, w, t) = el(x, y, w, 13pt, t, size: 9pt)
#let section(y, t) = el(0pt, y, 561pt, 14pt, t, size: 10pt, weight: "bold")
#let row(y, l1, v1, l2, v2) = (label(0pt, y, 130pt, l1), value(130pt, y, 150pt, v1),
  label(290pt, y, 120pt, l2), value(410pt, y, 151pt, v2))

// title-Band
#band(214pt, (
  el(0pt, 0pt, 561pt, 22pt, [Kalibrierkontrollblatt], size: 15pt, weight: "bold", ha: center),
  el(0pt, 24pt, 561pt, 14pt, s("device.asset_number") + "  ·  " + s("device.description"), size: 10pt, ha: center),
  hline(0pt, 44pt, 561pt),
  section(52pt, [Prüfmittel]),
  ..row(70pt, [Inventar-Nr.], s("device.asset_number"), [Serien-Nr.], s("device.serial_number")),
  ..row(86pt, [Hersteller / Typ], s("device.manufacturer") + " " + s("device.model"),
    [Typ / Genauigkeit], s("device.type_code") + "  Kl. " + s("device.accuracy_class")),
  ..row(102pt, [Kostenstelle], s("device.cost_center"),
    [Kalibrierintervall (Mon.)], s("device.calibration_interval")),
  ..row(118pt, [Standort (Gebäude/Raum)], s("device.active_location.location_1")
    + (if present(s("device.active_location.location_2")) { " / " + s("device.active_location.location_2") } else { "" }),
    [Objekt / Ebene], s("device.active_location.location_3")),
  ..row(134pt, [Letzte Kalibrierung], s("device.last_calibration_date"),
    [Nächste Kalibrierung], s("device.next_calibration_date")),
  hline(0pt, 156pt, 561pt),
  section(164pt, [Kunde]),
  ..row(182pt, [Kunden-Nr.], s("customer.customer_number"), [Kunde / Ort],
    s("customer.name") + (if present(s("customer.city")) { ", " + s("customer.city") } else { "" })),
))

// detail-Band mit dem Unterbericht Kalibrierhistorie (columnHeader 16, detail 14)
#band(20pt, (section(4pt, [Kalibrierhistorie]),))
#let cols = ((0pt, 120pt, "calibration_date"), (120pt, 120pt, "next_calibration_date"),
  (240pt, 200pt, "certificate_number"), (440pt, 121pt, "technician"))
#rows-with-header(band(16pt, (
  el(0pt, 0pt, 120pt, 15pt, [Kalibrierdatum], size: 8pt, weight: "bold"),
  el(120pt, 0pt, 120pt, 15pt, [Nächste Fälligkeit], size: 8pt, weight: "bold"),
  el(240pt, 0pt, 200pt, 15pt, [Zertifikat-Nr.], size: 8pt, weight: "bold"),
  el(440pt, 0pt, 121pt, 15pt, [Bearbeiter], size: 8pt, weight: "bold"),
  hline(0pt, 15pt, 561pt),
)), get("calibrations", fallback: ()).map(c =>
  band(14pt, cols.map(((x, w, key)) => el(x, 0pt, w, 13pt, get(key, from: c), size: 8pt)))))
