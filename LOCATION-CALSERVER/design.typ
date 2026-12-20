// design.typ: setzt ein Layout des KI-Berichtseditors (layout.json, Format
// "calserver.report-layout" Version 1) mit den Bausteinen aus jr.typ.
//
// Das Layout ist Daten, kein Programm: Bänder mit Elementen an festen
// Stellen, Tabellen über eine Liste des Datensatzes, Kopf- und Fußband je
// Seite. Was hier nicht gedeutet wird, kann ein Layout nicht auslösen.
//
// Bausteine (ADR 2026-12-19, Bausteine): Anschrift, Barcode und QR-Code,
// Kalibriermarke, Stempelfeld als Elemente, die Ergebnistabelle und die
// Abschnitte einer Preisliste als Abschnitt, Falz- und Lochmarken an der
// Seite. Ihr Typst kommt aus der Bibliothek (codes.typ, kalibriermarke.typ,
// results.typ, price-list.typ, vendor/tiaoma)
// und wird nur geladen, wenn ein Layout den Baustein nutzt: das Paket
// bringt nur mit, was es braucht.
//
// Vorschau im Editor: mit dem Parameter Design_preview = "1" trägt jedes
// Element einen Bereich <param-area> mit seiner id; der report-runner meldet
// die Lage nach dem Umbruch, der Editor legt dort einen Rahmen hin. Ohne
// den Parameter (jeder gedruckte Bericht) tragen nur Elemente einen
// Bereich, die einen Parameter drucken, wie in den Standardberichten.
#import "jr.typ": *

#let L = json("layout.json")
#let design-preview = param("Design_preview") == "1"
#let _currency = L.at("currency", default: "€")

// Ein Wert des Datensatzes als Text. Listen und Objekte druckt ein Feld
// nie: dafür gibt es die Tabelle.
#let _scalar(v) = {
  if v == none { "" }
  else if type(v) == bool { if v { tr("Ja", "Yes") } else { tr("Nein", "No") } }
  else if type(v) in (array, dictionary) { "" }
  else { str(v) }
}
#let _numeric(s) = s.match(regex("^-?[0-9]+([.,][0-9]+)?$")) != none
#let _fmt(v, f) = {
  let s = _scalar(v)
  if s == "" or f == none { s }
  else if f == "date" { iso-date(s) }
  else if f == "upper" { upper(s) }
  // Monat eines ISO-Datums (2026-06), wie Kalibriermarke und Aufkleber.
  else if f == "month" { if s.match(regex("^[0-9]{4}-[0-9]{2}")) != none { s.slice(0, 7) } else { "" } }
  // Erstes Wort (Akkreditierungszeichen ohne Zusatz).
  else if f == "first_word" { s.trim().split(regex("\\s+")).at(0) }
  // Zeilenumbruch, wo der Text "\n" oder "/n" trägt (Zeichen der
  // Akkreditierung auf zwei Zeilen).
  else if f == "lines" { s.replace("/n", "\n").replace("\\n", "\n").trim() }
  else if f == "time" {
    // Uhrzeit (HH:MM) aus "08:30:00" oder einem ISO-Zeitpunkt.
    let t = if s.contains("T") { s.split("T").at(1) } else if s.len() > 11 and s.at(10) == " " { s.slice(11) } else { s }
    if t.match(regex("^[0-9]{2}:[0-9]{2}")) != none { t.slice(0, 5) } else { s }
  }
  else if not _numeric(s) { s }
  else if f == "number" { fmt-num(s) }
  else if f == "integer" { fmt-num(s, max-dec: 0) }
  else if f == "money" { fmt-num(s, min-dec: 2) + " " + _currency }
  else if f == "percent" { fmt-num(s) + " %" }
  else if f == "signed" { (if float(s.replace(",", ".")) >= 0 { "+" } else { "" }) + fmt-num(s) }
  else { s }
}

