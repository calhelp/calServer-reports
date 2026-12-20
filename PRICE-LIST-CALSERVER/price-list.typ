// price-list.typ: die Abschnitte einer Preisliste (Vertrag "price-list") als
// Bausteine für Vorlagen als Layout und den KI-Berichtseditor
// (ADR 2026-12-19, Bausteine). design.typ lädt die Datei nur, wenn ein
// Layout einen der Abschnitte nutzt:
//
//   price_calibration  Kalibrierpreise je Preisklasse, Ausnahmen je Gerätetyp
//   price_services     Zusatzleistungen mit Staffeln
//   price_articles     Standardartikel mit Einheit
//   price_conditions   Konditionen (Auf- und Abschläge)
//
// Jeder Abschnitt bringt seine Überschrift mit, ein- oder zweisprachig aus
// den Beschriftungen des Datensatzes (list.captions), und fällt weg, wenn
// seine Liste leer ist. Die Beträge stehen in vier Spalten (slot_1 bis
// slot_4), deren Lage sich nach der Breite des Inhalts richtet: rechts die
// Spalte für „abgel.“ und „geerbt“, davor die Beträge, links die
// Bezeichnungen. Parameter: Leader_style (gepunktete Führungslinie).
#import "jr.typ": *

#let _n(path, from) = get(path, from: from, fallback: none)
#let _blank(v) = v == none or str(v).trim() == ""
#let _cap(L, key, fallback) = { let v = _n("captions." + key, L); if v == none { fallback } else { v } }
#let _cap2(L, key) = _n("captions." + key + "_secondary", L)
// Beschriftung mit Zweitsprache: die zweite Sprache kursiv, nicht fett.
#let _styled(L, key, fallback, size: 8pt) = {
  let sec = _cap2(L, key)
  [#_cap(L, key, fallback)#if sec != none { text(weight: "regular", style: "italic", size: size, " / " + sec) }]
}
#let _joined(L, key, fallback, sep: " / ") = _cap(L, key, fallback) + (if _cap2(L, key) == none { "" } else { sep + _cap2(L, key) })
#let _amount(v) = if v == none { "" } else { fmt-num(v, min-dec: 2) }
#let _signed(v) = if v == none { "" } else { (if float(v) >= 0 { "+" } else { "" }) + fmt-num(v) }

// Raster der Betragsspalten für eine Inhaltsbreite w: vier Spalten zu
// 54 pt im Abstand von 57 pt, rechts davon 34 pt für die Vermerke.
#let _grid(w) = {
  let mark-w = 30pt
  let slot-w = 54pt
  let pitch = 57pt
  let last = w - mark-w - 4pt - slot-w
  let slots = range(4).map(i => last - (3 - i) * pitch)
  (w: w, slot-w: slot-w, pitch: pitch, slots: slots, mark-x: w - mark-w, mark-w: mark-w,
    name-end: slots.at(0) - 6pt)
}

#let _leaders() = param("Leader_style", fallback: "dots") != "none"
#let _slots(g, row, size: 9pt, h: 12pt) = range(4).map(i =>
  el(g.slots.at(i), 0pt, g.slot-w, h, _amount(_n("slot_" + str(i + 1), row)), size: size, ha: right))
// Die Führungslinie endet vor dem ersten Betrag der Zeile.
#let _leader(g, row) = {
  let first = range(1, 5).find(i => _n("slot_" + str(i), row) != none)
  if _leaders() and first != none and first >= 2 {
    el(g.name-end + 2pt, 8pt, g.pitch * (first - 1), 0pt, none, kind: "line",
      stroke: (paint: rgb("#B8B8B8"), thickness: 0.5pt, dash: "dotted"))
  }
}
// Kopf eines Abschnitts: Überschrift links, Spaltenköpfe über den Beträgen.
// Alle Spaltenköpfe sind so hoch wie der längste und stehen unten bündig
// mit der Überschrift.
#let _head(L, g, key, fallback, labels: true) = context {
  let names = if labels { range(4).map(i => get("slot_" + str(i + 1) + "_label", from: L, fallback: "")) } else { () }
  let tall = calc.max(22pt, ..names.filter(l => l != "").map(l =>
    measure(box(width: g.slot-w, jr(7pt, l, weight: "bold"))).height))
  band(tall + 2pt, (
    el(0pt, tall - 14pt, g.name-end, 14pt, _styled(L, key, fallback, size: 9pt), size: 11pt, weight: "bold"),
    ..names.enumerate().map(((i, l)) => if l != "" {
      el(g.slots.at(i), 0pt, g.slot-w, tall, l, size: 7pt, weight: "bold", ha: right, va: bottom)
    }),
  ))
}

