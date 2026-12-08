// Gerät mit untergeordneten Geräten als Typst-Vorlage
// (SUBORDINATE-INVENTORY-CALSERVER). Nachbau von
// SUBORDINATE-INVENTORY-JSON-SAMPLE, Vertrag "inventory-datasheet" v1.2:
// Stammdaten, übergeordnetes Gerät (falls vorhanden) und der Gerätebaum
// (Unterbericht children.jrxml, Ebene je Zeile).

#import "jr.typ": *

#let s(path) = get(path)

#show: jr-page.with(left: 30pt, right: 30pt, top: 30pt, bottom: 30pt,
  title: "Gerät mit untergeordneten Geräten " + s("device.asset_number"))

#let label(x, y, w, t, ..a) = el(x, y, w, 14pt, t, size: 9pt, weight: "bold", ..a)
#let value(x, y, w, t) = el(x, y, w, 14pt, t, size: 9pt)
#let has-parent = present(s("parent.asset_number"))

// title-Band
#band(50pt, (
  el(0pt, 0pt, 535pt, 24pt, [Gerät mit untergeordneten Geräten], size: 16pt, weight: "bold"),
  el(0pt, 28pt, 535pt, 14pt, s("device.asset_number") + "  ·  " + s("device.description"), size: 10pt),
))

// detail-Band (190): Stammdaten, Elterngerät, dann der Unterbericht
// isRemoveLineWhenBlank: ohne Elterngerät fällt dessen Zeile (14 pt) weg.
#band(if has-parent { 130pt } else { 116pt }, (
  label(0pt, 0pt, 120pt, [Inventar-Nr.]), value(120pt, 0pt, 160pt, s("device.asset_number")),
  label(290pt, 0pt, 120pt, [Serien-Nr.]), value(410pt, 0pt, 125pt, s("device.serial_number")),
  label(0pt, 16pt, 120pt, [Hersteller / Typ]),
  value(120pt, 16pt, 415pt, s("device.manufacturer") + "  " + s("device.model")),
  label(0pt, 32pt, 120pt, [Typ-Code]), value(120pt, 32pt, 415pt, s("device.type_code")),
  label(0pt, 48pt, 120pt, [Standort]), value(120pt, 48pt, 415pt, s("device.location")),
  label(0pt, 64pt, 120pt, [Nächste Kalibrierung]), value(120pt, 64pt, 415pt, s("device.next_calibration_date")),
  label(0pt, 80pt, 120pt, [Eigentümer / Kunde]),
  value(120pt, 80pt, 415pt, s("customer.name") + (if present(s("customer.city")) { ", " + s("customer.city") } else { "" })),
  if has-parent { label(0pt, 104pt, 120pt, [Übergeordnetes Gerät]) },
  if has-parent { value(120pt, 104pt, 415pt, s("parent.asset_number")
    + (if present(s("parent.description")) { "  ·  " + s("parent.description") } else { "" })) },
))
#band(18pt, (el(0pt, 0pt, 535pt, 14pt, [Untergeordnete Geräte], size: 11pt, weight: "bold"),))

// Unterbericht Gerätebaum (columnHeader 16, detail 14, noData 14). Fällt die
// Zeile des Elterngeräts weg, rückt Jasper den Unterbericht 14 pt hoch, misst
// seinen Platz bis Seitenende aber von der alten Lage aus: 14 pt bleiben je
// Seite frei.
#let children = get("children", fallback: ())
#let head(x, w, t) = el(x, 0pt, w, 15pt, t, size: 8pt, weight: "bold")
#let cell(x, w, c, key, stretch: true) = el(x, 0pt, w, 13pt, get(key, from: c), size: 8pt, stretch: stretch)
#if children.len() == 0 {
  band(14pt, (el(0pt, 0pt, 535pt, 13pt, [Keine untergeordneten Geräte vorhanden.], size: 8pt),))
} else {
  rows-with-header(band(16pt, (
    head(0pt, 35pt, [Ebene]), head(35pt, 105pt, [Inventar-Nr.]), head(140pt, 90pt, [Serien-Nr.]),
    head(230pt, 150pt, [Beschreibung]), head(380pt, 90pt, [Standort]), head(470pt, 65pt, [Nächste Kal.]),
  )), children.map(c => band(14pt, (
    cell(0pt, 35pt, c, "level", stretch: false), cell(35pt, 105pt, c, "asset_number"),
    cell(140pt, 90pt, c, "serial_number"), cell(230pt, 150pt, c, "description"),
    cell(380pt, 90pt, c, "location"), cell(470pt, 65pt, c, "next_calibration_date", stretch: false),
  ))), reserve: if has-parent { 0pt } else { 14pt })
}