// Ein Stück Inhalt: fester Text, Feld des Datensatzes, Parameter, Seitenzahl.
// Ein Feld kann Text davor (prefix) und danach (suffix) tragen, der nur
// steht, wenn das Feld etwas hat („USt-IdNr. “ vor einer leeren Nummer
// fällt weg), und einen Trenner (sep), der nur zwischen zwei gedruckten
// Stücken steht (" · " in einer Zeile mit Angaben, die fehlen können).
// Ein Stück kann einen eigenen Schnitt tragen (style, weight): die zweite
// Sprache kursiv neben der ersten.
#let _plain(p, from) = {
  if "text" in p { p.text }
  else if "field" in p {
    let v = _fmt(get(p.field, from: from, fallback: none), p.at("format", default: none))
    if v == "" { "" } else { p.at("prefix", default: "") + v + p.at("suffix", default: "") }
  }
  else if "param" in p { param(p.param) }
  else if "page" in p { if p.page == "total" { page-total() } else { page-no() } }
  else { "" }
}
#let _piece(p, from) = {
  let v = _plain(p, from)
  let look = (:)
  if "style" in p { look.insert("style", p.style) }
  if "weight" in p { look.insert("weight", p.weight) }
  if v == "" or look.len() == 0 { v } else { text(..look, v) }
}
#let _body(pieces, from) = {
  let parts = ()
  for p in pieces {
    let v = _piece(p, from)
    if v == "" { continue }
    if "sep" in p and "field" in p and parts.len() > 0 { parts.push(p.sep) }
    parts.push(v)
  }
  if parts.len() == 0 { "" } else { parts.join() }
}

// Eine Regel über ein Feld oder einen Parameter. Eine Liste gilt als
// vorhanden, wenn sie Zeilen hat.
// Ja/Nein-Felder gelten als vorhanden, wenn sie ja sind ("1"), und als
// leer, wenn nein; ein Vergleich mit "value_field" nimmt ein zweites Feld
// (etwa: Lieferadresse weicht vom Kunden ab). Ist "value" eine Liste, heißt
// equals „eins davon“ und not_equals „keins davon“.
#let _rule-value(raw) = {
  if type(raw) == bool { if raw { "1" } else { "" } }
  else if type(raw) == array { if raw.len() > 0 { "1" } else { "" } }
  else { _scalar(raw) }
}
#let _rule(s, from) = {
  let v = if "param" in s { param(s.param) }
    else if "field" in s { _rule-value(get(s.field, from: from, fallback: none)) }
    else { "" }
  let raw = s.at("value", default: "")
  let targets = if "value_field" in s { (_rule-value(get(s.value_field, from: from, fallback: none)),) }
    else if type(raw) == array { raw.map(str) } else { (str(raw),) }
  let mode = s.at("is", default: "present")
  if mode == "empty" { v == "" } else if mode == "equals" { v in targets } else if mode == "not_equals" { v not in targets } else { v != "" }
}

// Sichtbarkeit: ohne Regel immer; sonst nach einer Regel oder nach einer
// Liste von Regeln, die alle gelten müssen.
#let _shown(e, from) = {
  let s = e.at("show", default: none)
  if s == none { true } else if type(s) == array { s.all(r => _rule(r, from)) } else { _rule(s, from) }
}

// Hervorhebung: die erste Regel, die gilt, setzt Farbe, Schnitt oder
// Stil (etwa ein Ergebnis „nicht in Ordnung“ rot und fett).
#let _highlight(e, from) = {
  let hit = e.at("highlight", default: ()).find(h => _rule(h, from))
  if hit == none { return (:) }
  let out = (:)
  if "color" in hit { out.insert("fill", rgb(hit.color)) }
  if "weight" in hit { out.insert("weight", hit.weight) }
  if "style" in hit { out.insert("style", hit.style) }
  out
}

#let _ha(e) = {
  let a = e.at("align", default: "left")
  if a == "right" { right } else if a == "center" { center } else { left }
}
#let _va(e) = {
  let a = e.at("valign", default: "top")
  if a == "middle" { horizon } else if a == "bottom" { bottom } else { top }
}
#let _color(e, key, fallback) = {
  let c = e.at(key, default: none)
  if c == none or c == "" { fallback } else { rgb(c) }
}
#let _mark(e) = {
  if design-preview { return (e.id,) }
  let names = e.at("content", default: ()).filter(p => "param" in p).map(p => p.param)
  if names.len() > 0 { names } else { none }
}

// ── Bausteine ──

