// Preisliste als Vorlage (PRICE-LIST-CALSERVER).
// Nachbau von PRICE-LIST-JSON-SAMPLE, Vertrag "price-list": Kopf mit
// Preisgruppe, Stichtag, Währung und Sprache, Kalibrierpreise je Preisklasse
// (mit Ausnahmen je Gerätetyp), Zusatzleistungen (mit Staffeln),
// Standardartikel und Konditionen; ein- oder zweisprachig über die
// Beschriftungen im Datensatz (list.captions). Oben bleibt Platz für das
// Briefpapier, einstellbar über Letterhead_space (Vorgabe 59 mm = 168 pt wie
// im JRXML, 0 ohne Briefpapier).

#import "jr.typ": *

#let L = get("list", fallback: (:))
#let s(path) = get(path, from: L)
#let n(path, from: L) = get(path, from: from, fallback: none)
#let blank(v) = v == none or str(v).trim() == ""
#let cap(key, fallback) = if n("captions." + key) == none { fallback } else { n("captions." + key) }
#let cap2(key) = n("captions." + key + "_secondary")
// markup="styled": Zweitsprache kursiv, nicht fett, kleiner.
#let styled(key, fallback, size: 8pt) = {
  let sec = cap2(key)
  [#cap(key, fallback)#if sec != none { text(weight: "regular", style: "italic", size: size, " / " + sec) }]
}
#let amount(v) = if v == none { "" } else { fmt-num(v, min-dec: 2) }
#let signed(v) = if v == none { "" } else { (if float(v) >= 0 { "+" } else { "" }) + fmt-num(v) }
#let currency = s("currency")
#let block-slot = int(get("amount_block_slot", from: L, fallback: 4))
#let leaders = param("Leader_style", fallback: "dots") != "none"

#let footer-band(p) = band(24pt, (
  el(0pt, 2pt, 460pt, 18pt, param("Company_footer"), size: 7pt, param: "Company_footer"),
  el(470pt, 2pt, 91pt, 10pt, cap("page", "Seite") + (if cap2("page") == none { "" } else { " / " + cap2("page") })
    + " " + str(p), size: 7pt, ha: right),
))
#let list-title = param("List_title", fallback: "Preisliste")
#let default-title = blank(list-title) or list-title.trim() == "Preisliste"
#let title = if default-title { cap("title", "Preisliste") } else { list-title }

#show: jr-page.with(left: 17pt, right: 17pt, top: 12pt, bottom: 12pt,
  footer: (24pt, footer-band), title: title + (if blank(s("group.name")) { "" } else { " " + s("group.name") }))

#let label(x, y, w, h, body, ..a) = el(x, y, w, h, body, size: 8pt, weight: "bold", ..a)
#let lang-mode = n("language.mode")

// Freiraum für das Briefpapier in mm. Im JRXML stand er fest im Band
// (168 pt); hier rückt der ganze Kopf mit, 0 lässt den Titel oben beginnen.
#let space-mm = {
  let v = param("Letterhead_space", fallback: "59").replace(",", ".").trim()
  if v.match(regex("^\\d+(\\.\\d+)?$")) == none { 59.0 } else { calc.min(float(v), 150.0) }
}
#let top = space-mm * 1mm

