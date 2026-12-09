// Versandschein ohne Auftrag als Vorlage (FREE-DELIVERY-CALSERVER).
// Nachbau von FREE-DELIVERY-JSON-SAMPLE, Vertrag "free-delivery-note" v1.0:
// Absenderzeile und Anschrift im Fenster (DIN 5008), Kopfdaten rechts,
// Empfänger, Hinweis zur Sendung, Geräteliste (Unterbericht devices.jrxml)
// mit Abhak-Kästchen und Empfangsbestätigung. Ränder wie im JRXML (oben 76,
// unten 136) lassen Platz für Briefpapier.

#import "jr.typ": *

#let s(path) = get(path)
#let blank(v) = v == none or str(v).trim() == ""
#let pick(a, b) = if blank(a) { b } else { a }

#let title = param("Document_title", fallback: "Versandschein")

#let fold-marks(n) = if param("Show_fold_marks", fallback: "1") != "0" {
  band(630pt, (
    hline(0pt, 222pt, 8pt, stroke: 0.5pt),
    hline(0pt, 345pt, 14pt, stroke: 0.5pt),
    hline(0pt, 519pt, 8pt, stroke: 0.5pt),
  ))
}
#let footer-band(n) = band(36pt, (
  hline(37pt, 0pt, 496pt),
  el(37pt, 4pt, 361pt, 12pt, title + " · calServer V2", size: 7pt),
  el(406pt, 4pt, 99pt, 12pt, "Seite " + str(n) + " von ", size: 7pt, ha: right),
  el(505pt, 4pt, 28pt, 12pt, h(0.318em) + page-total(), size: 7pt),
  el(37pt, 18pt, 496pt, 12pt, param("Company_footer"), size: 7pt, param: "Company_footer"),
))

#show: jr-page.with(left: 20pt, right: 42pt, top: 76pt, bottom: 136pt,
  back: fold-marks, footer: (36pt, footer-band),
  title: title + " " + s("document.number"))

// Absenderzeile: eigene Zeile, sonst Name · Straße · PLZ Ort aus den Parametern.
#let sender = if not blank(param("Company_sender_line")) { param("Company_sender_line") } else {
  (param("Company_name")
    + (if blank(param("Company_street")) { "" } else { " · " + param("Company_street") })
    + (if blank(param("Company_zip")) and blank(param("Company_city")) { "" }
      else { " · " + param("Company_zip") + " " + param("Company_city") })
  ).trim()
}
// Anschrift: fehlende Zeilen rücken auf, Land nur bei abweichendem Land.
#let address = (
  (if blank(s("delivery.name")) { "" } else { s("delivery.name") + "\n" })
  + (if blank(s("delivery.contact_name")) { "" } else { s("delivery.contact_name") + "\n" })
  + (if blank(s("delivery.street")) { "" } else { s("delivery.street") + "\n" })
  + (s("delivery.zip") + " " + s("delivery.city")).trim()
  + (if blank(s("delivery.country")) or (not blank(param("Company_country"))
      and lower(s("delivery.country").trim()) == lower(param("Company_country").trim())) { "" }
    else { "\n" + s("delivery.country") })
)
#let label(x, y, w, t, ..a) = el(x, y, w, 12pt, t, size: 8pt, weight: "bold", ..a)
#let small(x, y, w, t, ..a) = el(x, y, w, 12pt, t, size: 8pt, ..a)
#let head-value(y, t) = small(392pt, y, 141pt, t, ha: right)
#let section(x, y, w, t) = el(x, y, w, 14pt, t, size: 10pt, weight: "bold")
#let has-tracking = not blank(s("shipping.tracking_number"))
#let has-query-mail = not blank(s("delivery.email"))
// isRemoveLineWhenBlank: ohne Betreff fällt dessen Zeile (13 pt) weg.
#let up = if blank(s("document.subject")) { 13pt } else { 0pt }