// Ein Teil eines Objekts im Datensatz als Text, etwa customer.street.
#let _part(base, key, from) = _scalar(get(base + "." + key, from: from, fallback: none)).trim()

// Anschrift nach DIN 5008: fehlende Zeilen rücken auf, darüber die
// Rücksendeangabe des Absenders. Im Anschriftfeld (ab 42 mm Höhe) steht sie
// am Fuß der Zusatz- und Vermerkzone (17,7 mm), die Anschrift darunter.
// Der Absender kommt aus einem Objekt des Datensatzes oder, mit sender
// "@parameters", aus den Parametern Company_* (Leih- und Versandschein).
#let _address(o, from, w, h) = {
  let src = o.at("source", default: "customer")
  let contact = if not o.at("contact", default: true) { "" }
    else if o.at("contact_field", default: "") != "" { _scalar(get(o.contact_field, from: from, fallback: none)).trim() }
    else { or-else(_part(src, "contact.name", from), or-else(_part(src, "contact_person", from), _part(src, "contact_name", from))) }
  let lines = (_part(src, "name", from), contact, _part(src, "street", from),
    (_part(src, "zip", from) + " " + _part(src, "city", from)).trim())
  let sender = o.at("sender", default: "")
  let by-param = sender == "@parameters"
  let mine(key) = if by-param { str(param("Company_" + key)).trim() } else { _part(sender, key, from) }
  let country = _part(src, "country", from)
  let rule = o.at("country", default: "auto")
  let home = if sender != "" { mine("country") } else { "" }
  let show-country = country != "" and (rule == "always" or (rule == "auto" and home != "" and lower(country) != lower(home)))
  let lines = (..lines, if show-country { country } else { "" }).filter(l => l != "")
  let back = if sender == "" { "" } else {
    or-else(mine("sender_line"), (mine("name"), mine("street"),
      (mine("zip") + " " + mine("city")).trim()).filter(l => l != "").join(" · "))
  }
  let din = h >= 119pt
  let zone = if din { 17.7mm } else { 0pt }
  box(width: w, height: h, {
    if back != "" {
      place(top + left, dy: if din { zone - 9pt } else { 0pt }, box(width: w, jr(6pt, back)))
    }
    place(top + left, dy: if din { zone } else if back != "" { 11pt } else { 0pt },
      box(width: w, jr(10pt, lines.join("\n"))))
  })
}

// Barcode oder QR-Code über einem Feld (tiaoma, wie die Etiketten). Die
// Codeart kann aus dem Datensatz kommen (code_field, etwa barcode.type aus
// den Barcode-Einstellungen des Mandanten); fehlt sie dort, gilt code, und
// eine abgeschaltete (disable) oder hier unbekannte Codeart druckt keinen
// Code. ecc: Fehlerkorrektur des QR-Codes (L, M, Q, H).
#let _barcode(o, from, w, h) = {
  import "codes.typ": qr-box, dm-box, linear-box
  import "vendor/tiaoma/lib.typ": code128, code39
  let v = _scalar(get(o.at("field", default: ""), from: from, fallback: none)).trim()
  if v == "" { return [] }
  let code = o.at("code", default: "qr")
  if "code_field" in o {
    let named = lower(_scalar(get(o.code_field, from: from, fallback: none)).trim())
    let named = if named == "qrcode" { "qr" } else { named }
    if named in ("qr", "datamatrix", "code128", "code39") { code = named } else if named != "" { return [] }
  }
  let ecc = (L: 1, M: 2, Q: 3, H: 4).at(o.at("ecc", default: "L"), default: 1)
  if code == "qr" { qr-box(v, calc.min(w, h), ecc: ecc) }
  else if code == "datamatrix" { dm-box(v, calc.min(w, h)) }
  else {
    let kind = if code == "code39" { code39 } else { code128 }
    if o.at("text", default: true) { linear-box(kind, v, w, calc.max(h - 10pt, 4pt), 7pt) }
    else { kind(v, options: (show-hrt: false, whitespace-width: 10), width: w, height: h, fit: "stretch") }
  }
}

