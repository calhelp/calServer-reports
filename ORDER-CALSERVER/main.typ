// Auftragsbeleg als Vorlage (ORDER-CALSERVER): Angebot,
// Auftragsbestätigung, Lieferschein und Rechnung aus einer Vorlage, auch als
// Sammelrechnung. Nachbau von ORDER-JSON-SAMPLE, Vertrag "order-document"
// v1.8: Absender und Anschrift im Fenster (DIN 5008), Kopfdaten rechts,
// abweichende Liefer-/Rechnungsadresse, Positionen (positions.jrxml bzw.
// positions-delivery.jrxml, beim Sammelbeleg gruppiert nach Quellauftrag),
// Summen mit Steuergruppen (tax-groups.jrxml), Zusatzfelder
// (custom-fields.jrxml), Zahlungsbedingungen bzw. Empfangsbestätigung.
// Die E-Rechnung (ZUGFeRD) bettet calServer danach ins PDF ein.

#import "jr.typ": *

#let s(path) = get(path)
// Wert oder none: für Ausdrücke, die im JRXML auf null prüfen, nicht auf leer.
#let n(path, from: d) = get(path, from: from, fallback: none)
#let blank(v) = v == none or str(v).trim() == ""
#let money(v) = if v == none { "" } else { fmt-num(v, min-dec: 2) + " €" }
#let pct(v) = if v == none { "" } else { fmt-num(v) + " %" }
#let num(v) = if v == none or float(v) == 0 { 0 } else { float(v) }

#let doc-type = s("document.type")
#let is-dn = doc-type == "delivery_note"
#let is-inv = doc-type == "invoice"
#let doc-label = (if n("document.type_label") != none { n("document.type_label") }
  else if n("document.status") == none { none } else { n("document.status") })

#let fold-marks(n) = if param("Show_fold_marks", fallback: "1") != "0" {
  band(630pt, (
    hline(0pt, 222pt, 8pt, stroke: 0.5pt),
    hline(0pt, 345pt, 14pt, stroke: 0.5pt),
    hline(0pt, 519pt, 8pt, stroke: 0.5pt),
  ))
}
#let opt(prefix, v) = if v == none { "" } else { prefix + v }
#let supplier-line = (s("supplier.name") + opt(" · ", n("supplier.street"))
  + (if n("supplier.zip") == none and n("supplier.city") == none { "" }
    else { " · " + s("supplier.zip") + " " + s("supplier.city") })
  + opt(" · USt-IdNr. ", n("supplier.vat_id")) + opt(" · Steuernummer ", n("supplier.tax_number"))
  + opt(" · ", n("supplier.commercial_register")))
#let bank-line = s("supplier.bank_name") + opt(" · IBAN ", n("supplier.iban")) + opt(" · BIC ", n("supplier.bic"))
#let show-supplier = param("Show_supplier_footer", fallback: "1") != "0"
#let footer-band(p) = band(50pt, (
  hline(37pt, 0pt, 496pt),
  el(37pt, 4pt, 340pt, 12pt, (if doc-label == none { "" } else { doc-label })
    + opt(" · ", n("document.number")), size: 7pt),
  el(380pt, 4pt, 110pt, 12pt, "Seite " + str(p) + " von ", size: 7pt, ha: right),
  el(490pt, 4pt, 43pt, 12pt, h(0.318em) + page-total(), size: 7pt),
  if show-supplier { el(37pt, 18pt, 496pt, 10pt, supplier-line, size: 6pt, param: "Show_supplier_footer") },
  if show-supplier { el(37pt, 28pt, 496pt, 10pt, bank-line, size: 6pt, param: "Show_supplier_footer") },
  el(37pt, 39pt, 496pt, 11pt, param("Company_footer"), size: 7pt, param: "Company_footer"),
))

#show: jr-page.with(left: 20pt, right: 42pt, top: 76pt, bottom: 136pt,
  back: fold-marks, footer: (50pt, footer-band),
  title: (if doc-label == none { "Beleg" } else { doc-label }) + " " + s("document.number"))