// title-Band: Kopfzeilen im Raster 14 pt, die Linie mit Luft unter der
// letzten (Sprache); im JRXML stand die Sprache auf der Linie.
#band(top + 62pt, (
  el(0pt, top, 320pt, 18pt, title, size: 14pt, weight: "bold", param: ("List_title", "Letterhead_space")),
  if default-title and cap2("title") != none { el(0pt, top + 18pt, 320pt, 12pt, cap2("title"), size: 10pt, style: "italic") },
  label(330pt, top, 130pt, 12pt, styled("group", "Preisgruppe")),
  el(460pt, top, 101pt, 12pt, if n("group.name") == none {
    cap("list_prices", "Listenpreise") + (if cap2("list_prices") == none { "" } else { " / " + cap2("list_prices") })
  } else { s("group.name") }, ha: right, scale-font: true),
  label(330pt, top + 14pt, 130pt, 12pt, styled("date", "Stichtag")),
  el(460pt, top + 14pt, 101pt, 12pt, s("date"), ha: right),
  label(330pt, top + 28pt, 130pt, 12pt, styled("currency", "Währung")),
  el(460pt, top + 28pt, 101pt, 12pt, currency, ha: right),
  if n("derivation.mode") != none {
    let v = n("derivation.value")
    let tail = signed(v) + (if s("derivation.mode") == "absolute" { " " + currency } else { " %" }) + "."
    el(0pt, top + 31pt, 320pt, 18pt, cap("derivation", "Diese Gruppe leitet vom Listenpreis ab:") + " " + tail
      + (if cap2("derivation") == none { "" } else { "\n" + cap2("derivation") + " " + tail }),
      size: 7pt, style: "italic")
  },
  if lang-mode != none and lang-mode != "primary" { label(330pt, top + 42pt, 130pt, 12pt, styled("language", "Sprache")) },
  if lang-mode != none and lang-mode != "primary" {
    el(460pt, top + 42pt, 101pt, 12pt, if lang-mode == "both" { s("language.primary_label") + " / " + s("language.secondary_label") }
      else { s("language.secondary_label") }, size: 8pt, ha: right)
  },
  hline(0pt, top + 57pt, 561pt),
))

// Betragsspalten 1–4 (256/324/392/460) und Leitlinie bis zur Blockspalte.
#let slot-x = (256pt, 324pt, 392pt, 460pt)
#let slots(row, size: 9pt, h: 12pt) = range(4).map(i =>
  el(slot-x.at(i), 0pt, 64pt, h, amount(n("slot_" + str(i + 1), from: row)), size: size, ha: right))
// Die Leitlinie endet vor dem ersten Betrag der Zeile (im JRXML lief sie bis
// zur Blockspalte und damit durch Beträge davor).
#let leader(row) = {
  let first = range(1, 5).find(i => n("slot_" + str(i), from: row) != none)
  if leaders and first != none and first >= 2 {
    el(252pt, 8pt, 68pt * (first - 1), 0pt, none, kind: "line",
      stroke: (paint: rgb("#B8B8B8"), thickness: 0.5pt, dash: "dotted"))
  }
}
#let slot-labels(y, h, count, float: false) = range(4).map(i => {
  let l = s("slot_" + str(i + 1) + "_label")
  if count > 0 and l != "" {
    el(slot-x.at(i), y, 64pt, h, l, size: 7pt, weight: "bold", ha: right, va: bottom, stretch: true, float: float)
  }
})
#let section(y, w, key, fallback, float: false) = el(0pt, y, w, 14pt, styled(key, fallback, size: 9pt),
  size: 11pt, weight: "bold", float: float)

// "auf Anfrage" in der gedruckten Sprache; list.captions.on_request gewinnt,
// sobald der Datensatz es liefert.
#let lang-code(key) = lower(str(get("language." + key, from: L, fallback: "de")))
#let req-word(code) = if code.starts-with("en") { "on request" } else { "auf Anfrage" }
#let on-request = {
  let primary = if lang-mode == "secondary" { lang-code("secondary") } else { lang-code("primary") }
  let main = cap("on_request", req-word(primary))
  let sec = if cap2("on_request") != none { cap2("on_request") }
    else if lang-mode == "both" { req-word(lang-code("secondary")) }
  main + (if sec == none or sec == main { "" } else { " / " + sec })
}