// DAkkS-Kalibriermarke wie auf dem Kalibrierschein der Bibliothek, mit
// denselben Parametern; verkleinert sich in ihren Rahmen.
#let _calmark(o, from, w, h) = {
  import "kalibriermarke.typ": dakks-mark
  let g(path) = _scalar(get(path, from: from, fallback: none)).trim()
  let own = str(param("MarkNumber1")).trim()
  let line1 = if own != "" { own.split(regex("\s+")).first() } else { g("calibration.certificate_display") }
  let line2 = html(param("MarkNumber2", fallback: "D-K-<br>YYYYY-ZZ-N").replace("\n", "<br>").replace("\\n", "<br>"))
  let ym(s) = if s.len() >= 7 { s.slice(0, 7) } else { "" }
  let next = if on("CalibrationMarkNextCalibration", fallback: "N") and ym(g("calibration.next_calibration_date")) != "" {
    ym(g("calibration.next_calibration_date"))
  }
  let symbol = {
    let v = lower(param("CalibrationMarkSymbol", fallback: "color"))
    if v in ("color", "black", "none") { v } else { "color" }
  }
  let qr = {
    let v = lower(param("CalibrationMarkQr", fallback: "none"))
    let value = if v == "asset_number" { g("device.asset_number") } else if v == "device_link" { g("qr.url") } else { "" }
    if value != "" { value }
  }
  let form = if o.at("form", default: "horizontal") == "vertical" { "vertical" } else { "horizontal" }
  let mark = dakks-mark(html(line1), line2, g("calibration.calibration_month"), next: next, qr: qr, form: form,
    symbol: symbol, labels: (tr("Kalibrierdatum", "Calibration date"), tr("Nächste Kalibrierung", "Next calibration")),
    s: if form == "vertical" { 0.5pt } else { 0.6pt })
  context {
    let m = measure(mark)
    let f = calc.min(1.0, w / calc.max(m.width, 0.01pt), h / calc.max(m.height, 0.01pt))
    box(width: w, height: h, align(left + top, scale(f * 100%, origin: top + left, reflow: true, mark)))
  }
}

// Stempelfeld: Platz für Stempel und Unterschrift, unten Linie und Hinweis.
#let _stamp(o, w, h) = {
  let caption = str(o.at("caption", default: "")).trim()
  let caption = if caption == "" { tr("Datum, Unterschrift, Stempel", "Date, signature, stamp") } else { caption }
  box(width: w, height: h, {
    if o.at("frame", default: false) {
      place(top + left, rect(width: w, height: calc.max(h - 12pt, 1pt), stroke: 0.5pt + luma(140)))
    }
    place(bottom + left, dy: -11pt, line(length: w, stroke: 0.5pt))
    place(bottom + left, box(width: w, height: 9pt, jr(7pt, caption)))
  })
}

// Zusatzfelder eines Belegs (document.custom_fields_list): welche oben im
// Informationsblock und welche unten stehen, in welcher Reihenfolge, sagen
// die Parameter Info_fields_top und Info_fields_bottom. Ein Eintrag ist ein
// Feldname (Beschriftung) oder Feldcode (key), je Zeile oder durch Komma
// oder Semikolon getrennt; "*" steht für alle Felder, die keine Liste
// ausdrücklich nennt, "-" für keine. Vorgabe: nichts oben, alles unten.
#let _cf-norm(t) = lower(str(t).trim().trim(":", at: end).trim())
#let _cf-tokens(name, fallback) = str(param(name, fallback: fallback)).split(regex("[\n,;]")).map(_cf-norm).filter(t => t != "")
#let _custom-fields(o, from, w) = {
  let all = get("document.custom_fields_list", from: from, fallback: ())
  // Ein leeres Zusatzfeld druckt der Beleg nie.
  let all = if type(all) == array {
    all.filter(f => type(f) == dictionary and _scalar(get("value", from: f, fallback: none)).trim() != "")
  } else { () }
  let top = _cf-tokens("Info_fields_top", "")
  let bottom = _cf-tokens("Info_fields_bottom", "*")
  let matches(f, t) = _cf-norm(get("key", from: f)) == t or _cf-norm(get("label", from: f)) == t
  let named = all.filter(f => (top + bottom).any(t => t not in ("*", "-") and matches(f, t)))
  let pick(toks, rest) = {
    if "-" in toks { return () }
    let out = ()
    for t in toks {
      for f in (if t == "*" { rest } else { all.filter(f => matches(f, t)) }) { if f not in out { out.push(f) } }
    }
    out
  }
  let upper-rows = pick(top, all.filter(f => f not in named))
  let rows = if o.at("place", default: "bottom") == "top" { upper-rows }
    else { pick(bottom, all.filter(f => f not in named and f not in upper-rows)).filter(f => f not in upper-rows) }
  let lw = calc.min(o.at("label_w", default: 85) * 1pt, w)
  // Ein Datum (ISO) wie die übrigen Daten des Belegs.
  let value(f) = {
    let v = get("value", from: f)
    if type(v) == str and v.match(regex("^[0-9]{4}-[0-9]{2}-[0-9]{2}$")) != none { iso-date(v) } else { _scalar(v) }
  }
  // Zeilen wie die des Informationsblocks (13 pt); eine lange Bezeichnung
  // oder ein langer Wert bricht um, und die Zeile wächst.
  let cell(width, body) = block(width: width, inset: (bottom: 2.5pt, right: 4pt), body)
  block(width: w, grid(columns: (lw, w - lw),
    ..rows.map(f => (cell(lw, jr(8pt, get("label", from: f), weight: "bold")),
      cell(w - lw, jr(9pt, value(f))))).flatten()))
}