// Absenderzeile: eigene Zeile des Lieferanten, sonst Name · Straße · PLZ Ort.
#let sender = if not blank(s("supplier.sender_line")) { s("supplier.sender_line") } else {
  (s("supplier.name")
    + (if blank(s("supplier.street")) { "" } else { " · " + s("supplier.street") })
    + (if blank(s("supplier.zip")) and blank(s("supplier.city")) { "" } else { " · " + s("supplier.zip") + " " + s("supplier.city") })
  ).trim()
}
// Anschrift des Empfängers: fehlende Zeilen rücken auf, Land nur bei abweichendem Land.
#let address = (
  (if blank(s("recipient.name")) { "" } else { s("recipient.name") + "\n" })
  + (if blank(s("recipient.contact.name")) { "" } else { s("recipient.contact.name") + "\n" })
  + (if blank(s("recipient.street")) { "" } else { s("recipient.street") + "\n" })
  + (s("recipient.zip") + " " + s("recipient.city")).trim()
  + (if blank(s("recipient.country")) or (not blank(s("supplier.country"))
      and lower(s("recipient.country").trim()) == lower(s("supplier.country").trim())) { "" } else { "\n" + s("recipient.country") })
)
#let label(x, y, w, t, ..a) = el(x, y, w, 12pt, t, size: 8pt, weight: "bold", ..a)
#let value(x, y, w, t, ..a) = el(x, y, w, 12pt, t, size: 9pt, ..a)

// Zusatzfelder des Auftrags (document.custom_fields_list): welche oben im
// Kopf und welche unten neben den Summen stehen, in welcher Reihenfolge,
// sagen die Parameter Info_fields_top und Info_fields_bottom. Ein Eintrag
// ist ein Feldname (Beschriftung) oder Feldcode (key), je Zeile oder durch
// Komma/Semikolon getrennt; "*" steht für alle Felder, die keine Liste
// ausdrücklich nennt, "-" für keine. Vorgabe: nichts oben, alles unten.
#let custom-all = get("document.custom_fields_list", fallback: ())
#let norm(t) = lower(str(t).trim().trim(":", at: end).trim())
#let tokens(name, fallback) = {
  let raw = param(name, fallback: fallback)
  raw.split(regex("[\n,;]")).map(norm).filter(t => t != "")
}
#let top-tokens = tokens("Info_fields_top", "")
#let bottom-tokens = tokens("Info_fields_bottom", "*")
#let matches(f, t) = norm(get("key", from: f)) == t or norm(get("label", from: f)) == t
#let named = custom-all.filter(f => (top-tokens + bottom-tokens).any(t => t not in ("*", "-") and matches(f, t)))
#let pick(toks, rest) = {
  if "-" in toks { return () }
  let out = ()
  for t in toks {
    let hits = if t == "*" { rest } else { custom-all.filter(f => matches(f, t)) }
    for f in hits { if f not in out { out.push(f) } }
  }
  out
}
#let info-top = pick(top-tokens, custom-all.filter(f => f not in named))
#let info-bottom = (pick(bottom-tokens, custom-all.filter(f => f not in named and f not in info-top))
  .filter(f => f not in info-top))
// Datum (ISO) wie document.date gedruckt.
#let info-value(f) = {
  let v = get("value", from: f)
  if type(v) == str and v.match(regex("^\\d{4}-\\d{2}-\\d{2}$")) != none { iso-date(v) } else { str(v) }
}

// Kopfdaten rechts: Zeilen ohne Inhalt fallen weg (isRemoveLineWhenBlank),
// die übrigen rücken nach oben.
#let cust-contact = n("customer.contact.name")
#let rcpt-contact = n("recipient.contact.name")
#let costs = n("document.delivery_costs")
#let head-rows = (
  if n("recipient.customer_number") != none { ([Kunden-Nr.], s("recipient.customer_number")) },
  if not blank(cust-contact) and (rcpt-contact == none or rcpt-contact.trim() != cust-contact.trim()) {
    ([Kontakt], cust-contact) },
  if not (n("document.delivery_condition") in (none, "")) { ([Lieferung], s("document.delivery_condition")) },
  if costs != none and num(costs) != 0 and not is-dn { ([Lieferkosten], money(costs)) },
  ..info-top.map(f => (get("label", from: f), info-value(f))),
).filter(r => r != none)
// Reichen die Kopfzeilen bis an die Überschrift (203), rückt alles darunter.
#let dy = calc.max(0pt, 92pt + head-rows.len() * 13pt - 1pt + 6pt - 203pt)

// Liefer-/Rechnungsadresse nur, wenn sie vom Kunden abweicht.
#let cust-number = n("customer.customer_number")
#let show-del = n("delivery.customer_number") != none and n("delivery.customer_number") != cust-number and not is-dn
#let show-inv = n("invoice.customer_number") != none and n("invoice.customer_number") != cust-number and not is-inv
#let addr-box(x, y, title, who) = (
  el(x, y, 175pt, 11pt, title, size: 8pt, weight: "bold", float: true),
  el(x, y + 12pt, 175pt, 12pt, s(who + ".name"), weight: "bold", float: true),
  el(x, y + 24pt, 175pt, 12pt, s(who + ".street"), float: true),
  el(x, y + 36pt, 175pt, 12pt, s(who + ".zip") + " " + s(who + ".city"), float: true),
)
#let up1 = if blank(s("document.comment")) { 13pt } else { 0pt }
#let up2 = if show-del or show-inv { 0pt } else { 52pt }

