// Geräte-Datenblatt als Typst-Vorlage (INVENTORY-CALSERVER).
// Nachbau von INVENTORY-JSON-SAMPLE, Vertrag "inventory-datasheet" v1.0:
// Stammdaten des Geräts, ein Zusatzfeld (custom_fields.customer_tag), Kunde
// und die Kalibrierhistorie (Unterbericht calibrations.jrxml).

#import "jr.typ": *

#let s(path) = get(path)

#show: jr-page.with(left: 30pt, right: 30pt, top: 30pt, bottom: 30pt,
  title: "Geräte-Datenblatt " + s("device.asset_number"))

#let label(x, y, w, t) = el(x, y, w, 14pt, t, size: 9pt, weight: "bold")
#let value(x, y, w, t) = el(x, y, w, 14pt, t, size: 9pt)

// title-Band
#band(50pt, (
  el(0pt, 0pt, 535pt, 24pt, [Geräte-Datenblatt], size: 16pt, weight: "bold"),
  el(0pt, 28pt, 535pt, 14pt, s("device.asset_number") + "  ·  " + s("device.description"), size: 10pt),
))

// detail-Band (180): Stammdaten, Kunde, dann der Unterbericht
#band(150pt, (
  label(0pt, 0pt, 120pt, [Inventar-Nr.]), value(120pt, 0pt, 160pt, s("device.asset_number")),
  label(290pt, 0pt, 120pt, [Serien-Nr.]), value(410pt, 0pt, 125pt, s("device.serial_number")),
  label(0pt, 16pt, 120pt, [Hersteller / Typ]),
  value(120pt, 16pt, 415pt, s("device.manufacturer") + "  " + s("device.model")),
  label(0pt, 32pt, 120pt, [Typ / Genauigkeit]),
  value(120pt, 32pt, 415pt, s("device.type_code") + "   Kl. " + s("device.accuracy_class")),
  label(0pt, 48pt, 120pt, [Standort]), value(120pt, 48pt, 415pt, s("device.location")),
  label(0pt, 64pt, 120pt, [Nächste Kalibrierung]), value(120pt, 64pt, 415pt, s("device.next_calibration_date")),
  label(0pt, 80pt, 120pt, [Kundenkennung]), value(120pt, 80pt, 415pt, s("device.custom_fields.customer_tag")),
  label(0pt, 104pt, 535pt, [Eigentümer / Kunde]),
  value(0pt, 120pt, 535pt, s("customer.name") + ", " + s("customer.city")),
))
#band(16pt, (label(0pt, 0pt, 535pt, [Kalibrierhistorie]),))

// Unterbericht Kalibrierhistorie (columnHeader 16, detail 14)
#let head(x, w, t) = el(x, 0pt, w, 15pt, t, size: 8pt, weight: "bold")
#rows-with-header(band(16pt, (
  head(0pt, 110pt, [Kalibriert am]), head(110pt, 110pt, [Nächste Kal.]),
  head(220pt, 180pt, [Zertifikat-Nr.]), head(400pt, 135pt, [Sachbearbeiter]),
)), get("calibrations", fallback: ()).map(c => band(14pt, (
  el(0pt, 0pt, 110pt, 13pt, get("calibration_date", from: c), size: 8pt),
  el(110pt, 0pt, 110pt, 13pt, get("next_calibration_date", from: c), size: 8pt),
  el(220pt, 0pt, 180pt, 13pt, get("certificate_number", from: c), size: 8pt, stretch: true),
  el(400pt, 0pt, 135pt, 13pt, get("technician", from: c), size: 8pt, stretch: true),
))))