// Parameter, die ein Baustein prägt: im gedruckten Bericht der Rahmen für
// den Parameter-Editor am Dokument, in der Vorschau des Editors die id.
#let _block-params = (
  calmark: ("MarkNumber1", "MarkNumber2", "CalibrationMarkSymbol", "CalibrationMarkNextCalibration", "CalibrationMarkQr"),
  custom_fields: ("Info_fields_top", "Info_fields_bottom"),
)
#let _block(e, from) = {
  let o = e.at("options", default: (:))
  let (x, y, w, h) = (e.x * 1pt, e.y * 1pt, e.w * 1pt, e.h * 1pt)
  let body = if e.block == "address" { _address(o, from, w, h) }
    else if e.block == "barcode" { _barcode(o, from, w, h) }
    else if e.block == "calmark" { _calmark(o, from, w, h) }
    else if e.block == "stamp" { _stamp(o, w, h) }
    else if e.block == "custom_fields" { _custom-fields(o, from, w) }
    else { [] }
  let names = if e.block == "address" and o.at("sender", default: "") == "@parameters" {
    ("Company_sender_line", "Company_name", "Company_street", "Company_zip", "Company_city", "Company_country")
  } else { _block-params.at(e.block, default: ()) }
  // Die Zusatzfelder wachsen mit ihrer Zahl; was darunter liegt und
  // float trägt, rückt nach.
  el(x, y, w, h, body, kind: "box", float: e.at("float", default: false), stretch: e.block == "custom_fields",
    param: if design-preview { (e.id,) } else if names.len() > 0 { names })
}

// Ergebnistabelle des Kalibrierscheins als Abschnitt (results.typ), mit
// den Parametern der Bibliothek für Variante, Kopf und Schlusszeile.
#let _results(s, from) = {
  import "results.typ": results-table
  let rows = get("results", from: from, fallback: ())
  let rows = if type(rows) == array { rows } else { () }
  let note = str(param("Results_end_note", fallback: "")).trim()
  block(width: 100%, above: 0pt, below: 0pt, breakable: true, {
    let names = if design-preview { (s.id,) } else { ("MeasurementDetails", "ModernResultsHeader", "Results_end_note") }
    param-mark(names, 535pt, 40pt)
    results-table(rows, variant: param("MeasurementDetails", fallback: "1"),
      modern: upper(param("ModernResultsHeader", fallback: "Y")) != "N")
    if note != "" { block(above: 8pt, below: 0pt, width: 100%, align(center, jr(8pt, note))) }
  })
}