// title-Band (326)
#band(326pt - up1 - up2 + dy, (
  el(37pt, 86pt, 241pt, 10pt, sender, size: 6pt),
  el(37pt, 102pt, 241pt, 78pt, address, size: 10pt),
  label(297pt, 66pt, 95pt, [Belegnummer]), value(392pt, 66pt, 141pt, s("document.number"), ha: right),
  label(297pt, 79pt, 95pt, [Datum]), value(392pt, 79pt, 141pt, s("document.date"), ha: right),
  ..head-rows.enumerate().map(((i, r)) => (
    label(297pt, 92pt + i * 13pt, 95pt, r.at(0), scale-font: true),
    value(392pt, 92pt + i * 13pt, 141pt, r.at(1), ha: right, scale-font: true),
  )).flatten(),
  el(37pt, 203pt + dy, 496pt, 18pt, (if doc-label == none { "Beleg" } else { doc-label }) + " " + s("document.number"),
    size: 13pt, weight: "bold"),
  if up1 == 0pt { el(37pt, 224pt + dy, 496pt, 13pt, s("document.comment"), stretch: true) },
  ..if show-del { addr-box(37pt, 244pt - up1 + dy, [Lieferadresse], "delivery") } else { () },
  ..if show-inv { addr-box(222pt, 244pt - up1 + dy, [Rechnungsadresse], "invoice") } else { () },
  hline(37pt, 304pt - up1 - up2 + dy, 496pt, float: true),
  ..if not is-dn { (
    label(37pt, 308pt - up1 - up2 + dy, 26pt, [Pos], float: true),
    label(63pt, 308pt - up1 - up2 + dy, 180pt, [Beschreibung], float: true),
    label(243pt, 308pt - up1 - up2 + dy, 58pt, [Menge], ha: right, float: true),
    label(303pt, 308pt - up1 - up2 + dy, 64pt, [Einzelpreis], ha: right, float: true),
    label(367pt, 308pt - up1 - up2 + dy, 42pt, [Rabatt], ha: right, float: true),
    label(409pt, 308pt - up1 - up2 + dy, 76pt, [Betrag], ha: right, float: true),
    label(485pt, 308pt - up1 - up2 + dy, 48pt, [MwSt], ha: right, float: true),
  ) } else { (
    label(37pt, 308pt - up1 - up2 + dy, 26pt, [Pos], float: true),
    label(63pt, 308pt - up1 - up2 + dy, 304pt, [Beschreibung], float: true),
    label(367pt, 308pt - up1 - up2 + dy, 70pt, [Menge], ha: right, float: true),
    label(447pt, 308pt - up1 - up2 + dy, 86pt, [Einheit], float: true),
  ) },
))

// detail-Band (135), Teil 1: Positionen. splitType="Prevent" je Position.
#let positions = get("positions", fallback: ())
#let cell(x, w, t, ..a) = el(x, 0pt, w, 14pt, t, ..a)
#let pos-band(p) = band(15pt, if not is-dn { (
  cell(37pt, 26pt, get("pos_number", from: p)),
  cell(63pt, 180pt, get("name", from: p), stretch: true),
  cell(243pt, 32pt, fmt-num(n("quantity", from: p)), ha: right),
  cell(279pt, 22pt, get("unit", from: p)),
  cell(303pt, 64pt, money(n("price", from: p)), ha: right),
  cell(367pt, 42pt, pct(n("discount", from: p)), ha: right),
  cell(409pt, 76pt, money(n("line_net", from: p)), ha: right),
  cell(485pt, 48pt, pct(n("tax", from: p)), ha: right),
) } else { (
  cell(37pt, 26pt, get("pos_number", from: p)),
  cell(63pt, 304pt, get("name", from: p), stretch: true),
  cell(367pt, 70pt, fmt-num(n("quantity", from: p)), ha: right),
  cell(447pt, 86pt, get("unit", from: p)),
) })
// Sammelbeleg: Gruppe je Quellauftrag, Kopf wiederholt sich je Seite.
#let group-head(p) = band(20pt, (
  el(37pt, 4pt, 250pt, 12pt, if n("source_order.number", from: p) == none { "" }
    else { "Auftrag " + get("source_order.number", from: p) }, weight: "bold"),
  el(287pt, 4pt, 246pt, 12pt, if blank(n("source_order.delivery_recipient", from: p)) { "" }
    else { "Lieferung: " + get("source_order.delivery_recipient", from: p) }, size: 8pt, ha: right),
  hline(37pt, 18pt, 496pt),
))
#if get("collective.is_collective", fallback: false) == true {
  let groups = ()
  for p in positions {
    let key = n("source_order.number", from: p)
    if groups.len() > 0 and groups.last().key == key { groups.last().rows.push(p) }
    else { groups.push((key: key, rows: (p,))) }
  }
  for g in groups { rows-with-header(group-head(g.rows.first()), g.rows.map(pos-band)) }
} else {
  for p in positions { pos-band(p) }
}