// title-Band
#band(300pt - up, (
  el(37pt, 86pt, 241pt, 10pt, sender, size: 6pt,
    param: ("Company_sender_line", "Company_name", "Company_street", "Company_zip", "Company_city")),
  el(37pt, 102pt, 241pt, 78pt, address, size: 10pt),
  label(297pt, 66pt, 95pt, [Lieferschein-Nr.]), head-value(66pt, s("document.number")),
  label(297pt, 79pt, 95pt, [Datum]), head-value(79pt, s("document.date")),
  label(297pt, 92pt, 95pt, [Kunden-Nr.]), head-value(92pt, s("document.customer_number")),
  label(297pt, 105pt, 95pt, [Ansprechpartner]), head-value(105pt, s("sender.contact_name")),
  label(297pt, 118pt, 95pt, [Telefon]), head-value(118pt, s("sender.phone")),
  label(297pt, 131pt, 95pt, [E-Mail]), head-value(131pt, s("sender.email")),
  if has-tracking { label(297pt, 144pt, 95pt, [Sendungsnummer]) },
  head-value(144pt, s("shipping.tracking_number")),
  el(37pt, 203pt, 496pt, 18pt, title, size: 13pt, weight: "bold", param: "Document_title"),
  if up == 0pt { el(37pt, 222pt, 496pt, 13pt, s("document.subject")) },
  section(37pt, 246pt - up, 244pt, [Empfänger]),
  el(37pt, 262pt - up, 244pt, 13pt, s("customer.name")
    + (if s("document.customer_number") == "" { "" } else { "  (" + s("document.customer_number") + ")" })),
  small(37pt, 275pt - up, 244pt, ((if s("customer.street") == "" { "" } else { s("customer.street") + ", " })
    + s("customer.zip") + " " + s("customer.city")).trim()),
  if has-query-mail { section(289pt, 246pt - up, 244pt, [Rückfragen zur Sendung]) },
  el(289pt, 262pt - up, 244pt, 13pt, s("delivery.email")),
))

// detail-Band (112): Hinweis (Zeile fällt ohne Hinweis weg), Sendungsinhalt,
// Unterbericht, Empfangsbestätigung darunter.
#let note = s("shipping.note")
#let has-note = not blank(note)
#let cut = if has-note { 0pt } else { 30pt }
#let count = str(get("shipping.item_count"))
#band(54pt - cut, (
  if has-note { label(37pt, 0pt, 496pt, [Hinweis zur Sendung]) },
  if has-note { el(37pt, 13pt, 496pt, 13pt, note, stretch: true) },
  section(37pt, 36pt - cut, 271pt, [Sendungsinhalt]),
  small(297pt, 37pt - cut, 236pt, if count == "" { "" } else {
    count + if count == "1" { " Position" } else { " Positionen" } }, ha: right, float: true),
))
#let devices = get("devices", fallback: ())
#let head(x, w, t, ..a) = el(x, 0pt, w, 13pt, t, size: 8pt, weight: "bold", ..a)
#let cell(x, w, t, ..a) = el(x, 0pt, w, 13pt, t, size: 8pt, ..a)
#if devices.len() > 0 {
  rows-with-header(band(16pt, (
    head(48pt, 20pt, [Pos]), head(68pt, 79pt, [Inventar-Nr.]),
    head(147pt, 85pt, [Serien-Nr.]), head(232pt, 116pt, [Hersteller / Typ]),
    head(348pt, 126pt, [Beschreibung]), head(474pt, 59pt, [Nächste Kal.], ha: right),
    hline(37pt, 14pt, 496pt),
  )), devices.enumerate().map(((i, v)) => band(16pt, (
    el(37pt, 1pt, 8pt, 9pt, none, kind: "rect", stroke: 0.5pt),
    cell(48pt, 20pt, str(i + 1)),
    cell(68pt, 79pt, get("asset_number", from: v)),
    cell(147pt, 85pt, get("serial_number", from: v)),
    cell(232pt, 116pt, (get("manufacturer", from: v) + " " + get("model", from: v)).trim()),
    cell(348pt, 126pt, get("description", from: v), stretch: true),
    cell(474pt, 59pt, get("next_calibration_date", from: v), ha: right),
    hline(37pt, 14pt, 496pt, float: true, stroke: 0.25pt),
  ))), reserve: cut)
}
#band(44pt, (
  hline(37pt, 12pt, 496pt),
  el(37pt, 20pt, 8pt, 9pt, none, kind: "rect", stroke: 0.5pt),
  small(50pt, 19pt, 253pt, [Sendung vollständig und unbeschädigt erhalten]),
  label(334pt, 19pt, 36pt, [Datum]),
  hline(370pt, 30pt, 163pt),
))