// Abschnitte einer Preisliste (price-list.typ) über die Liste list des
// Datensatzes; die Betragsspalten richten sich nach der Inhaltsbreite.
#let _price-blocks = ("price_calibration", "price_services", "price_articles", "price_conditions")
#let _price(s, from, width) = {
  import "price-list.typ": price-calibration, price-services, price-articles, price-conditions
  let L = get("list", from: from, fallback: (:))
  let L = if type(L) == dictionary { L } else { (:) }
  let body = if s.block == "price_calibration" { price-calibration(L, width) }
    else if s.block == "price_services" { price-services(L, width) }
    else if s.block == "price_articles" { price-articles(L, width) }
    else { price-conditions(L, width) }
  let names = if design-preview { (s.id,) } else if s.block in ("price_calibration", "price_services") { ("Leader_style",) } else { () }
  block(width: 100%, above: 0pt, below: 0pt, breakable: true, {
    if names.len() > 0 {
      context {
        let m = measure(block(width: width, body))
        param-mark(names, width, calc.max(1pt, calc.min(m.height, 720pt)))
      }
    }
    body
  })
}

// Falz- und Lochmarken nach DIN 5008 am linken Blattrand der ersten Seite:
// Falzmarken bei 105 und 210 mm, Lochmarke bei 148,5 mm. Der Hintergrund
// der Seite beginnt am Rand oben links, daher die Verschiebung.
#let _fold-marks(ml, mt) = {
  let mark(y, len) = place(top + left, dx: -ml + 3.5mm, dy: -mt + y, line(length: len, stroke: 0.5pt))
  mark(105mm, 8pt)
  mark(148.5mm, 14pt)
  mark(210mm, 8pt)
}

// Ein Element des Layouts als Element eines Bands (jr.typ: el).
#let _element(e, from) = {
  let (x, y, w) = (e.x * 1pt, e.y * 1pt, e.w * 1pt)
  let float = e.at("float", default: false)
  if e.type == "block" {
    _block(e, from)
  } else if e.type == "line" {
    let line = el(x, y, w, 0pt, none, kind: "line", float: float,
      stroke: e.at("stroke", default: 1) * 1pt + _color(e, "color", black))
    // Eine Linie hat keine Höhe: der Rahmen der Vorschau liegt um sie herum.
    if design-preview { (line, el(x, y - 3pt, w, 6pt, [], kind: "box", float: float, param: (e.id,))) } else { line }
  } else if e.type == "rect" {
    el(x, y, w, e.h * 1pt, none, kind: "rect", float: float, param: _mark(e),
      stroke: e.at("stroke", default: 1) * 1pt + _color(e, "color", black),
      fill: _color(e, "fill", none))
  } else {
    let size = e.at("size", default: 9) * 1pt
    let style = (weight: e.at("weight", default: "regular"), style: e.at("style", default: "normal"),
      fill: _color(e, "color", black)) + _highlight(e, from)
    let body = _body(e.at("content", default: ()), from)
    let role = e.at("role", default: "text")
    if role in ("h1", "h2") {
      // Überschrift im Dokumentbaum (PDF/UA), gesetzt wie jeder andere Text.
      el(x, y, w, e.h * 1pt, heading(level: if role == "h1" { 1 } else { 2 }, outlined: false, jr(size, body, ..style)),
        kind: "box", ha: _ha(e), va: _va(e), stretch: e.at("stretch", default: false), float: float, param: _mark(e))
    } else {
      // shrink: passt der Text nicht, wird die Schrift kleiner, bis er
      // passt (Aufkleber mit festem Feld).
      el(x, y, w, e.h * 1pt, body, size: size, ha: _ha(e), va: _va(e), stretch: e.at("stretch", default: false),
        scale-font: e.at("shrink", default: false), float: float, param: _mark(e), ..style)
    }
  }
}