// Kalibrierpreise: Preisklasse (Ebene 0 fett), Ausnahmen je Gerätetyp darunter.
#let derived-cap = cap("derived", "abgel.") + (if cap2("derived") == none { "" } else { "\n" + cap2("derived") })
#let inherited-cap = cap("inherited", "geerbt") + (if cap2("inherited") == none { "" } else { "\n" + cap2("inherited") })
#let category-row(r) = {
  let top = n("depth", from: r) != none and int(n("depth", from: r)) == 0
  let sec = n("name_secondary", from: r)
  let exc = get("exceptions", from: r, fallback: ())
  let derived = get("derived", from: r, fallback: false) == true
  let inherited = n("inherited_from.name", from: r) != none
  // Preisklasse ohne Betrag und ohne Ausnahmen: "auf Anfrage" statt einer
  // leeren Zeile, die wie ein Fehler aussieht.
  let no-price = not top and exc.len() == 0 and range(4).all(i => n("slot_" + str(i + 1), from: r) == none)
  let exc-box = stack(..exc.map(x => band(12pt, (
    el(86pt, 0pt, 8pt, 11pt, "↳", size: 8pt),
    el(96pt, 0pt, 150pt, 11pt, get("type_label", from: x), size: 8pt, stretch: true),
    ..slots(x, size: 8pt, h: 11pt),
  ))))
  // Zeilenhöhe aus dem, was gedruckt wird (14 pt, + 10 Zweitsprache, + 1
  // Ausnahmen). Leere Zeilen als Lücke (gap) fielen nicht mehr weg, sobald
  // die Bezeichnung umbricht.
  let sec-h = if blank(sec) { 0pt } else { 10pt }
  band(14pt + sec-h + (if exc.len() == 0 { 0pt } else { 1pt }), (
    el(0pt, 0pt, 58pt, 12pt, get("number", from: r), ..if top { (weight: "bold",) } else { (size: 8pt,) }),
    // Lange Bezeichnungen brechen um und schieben die Zeile auf (im JRXML
    // fehlte alles nach der ersten Zeile).
    if top { el(62pt, 0pt, 184pt, 12pt, get("name", from: r), weight: "bold", stretch: true) }
    else { el(74pt, 0pt, 172pt, 12pt, get("name", from: r), stretch: true) },
    leader(r),
    ..slots(r),
    el(528pt, 0pt, 33pt, 12pt, (if derived { derived-cap } else { "" })
      + (if inherited { (if derived { "\n" } else { "" }) + inherited-cap } else { "" }), size: 6pt, ha: right, stretch: true),
    if no-price { el(256pt, 0pt, 68pt * (calc.clamp(block-slot, 1, 4) - 1) + 64pt, 12pt, on-request, size: 8pt,
      style: "italic", ha: right) },
    if not blank(sec) { el(74pt, 12pt, 172pt, 10pt, sec, size: 8pt, style: "italic", stretch: true, float: true) },
    if exc.len() > 0 { el(0pt, 12pt + sec-h, 561pt, 1pt, exc-box, kind: "box", stretch: true, float: true) },
  ))
}
// Zusatzleistungen mit Staffeln ("ab 5: −10 %").
#let caption-from = cap("scale_from", "ab") + (if cap2("scale_from") == none { "" } else { " / " + cap2("scale_from") })
#let service-row(r) = {
  let sec = n("name_secondary", from: r)
  let sc = get("scales", from: r, fallback: ())
  let sc-box = stack(..sc.map(x => band(11pt, (
    el(96pt, 0pt, 428pt, 10pt, caption-from + " " + fmt-num(n("min_quantity", from: x)) + ": "
      + (if n("price", from: x) != none { amount(n("price", from: x)) + " " + currency }
        else if n("discount", from: x) != none { "−" + fmt-num(n("discount", from: x)) + " %" } else { "" }),
      size: 7pt, style: "italic"),
  ))))
  let sec-h = if blank(sec) { 0pt } else { 10pt }
  band(14pt + sec-h + (if sc.len() == 0 { 0pt } else { 1pt }), (
    el(0pt, 0pt, 250pt, 12pt, get("name", from: r), stretch: true),
    leader(r),
    ..slots(r),
    if not blank(sec) { el(12pt, 12pt, 392pt, 10pt, sec, size: 8pt, style: "italic", stretch: true, float: true) },
    if sc.len() > 0 { el(0pt, 12pt + sec-h, 561pt, 1pt, sc-box, kind: "box", stretch: true, float: true) },
  ))
}
#let article-row(r) = {
  let sec = n("name_secondary", from: r)
  band(if blank(sec) { 13pt } else { 23pt }, (
    el(0pt, 0pt, 250pt, 12pt, get("name", from: r), stretch: true),
    el(256pt, 0pt, 64pt, 12pt, amount(n("amount", from: r)), ha: right),
    if n("amount", from: r) != none { el(324pt, 0pt, 67pt, 12pt, currency
      + (if n("unit", from: r) != none { " / " + get("unit", from: r) } else { "" })) },
    if not blank(sec) { el(12pt, 12pt, 392pt, 10pt, sec, size: 8pt, style: "italic", stretch: true, float: true) },
  ))
}