// Teil 2: Summen (rechts), Zusatzfelder (links), Beschreibung; y relativ zum
// Ende des Positions-Unterberichts (14).
#let tax-groups = get("statistics.tax_groups", fallback: ())
#let custom = info-bottom
#let disc = n("statistics.discount_amount")
#let show-disc = disc != none and num(disc) != 0 and not is-dn
// Leere bzw. ausgeblendete Unterberichte mit isRemoveLineWhenBlank lassen ihre
// Zeile wegfallen, wenn nichts anderes darin steht.
#let cut-tax = if is-dn or tax-groups.len() == 0 { 12pt } else { 0pt }
#let cut-custom = if custom.len() == 0 and is-dn { 12pt } else { 0pt }
#let tax-box = stack(..tax-groups.map(t => band(12pt, (
  el(0pt, 0pt, 24pt, 11pt, [USt.]),
  el(24pt, 0pt, 40pt, 11pt, pct(n("rate", from: t))),
  el(90pt, 0pt, 70pt, 11pt, money(n("net", from: t)), ha: right),
  el(160pt, 0pt, 71pt, 11pt, money(n("vat", from: t)), ha: right),
))))
#let custom-box = stack(..custom.map(f => band(12pt, (
  el(0pt, 0pt, 110pt, 11pt, get("label", from: f) + ":", weight: "bold"),
  el(112pt, 0pt, 143pt, 11pt, info-value(f), stretch: true),
))))
// Ohne Gesamtrabatt rücken Steuern und Gesamtbetrag an die Zwischensumme
// (im JRXML blieb die Rabattzeile als Lücke stehen).
#let cut-disc = if show-disc or is-dn { 0pt } else { 16pt }
#let cut = cut-tax + cut-custom + cut-disc
#band(121pt - cut, (
  ..if not is-dn { (
    hline(302pt, 10pt, 231pt, float: true),
    el(302pt, 14pt, 150pt, 13pt, [Zwischensumme netto], size: 8pt, weight: "bold", float: true),
    el(452pt, 14pt, 81pt, 13pt, money(n("statistics.net_total")), ha: right, float: true),
  ) } else { () },
  ..if show-disc { (
    el(302pt, 30pt, 150pt, 13pt, "Rabatt " + fmt-num(n("statistics.order_discount_percent")) + " %",
      size: 8pt, weight: "bold", stretch: true, float: true),
    el(452pt, 30pt, 81pt, 13pt, money(-float(disc)), ha: right, float: true),
  ) } else { () },
  if cut-tax == 0pt { el(302pt, 46pt - cut-disc, 231pt, 12pt, tax-box, kind: "box", stretch: true, float: true) },
  ..if not is-dn { (
    hline(302pt, 70pt - cut-tax - cut-disc, 231pt, float: true),
    el(302pt, 74pt - cut-tax - cut-disc, 150pt, 14pt, [Gesamtbetrag], size: 10pt, weight: "bold", float: true),
    el(442pt, 74pt - cut-tax - cut-disc, 91pt, 14pt, money(n("statistics.gross_total")), size: 10pt, weight: "bold",
      ha: right, float: true),
  ) } else { () },
  if custom.len() > 0 { el(37pt, 16pt, 255pt, 12pt, custom-box, kind: "box", stretch: true, float: true) },
  el(37pt, 106pt - cut, 496pt, 12pt, s("document.description"), size: 7pt, stretch: true, float: true),
))

// zweites detail-Band (28): nur Rechnung
#if is-inv {
  band(28pt, (
    el(37pt, 0pt, 496pt, 12pt, [Soweit nicht anders angegeben, entspricht das Liefer-/Leistungsdatum dem Rechnungsdatum.], size: 7pt),
    el(37pt, 14pt, 496pt, 12pt, s("supplier.payment_terms"), size: 8pt, weight: "bold", stretch: true),
  ))
}
// drittes detail-Band (62): nur Lieferschein
#if is-dn {
  band(62pt, (
    el(37pt, 0pt, 496pt, 12pt, [Empfang der aufgeführten Positionen bestätigt:], size: 8pt, weight: "bold"),
    hline(37pt, 46pt, 150pt),
    el(37pt, 49pt, 150pt, 10pt, [Datum], size: 7pt),
    hline(237pt, 46pt, 220pt),
    el(237pt, 49pt, 220pt, 10pt, [Name, Unterschrift Empfänger], size: 7pt),
  ))
}