// In der Vorschau meldet auch das Band seinen Rahmen: der Editor braucht
// ihn, um ein Element in ein anderes Band zu ziehen und die Bandhöhe an der
// Unterkante zu greifen. Kopf- und Fußband heißen wie ihr Platz.
// Wahlweise Zeilen schließen sich. Ausgeblendete Elemente einer Zeile
// (gleiche Lage und Höhe, aneinanderstoßend) bilden eine Lücke. Liegt auf
// ihrer Zeile nichts Gedrucktes, fällt die Zeile ganz weg, alles darunter
// rückt hoch und das Band wird kürzer (Jaspers isRemoveLineWhenBlank).
// Berührt nichts Gedrucktes die Lücke, rückt nur nach, was darunter in
// ihrer Breite liegt: die Zeilen des Informationsblocks neben dem
// Anschriftfeld. Steht etwas Gedrucktes in der Lücke oder daneben (die
// Rückfallzeile an derselben Stelle, die Bezeichnung vor einem leeren
// Wert), bleibt alles, wo es ist.
#let _collapse(elements, from, height) = {
  let tall(e) = if e.type == "line" { 0 } else { e.h }
  let shown = elements.filter(e => _shown(e, from))
  let hidden = elements.filter(e => e.type != "line" and e.h > 0 and not _shown(e, from))
  if hidden.len() == 0 { return (shown, height) }
  let gaps = ()
  for e in hidden.sorted(key: e => e.y * 10000 + e.x) {
    let k = gaps.position(g => calc.abs(g.y - e.y) < 0.5 and calc.abs(g.h - e.h) < 0.5 and e.x <= g.x1 + 1)
    if k == none { gaps.push((y: e.y, h: e.h, x0: e.x, x1: e.x + e.w)) } else {
      let g = gaps.at(k)
      gaps.at(k) = (y: g.y, h: g.h, x0: calc.min(g.x0, e.x), x1: calc.max(g.x1, e.x + e.w))
    }
  }
  let on-line(g, p) = if tall(p) == 0 { p.y >= g.y and p.y < g.y + g.h } else { p.y < g.y + g.h and p.y + tall(p) > g.y }
  let full = ()
  let column = ()
  for g in gaps {
    let line = shown.filter(p => on-line(g, p))
    if line.len() == 0 { full.push(g) }
    else if not line.any(p => p.x <= g.x1 + 1 and p.x + p.w >= g.x0 - 1) { column.push(g) }
  }
  // Ganze Zeilen als Vereinigung, damit zwei Lücken auf derselben Höhe
  // nicht doppelt zählen.
  let rows = ()
  for g in full.sorted(key: g => g.y) {
    if rows.len() > 0 and g.y < rows.at(-1).y1 { rows.at(-1) = (y0: rows.at(-1).y0, y1: calc.max(rows.at(-1).y1, g.y + g.h)) }
    else { rows.push((y0: g.y, y1: g.y + g.h)) }
  }
  let shift(e) = (rows.filter(r => e.y >= r.y1 - 0.5).map(r => r.y1 - r.y0).sum(default: 0)
    + column.filter(g => e.y >= g.y + g.h - 0.5 and e.x >= g.x0 - 0.5 and e.x + e.w <= g.x1 + 0.5).map(g => g.h).sum(default: 0))
  let moved = shown.map(e => { let d = shift(e); if d == 0 { e } else { e + (y: e.y - d) } })
  (moved, height - rows.map(r => r.y1 - r.y0).sum(default: 0))
}

#let _band(s, from, id: none) = {
  let (elements, height) = _collapse(s.at("elements", default: ()), from, s.height)
  band(height * 1pt, elements.map(e => _element(e, from)).flatten(),
    split: s.at("split", default: false),
    param: if design-preview { let name = if id != none { id } else { s.at("id", default: none) }; if name != none { (name,) } })
}