// „auf Anfrage“ in der gedruckten Sprache; list.captions.on_request gewinnt,
// sobald der Datensatz es liefert.
#let _on-request(L) = {
  let mode = _n("language.mode", L)
  let code(key) = lower(str(get("language." + key, from: L, fallback: "de")))
  let word(c) = if c.starts-with("en") { "on request" } else { "auf Anfrage" }
  let primary = if mode == "secondary" { code("secondary") } else { code("primary") }
  let main = _cap(L, "on_request", word(primary))
  let sec = if _cap2(L, "on_request") != none { _cap2(L, "on_request") }
    else if mode == "both" { word(code("secondary")) }
  main + (if sec == none or sec == main { "" } else { " / " + sec })
}

// Kalibrierpreise: Preisklasse (Ebene 0 fett), Ausnahmen je Gerätetyp
// darunter; eine Preisklasse ohne Betrag und ohne Ausnahmen steht als
// „auf Anfrage“ statt als leere Zeile.
#let price-calibration(L, width) = {
  let g = _grid(width)
  let rows = get("calibration", from: L, fallback: ())
  if type(rows) != array or rows.len() == 0 { return [] }
  let block-slot = calc.clamp(int(get("amount_block_slot", from: L, fallback: 4)), 1, 4)
  let derived-cap = _joined(L, "derived", "abgel.", sep: "\n")
  let inherited-cap = _joined(L, "inherited", "geerbt", sep: "\n")
  let sub-x = 60pt
  let row(r) = {
    let top = _n("depth", r) != none and int(_n("depth", r)) == 0
    let sec = _n("name_secondary", r)
    let exc = get("exceptions", from: r, fallback: ())
    let derived = get("derived", from: r, fallback: false) == true
    let inherited = _n("inherited_from.name", r) != none
    let no-price = not top and exc.len() == 0 and range(4).all(i => _n("slot_" + str(i + 1), r) == none)
    let exc-box = stack(..exc.map(x => band(12pt, (
      el(sub-x + 8pt, 0pt, 8pt, 11pt, "↳", size: 8pt),
      el(sub-x + 18pt, 0pt, g.name-end - sub-x - 18pt, 11pt, get("type_label", from: x), size: 8pt, stretch: true),
      .._slots(g, x, size: 8pt, h: 11pt),
    ))))
    let sec-h = if _blank(sec) { 0pt } else { 10pt }
    band(14pt + sec-h + (if exc.len() == 0 { 0pt } else { 1pt }), (
      el(0pt, 0pt, if top { sub-x - 16pt } else { sub-x - 4pt }, 12pt, get("number", from: r),
        ..if top { (weight: "bold",) } else { (size: 8pt,) }),
      if top { el(sub-x - 12pt, 0pt, g.name-end - sub-x + 12pt, 12pt, get("name", from: r), weight: "bold", stretch: true) }
      else { el(sub-x, 0pt, g.name-end - sub-x, 12pt, get("name", from: r), stretch: true) },
      _leader(g, r),
      .._slots(g, r),
      el(g.mark-x, 0pt, g.mark-w, 12pt, (if derived { derived-cap } else { "" })
        + (if inherited { (if derived { "\n" } else { "" }) + inherited-cap } else { "" }), size: 6pt, ha: right, stretch: true),
      if no-price { el(g.slots.at(0), 0pt, g.pitch * (block-slot - 1) + g.slot-w, 12pt, _on-request(L), size: 8pt,
        style: "italic", ha: right) },
      if not _blank(sec) { el(sub-x, 12pt, g.name-end - sub-x, 10pt, sec, size: 8pt, style: "italic", stretch: true, float: true) },
      if exc.len() > 0 { el(0pt, 12pt + sec-h, g.w, 1pt, exc-box, kind: "box", stretch: true, float: true) },
    ))
  }
  _head(L, g, "section_calibration", "Kalibrierpreise")
  // Eine Preisklasse der Ebene 0 bleibt mit ihrer ersten Zeile zusammen.
  for r in rows { fit(if _n("depth", r) != none and int(_n("depth", r)) == 0 { 50pt } else { 25pt }); row(r) }
}

