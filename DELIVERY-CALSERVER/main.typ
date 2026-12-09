// Lieferschein als Vorlage (DELIVERY-CALSERVER).
// Nachbau von DELIVERY-JSON-SAMPLE, Vertrag "order-document" v1.0: Absender-
// zeile und Anschrift im Fenster (DIN 5008), Kopfdaten rechts, Positionen
// (Unterbericht positions-delivery.jrxml), Empfangsbestätigung im Fuß.
// Ränder wie im JRXML (oben 76, unten 136) lassen Platz für Briefpapier.

#import "jr.typ": *

#let s(path) = get(path)
#let blank(v) = v == none or str(v).trim() == ""

#let fold-marks(n) = if param("Show_fold_marks", fallback: "1") != "0" {
  band(630pt, (
    hline(0pt, 222pt, 8pt, stroke: 0.5pt),
    hline(0pt, 345pt, 14pt, stroke: 0.5pt),
    hline(0pt, 519pt, 8pt, stroke: 0.5pt),
  ))
}
#let footer-band(n) = band(58pt, (
  el(37pt, 16pt, 496pt, 12pt, [Ware vollständig und unbeschädigt erhalten:], size: 7pt),
  hline(37pt, 30pt, 217pt),
  el(37pt, 32pt, 217pt, 10pt, [Datum, Unterschrift], size: 7pt),
  el(37pt, 46pt, 496pt, 12pt, param("Company_footer"), size: 7pt, param: "Company_footer"),
))

#show: jr-page.with(left: 20pt, right: 42pt, top: 76pt, bottom: 136pt,
  back: fold-marks, footer: (58pt, footer-band),
  title: "Lieferschein " + s("document.number"))

// Absenderzeile: eigene Zeile des Lieferanten, sonst Name · Straße · PLZ Ort.
#let sender = if not blank(s("supplier.sender_line")) { s("supplier.sender_line") } else {
  (s("supplier.name")
    + (if blank(s("supplier.street")) { "" } else { " · " + s("supplier.street") })
    + (if blank(s("supplier.zip")) and blank(s("supplier.city")) { "" } else { " · " + s("supplier.zip") + " " + s("supplier.city") })
  ).trim()
}
// Anschrift: fehlende Zeilen rücken auf, Land nur bei abweichendem Land.
#let address = (
  (if blank(s("delivery.name")) { "" } else { s("delivery.name") + "\n" })
  + (if blank(s("delivery.contact.name")) { "" } else { s("delivery.contact.name") + "\n" })
  + (if blank(s("delivery.street")) { "" } else { s("delivery.street") + "\n" })
  + (s("delivery.zip") + " " + s("delivery.city")).trim()
  + (if blank(s("delivery.country")) or (not blank(s("supplier.country"))
      and lower(s("delivery.country").trim()) == lower(s("supplier.country").trim())) { "" } else { "\n" + s("delivery.country") })
)
#let show-contact = not blank(s("customer.contact.name")) and (blank(s("delivery.contact.name"))
  or s("delivery.contact.name").trim() != s("customer.contact.name").trim())
#let label(x, y, w, t, ..a) = el(x, y, w, 12pt, t, size: 8pt, weight: "bold", ..a)
#let value(x, y, w, t, ..a) = el(x, y, w, 12pt, t, size: 9pt, ha: right, ..a)

// title-Band
#band(268pt, (
  el(37pt, 86pt, 241pt, 10pt, sender, size: 6pt),
  el(37pt, 102pt, 241pt, 78pt, address, size: 10pt),
  label(297pt, 66pt, 95pt, [Liefernummer]), value(392pt, 66pt, 141pt, s("document.number")),
  label(297pt, 79pt, 95pt, [Datum]), value(392pt, 79pt, 141pt, s("document.date")),
  label(297pt, 92pt, 95pt, [Kunden-Nr.]), value(392pt, 92pt, 141pt, s("customer.customer_number")),
  if show-contact { label(297pt, 105pt, 95pt, [Kontakt]) },
  if show-contact { value(392pt, 105pt, 141pt, s("customer.contact.name")) },
  el(37pt, 203pt, 496pt, 18pt, "Lieferschein " + s("document.number"), size: 13pt, weight: "bold"),
  el(37pt, 224pt, 496pt, 13pt, s("document.comment"), stretch: true),
  hline(37pt, 246pt, 496pt, float: true),
  label(37pt, 250pt, 36pt, [Pos], float: true),
  label(73pt, 250pt, 379pt, [Beschreibung], float: true),
  label(452pt, 250pt, 81pt, [Menge], float: true, ha: right),
))

// detail-Band: Positionen (Unterbericht, detail 15)
#for p in get("positions", fallback: ()) {
  band(15pt, (
    el(37pt, 0pt, 36pt, 14pt, get("pos_number", from: p)),
    el(73pt, 0pt, 379pt, 14pt, get("name", from: p), stretch: true),
    el(452pt, 0pt, 54pt, 14pt, fmt-num(p.at("quantity", default: none)), ha: right),
    el(508pt, 0pt, 25pt, 14pt, get("unit", from: p)),
  ))
}