// Tabelle über eine Liste des Datensatzes; die Kopfzeile wiederholt sich
// auf jeder Seite.
#let _table(s, from) = {
  let rows = get(s.rows, from: from, fallback: ())
  let rows = if type(rows) == array { rows.filter(r => type(r) == dictionary) } else { () }
  let size = s.at("size", default: 9) * 1pt
  let head = s.at("header_size", default: 8) * 1pt
  let cell(c, body, sz, weight, ..style) = align(_ha(c), jr(sz, body, weight: weight, ..style))
  // Inhalt einer Zelle: Feld der Zeile, laufende Nummer oder ein leeres
  // Kästchen zum Abhaken.
  let value(c, r, i) = {
    let kind = c.at("kind", default: "field")
    if kind == "number" { cell(c, str(i + 1), size, "regular") }
    else if kind == "check" { align(_ha(c), box(width: 0.8 * size, height: 0.8 * size, stroke: 0.5pt, baseline: 0pt)) }
    else {
      let hl = _highlight(c, r)
      cell(c, _fmt(get(c.field, from: r, fallback: none), c.at("format", default: none)), size,
        hl.at("weight", default: "regular"), ..hl.pairs().filter(((k, v)) => k != "weight").to-dict())
    }
  }
  // Gruppen: wechselt der Wert des Gruppenfelds, steht vor der Zeile ein
  // Kopf über die ganze Breite (Abschnitte einer Prüfliste, Aufträge eines
  // Sammelbelegs).
  let group = s.at("group", default: none)
  // Eine Regel am Gruppenkopf fragt den Datensatz (nur Sammelrechnungen
  // gliedern nach Auftrag).
  let group = if group != none and _shown(group, from) { group } else { none }
  let group-fill = if group == none { none } else { _color(group, "fill", rgb("#EEEEEE")) }
  let lines = ()
  let last = none
  for (i, r) in rows.enumerate() {
    if group != none {
      let key = _scalar(get(group.field, from: r, fallback: none))
      if i == 0 or key != last {
        lines.push(table.cell(colspan: s.columns.len(), fill: group-fill,
          jr(head, _body(group.at("content", default: ()), r), weight: "bold")))
      }
      last = key
    }
    lines.push(s.columns.map(c => value(c, r, i)))
  }
  let body = table(
    columns: s.columns.map(c => c.w * 1pt),
    inset: (x: 2pt, y: s.at("row_padding", default: 2) * 1pt),
    stroke: none,
    table.header(..s.columns.map(c => cell(c, c.at("label", default: ""), head, "bold"))),
    ..if s.at("rule", default: true) { (table.hline(stroke: 0.5pt),) } else { () },
    ..lines.flatten(),
  )
  block(width: 100%, above: 0pt, below: 0pt, breakable: true, inset: (left: s.at("x", default: 0) * 1pt), {
    if design-preview {
      context {
        let m = measure(body)
        param-mark((s.id,), m.width, calc.min(m.height, 720pt))
      }
    }
    body
  })
}

#let _papers = (a4: (595, 842), a5: (420, 595), letter: (612, 792))
#let _page-size(p) = {
  let paper = p.at("paper", default: "a4")
  let (w, h) = if paper == "custom" { (p.width, p.height) } else { _papers.at(paper, default: (595, 842)) }
  if p.at("orientation", default: "portrait") == "landscape" and paper != "custom" { (h, w) } else { (w, h) }
}

#let render() = {
  let p = L.page
  let m = p.at("margin", default: (:))
  let (w, h) = _page-size(p)
  let first = records.at(0, default: (:))
  let first = if type(first) == dictionary { first } else { (:) }
  let t = L.at("title", default: (:))
  let title = t.at("text", default: "") + (if "field" in t { _scalar(get(t.field, from: first, fallback: none)) } else { "" })
  let hdr = L.at("header", default: none)
  let ftr = L.at("footer", default: none)
  let ml = m.at("left", default: 40) * 1pt
  let mt = m.at("top", default: 40) * 1pt
  let marks = p.at("fold_marks", default: false) == true and param("Show_fold_marks", fallback: "1") != "0"
  let width = (w - m.at("left", default: 40) - m.at("right", default: 40)) * 1pt
  show heading: it => it.body
  show: jr-page.with(
    width: w * 1pt, height: h * 1pt,
    left: ml, right: m.at("right", default: 40) * 1pt,
    top: mt, bottom: m.at("bottom", default: 40) * 1pt,
    back: if marks { n => if n == 1 { _fold-marks(ml, mt) } },
    header: if hdr != none { (hdr.height * 1pt, n => _band(hdr, first, id: "header")) },
    footer: if ftr != none { (ftr.height * 1pt, n => _band(ftr, first, id: "footer")) },
    title: if title.trim() != "" { title } else { param("title", fallback: tr("Bericht", "Report")) },
  )
  // Ein Lauf über mehrere Datensätze (Etikettenstapel): je Datensatz eine
  // neue Seite. Der Normalfall ist ein Datensatz.
  for (i, rec) in records.enumerate() {
    if type(rec) != dictionary { continue }
    if i > 0 { pagebreak() }
    for s in L.sections {
      if not _shown(s, rec) { continue }
      if s.type == "table" { _table(s, rec) }
      else if s.type == "block" {
        let b = s.at("block", default: "")
        if b == "results" { _results(s, rec) } else if b in _price-blocks { _price(s, rec, width) }
      }
      else { _band(s, rec) }
    }
  }
}