// Zusatzleistungen mit Staffeln („ab 5: −10 %“).
#let price-services(L, width) = {
  let g = _grid(width)
  let rows = get("services", from: L, fallback: ())
  if type(rows) != array or rows.len() == 0 { return [] }
  let currency = get("currency", from: L)
  let from-cap = _joined(L, "scale_from", "ab")
  let row(r) = {
    let sec = _n("name_secondary", r)
    let sc = get("scales", from: r, fallback: ())
    let sc-box = stack(..sc.map(x => band(11pt, (
      el(24pt, 0pt, g.mark-x - 24pt, 10pt, from-cap + " " + fmt-num(_n("min_quantity", x)) + ": "
        + (if _n("price", x) != none { _amount(_n("price", x)) + " " + currency }
          else if _n("discount", x) != none { "−" + fmt-num(_n("discount", x)) + " %" } else { "" }),
        size: 7pt, style: "italic"),
    ))))
    let sec-h = if _blank(sec) { 0pt } else { 10pt }
    band(14pt + sec-h + (if sc.len() == 0 { 0pt } else { 1pt }), (
      el(0pt, 0pt, g.name-end, 12pt, get("name", from: r), stretch: true),
      _leader(g, r),
      .._slots(g, r),
      if not _blank(sec) { el(12pt, 12pt, g.name-end - 12pt, 10pt, sec, size: 8pt, style: "italic", stretch: true, float: true) },
      if sc.len() > 0 { el(0pt, 12pt + sec-h, g.w, 1pt, sc-box, kind: "box", stretch: true, float: true) },
    ))
  }
  _head(L, g, "section_services", "Zusatzleistungen")
  for r in rows { fit(25pt); row(r) }
}

// Standardartikel: Betrag in der ersten Betragsspalte, daneben Währung
// und Einheit.
#let price-articles(L, width) = {
  let g = _grid(width)
  let rows = get("articles", from: L, fallback: ())
  if type(rows) != array or rows.len() == 0 { return [] }
  let currency = get("currency", from: L)
  let row(r) = {
    let sec = _n("name_secondary", r)
    band(if _blank(sec) { 13pt } else { 23pt }, (
      el(0pt, 0pt, g.name-end, 12pt, get("name", from: r), stretch: true),
      el(g.slots.at(0), 0pt, g.slot-w, 12pt, _amount(_n("amount", r)), ha: right),
      if _n("amount", r) != none { el(g.slots.at(1) - 1pt, 0pt, g.pitch + g.slot-w, 12pt, currency
        + (if _n("unit", r) != none { " / " + get("unit", from: r) } else { "" })) },
      if not _blank(sec) { el(12pt, 12pt, g.name-end - 12pt, 10pt, sec, size: 8pt, style: "italic", stretch: true, float: true) },
    ))
  }
  _head(L, g, "section_articles", "Standardartikel", labels: false)
  for r in rows { fit(23pt); row(r) }
}

// Konditionen: je Auf- oder Abschlag eine Zeile mit Bezug, Wert und
// Preisklasse, unter einer Linie.
#let price-conditions(L, width) = {
  let rows = get("surcharges", from: L, fallback: ())
  if type(rows) != array or rows.len() == 0 { return [] }
  let currency = get("currency", from: L)
  band(20pt, (
    hline(0pt, 4pt, width, stroke: 0.5pt),
    el(0pt, 8pt, width, 11pt, _styled(L, "conditions", "Konditionen"), size: 8pt, weight: "bold"),
  ))
  for x in rows {
    fit(11pt)
    band(11pt, (el(0pt, 0pt, width, 10pt, (if _n("reference_id", x) == none { "" } else { get("reference_id", from: x) })
      + " " + _signed(_n("value", x)) + (if get("mode", from: x) == "absolute" { " " + currency } else { " %" })
      + (if _n("price_class_label", x) != none { " (" + get("price_class_label", from: x) + ")" } else { "" }),
      size: 7pt),))
  }
}