// detail-Band (68), an den Unterberichten geteilt. Leere Abschnitte und
// leere Unterberichte lassen ihre Zeilen wegfallen (isRemoveLineWhenBlank).
#let count(key) = int(get("counts." + key, from: L, fallback: 0))
#let cats = get("calibration", from: L, fallback: ())
#let srvs = get("services", from: L, fallback: ())
#let arts = get("articles", from: L, fallback: ())
#band(24pt, (
  if count("categories") > 0 { section(8pt, 255pt, "section_calibration", "Kalibrierpreise") },
  ..slot-labels(0pt, 22pt, count("categories")),
))
#for r in cats { fit(25pt); category-row(r) }
#band(if count("services") > 0 { 19pt } else { 1pt }, if count("services") > 0 { (
  section(3pt, 255pt, "section_services", "Zusatzleistungen"),
  ..slot-labels(1pt, 18pt, count("services")),
) } else { () })
#for r in srvs { fit(25pt); service-row(r) }
#band(if count("articles") > 0 { 19pt } else { 5pt }, if count("articles") > 0 { (
  section(3pt, 404pt, "section_articles", "Standardartikel"),
) } else { () })
// Weggefallene Zeilen darüber (leere Abschnitte, leere Unterberichte) bleiben
// auf der ersten Seite der Artikel unten frei.
#reserve-here((if cats.len() == 0 { 1pt } else { 0pt })
  + (if count("services") == 0 { 19pt } else if srvs.len() == 0 { 1pt } else { 0pt }))
#for r in arts { fit(23pt); article-row(r) }
#band(3pt, ())

// summary-Band (54): Konditionen mit Aufschlägen, Hinweis auf gekürzte Kalibrierarten.
#let surcharges = get("surcharges", from: L, fallback: ())
#band(if surcharges.len() > 0 { 20pt } else { 21pt }, (
  hline(0pt, 4pt, 561pt),
  label(0pt, 8pt, 300pt, 11pt, styled("conditions", "Konditionen")),
))
#for x in surcharges {
  fit(11pt)
  band(11pt, (el(0pt, 0pt, 561pt, 10pt, (if n("reference_id", from: x) == none { "" } else { get("reference_id", from: x) })
    + " " + signed(n("value", from: x)) + (if get("mode", from: x) == "absolute" { " " + currency } else { " %" })
    + (if n("price_class_label", from: x) != none { " (" + get("price_class_label", from: x) + ")" } else { "" }),
    size: 7pt),))
}
#let truncated = get("complexities_truncated", from: L, fallback: false) == true
#band(if truncated { 33pt } else { 23pt }, (
  if truncated { el(0pt, 13pt, 561pt, 10pt, cap("truncated", "Weitere Kalibrierarten sind gepflegt, aber auf diesem Dokument nicht abgebildet. Die vollständige Aufstellung liefert der CSV-Export.")
    + (if cap2("truncated") == none { "" } else { "\n" + cap2("truncated") }), size: 7pt, style: "italic", stretch: true) },
))
