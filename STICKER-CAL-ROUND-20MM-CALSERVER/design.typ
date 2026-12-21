// design.typ: setzt ein Layout des KI-Berichtseditors (layout.json, Format
// "calserver.report-layout" Version 1) mit den Bausteinen aus jr.typ.
//
// Das Layout ist Daten, kein Programm: Bänder mit Elementen an festen
// Stellen, Tabellen über eine Liste des Datensatzes, Kopf- und Fußband je
// Seite. Was hier nicht gedeutet wird, kann ein Layout nicht auslösen.
//
// Bausteine (ADR 2026-12-19, Bausteine): Anschrift, Barcode und QR-Code,
// Kalibriermarke, Stempelfeld, Logo, Seitenzahl, Textbausteine mit Bildern,
// Umgebungsbedingungen, Normale und Legende als Elemente, die
// Ergebnistabelle und die Abschnitte einer Preisliste als Abschnitt, Falz-
// und Lochmarken an der Seite. Ihr Typst kommt aus der Bibliothek
// (codes.typ, kalibriermarke.typ, results.typ, price-list.typ,
// certificate.typ, vendor/tiaoma)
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
// Sprache für Seitenzahl und Kalibriermarke: calServer setzt den Parameter
// Sprache ("Deutsch"/"Englisch") aus der Sprache des Vorgangs; ohne Wert
// entscheidet die Locale, nicht die Vorgabe eines Katalogs.
#let _de = {
  let s = (from-file + from-inputs).at("Sprache", default: none)
  if s != none and str(s) != "" { str(s) == "Deutsch" } else { de }
}
#let _tr(de-text, en-text) = if _de { de-text } else { en-text }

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
  // Monat eines ISO-Datums als Kürzel („Nov“, englisch „Nov“, „Mär“/„Mar“)
  // und das Jahr allein: runde Aufkleber „Kalibriert bis Nov 2027“.
  else if f == "month_short" {
    if s.match(regex("^[0-9]{4}-[0-9]{2}")) == none { "" } else {
      let m = int(s.slice(5, 7))
      if m < 1 or m > 12 { "" } else if _de {
        ("Jan", "Feb", "Mär", "Apr", "Mai", "Jun", "Jul", "Aug", "Sep", "Okt", "Nov", "Dez").at(m - 1)
      } else {
        ("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec").at(m - 1)
      }
    }
  }
  else if f == "year" { if s.match(regex("^[0-9]{4}")) != none { s.slice(0, 4) } else { "" } }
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

// Ein Messwert mit SI-Vorsatz und Einheit aus den Schwesterfeldern
// <feld>_p und <feld>_u (format quantity; Messwerte einer Kalibrierung:
// fixq, fixq_p, fixq_u), gesetzt wie auf dem Kalibrierschein: ein Komma
// zwischen Ziffern wird Punkt, ohm wird Ω, und ein Wert mit eigenem Text
// (">10 MOhm") bekommt keine zweite Einheit.
#let _quantity(path, from) = {
  let at(p) = _scalar(get(p, from: from, fallback: none)).trim()
  let v = at(path)
  if v == "" { return "" }
  let pu = at(path + "_p") + at(path + "_u")
  let dot = m => m.captures.at(0) + "." + m.captures.at(1)
  let shown = v.replace(regex("(\d),(\d)"), dot).replace(regex("(\d),(\d)"), dot)
  let rest = v.replace(regex("^[+-]?\d+([.,]\d+)?([eE][+-]?\d+)?"), "")
  let unit = if rest.match(regex("\p{L}")) != none or pu == "" { "" } else { " " + pu }
  (shown + unit).trim().replace(regex("(?i)ohm"), "Ω")
}

// Das Feld, das ein Stück oder eine Spalte druckt. Ist es leer, gilt ein
// Ersatzfeld (fallback): der Sollwert, den das Normal gemessen hat
// (sys_actual), wo keiner vorgegeben ist (fixq), wie auf dem Kalibrierschein.
#let _source(p, from) = {
  let fb = p.at("fallback", default: none)
  if fb == none or _scalar(get(p.field, from: from, fallback: none)).trim() != "" { p.field } else { fb }
}

// Eine Regel über ein Feld oder einen Parameter. Eine Liste gilt als
// vorhanden, wenn sie Zeilen hat.
// Ja/Nein-Felder gelten als vorhanden, wenn sie ja sind ("1"), und als
// leer, wenn nein; ein Vergleich mit "value_field" nimmt ein zweites Feld
// (etwa: Lieferadresse weicht vom Kunden ab). Ist "value" eine Liste, heißt
// equals „eins davon“ und not_equals „keins davon“. contains und
// not_contains fragen, ob der Text einen Wert enthält, ohne auf Groß- und
// Kleinschreibung zu achten („Messplatz Elektrik 1“ enthält „Messplatz“).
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
  if mode == "empty" { v == "" } else if mode == "equals" { v in targets } else if mode == "not_equals" { v not in targets }
  else if mode in ("contains", "not_contains") {
    let hit = targets.any(t => t != "" and lower(v).contains(lower(t)))
    if mode == "contains" { hit } else { not hit }
  }
  else { v != "" }
}

// Sichtbarkeit: ohne Regel immer; sonst nach einer Regel oder nach einer
// Liste von Regeln, die alle gelten müssen.
#let _shown(e, from) = {
  let s = e.at("show", default: none)
  if s == none { true } else if type(s) == array { s.all(r => _rule(r, from)) } else { _rule(s, from) }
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
    let f = p.at("format", default: none)
    let path = _source(p, from)
    let v = if f == "quantity" { _quantity(path, from) }
      else { _fmt(get(path, from: from, fallback: none), f) }
    if v == "" { "" } else { p.at("prefix", default: "") + v + p.at("suffix", default: "") }
  }
  else if "param" in p { _fmt(param(p.param), p.at("format", default: none)) }
  else if "page" in p { if p.page == "total" { page-total() } else { page-no() } }
  else { "" }
}
// Seite, auf der ein Abschnitt des Layouts beginnt („ab Seite {0}“); gibt
// es ihn nicht, die letzte Seite.
#let _section-page(id) = context {
  let hit = query(<layout-section>).filter(m => m.value == id)
  str(if hit.len() > 0 { hit.first().location().page() } else { counter(page).final().first() })
}
// Text mit Auszeichnung wie in den Textbausteinen (format html): Absatz,
// Umbruch, fett, kursiv, Listen; "\n" und "/n" brechen die Zeile um.
#let _markup(t) = html(t.replace("\\n", "<br>").replace("/n", "<br>"))
#let _piece(p, from) = {
  // Ein Stück mit eigener Regel steht nur, wenn sie gilt (Rückfalltext,
  // Fassung je Sprache).
  if not _shown(p, from) { return "" }
  let v = _plain(p, from)
  let markup = p.at("format", default: none) == "html"
  let v = if type(v) != str or v == "" { v }
    else if "page_of" in p and v.contains("{0}") {
      v.split("{0}").map(t => if markup { _markup(t) } else { t }).join(_section-page(p.page_of))
    }
    else if markup { _markup(v) } else { v }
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
// Fließtext: Absätze eine Zeile auseinander (Text mit Auszeichnung),
// Blocksatz (align justify).
#let _running(e) = e.at("content", default: ()).any(p => p.at("format", default: none) == "html")
#let _va(e) = {
  let a = e.at("valign", default: "top")
  if a == "middle" { horizon } else if a == "bottom" { bottom } else { top }
}
#let _color(e, key, fallback) = {
  let c = e.at(key, default: none)
  if c == none or c == "" { fallback } else { rgb(c) }
}
// Füllung eines Rahmens: aus dem Parameter fill_param (Farbe als #rrggbb,
// auch ohne #, etwa die Hintergrundfarbe eines Aufklebers je Jahr), sonst
// fill. Ein Wert, der keine Farbe ist, fällt auf fill zurück, statt den
// Bericht scheitern zu lassen.
#let _fill(e) = {
  let name = e.at("fill_param", default: none)
  let v = if name == none or name == "" { "" } else { str(param(name, fallback: "")).trim() }
  let v = if v != "" and not v.starts-with("#") { "#" + v } else { v }
  if v.match(regex("^#[0-9a-fA-F]{6}$")) != none { rgb(v) } else { _color(e, "fill", none) }
}
// Parameter, die eine Regel fragt (einzeln oder als Liste).
#let _rule-params(r) = {
  let rules = if r == none { () } else if type(r) == array { r } else { (r,) }
  rules.filter(x => type(x) == dictionary and "param" in x).map(x => x.param)
}
// Für die Parameter-Vorschau: ein Element nennt die Parameter, die es
// druckt, und die, von denen abhängt, ob es (oder ein Stück) steht; so
// wählt ein Klick auch den Schalter eines Abschnitts.
#let _mark(e) = {
  if design-preview { return (e.id,) }
  let content = e.at("content", default: ())
  // Ein Rahmen mit Füllfarbe aus einem Parameter zeigt ihn an.
  let fp = e.at("fill_param", default: "")
  if fp != "" { return (fp,) }
  // Ein leeres Element (Abstandhalter) druckt nichts, also kein Rahmen.
  if content.len() == 0 { return none }
  let names = content.filter(p => "param" in p).map(p => p.param)
  for p in content { names += _rule-params(p.at("show", default: none)) }
  names += _rule-params(e.at("show", default: none))
  let names = names.dedup()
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

// Text, der sich in sein Feld verkleinert (beide Richtungen), mittig.
#let _jr-fit(w, h, size, body) = context {
  let m = measure(jr(size, body))
  let f = calc.min(1.0, w / calc.max(m.width, 0.01pt), h / calc.max(m.height, 0.01pt))
  box(width: w, height: h, align(center + horizon, jr(size * f, body)))
}

// DAkkS-Kalibriermarke wie auf dem Kalibrierschein der Bibliothek, mit
// denselben Parametern; verkleinert sich in ihren Rahmen und steht dort,
// wo align und valign des Elements sie hinsetzen.
//
// form "auto" folgt den Parametern des Scheins (Modul calmark_style):
// ShowCalibrationMark N druckt nichts, V nur die Werte (für Briefpapier mit
// gedrucktem Kasten), Y den Kasten; CalibrationMarkStyle classic ist der
// Kasten 57 x 74 pt mit Scheinnummer, Akkreditierungszeichen und Monat,
// horizontal und vertical die neue Marke. landscape setzt eine hohe Marke
// quer (Folgeseiten), qr false lässt den QR-Code weg, enlarge lässt die
// Marke größer werden, bis sie den Rahmen füllt, stroke ist die Linie des
// Kastens.
// ShowCalibrationMark: N nichts, V nur die Werte, sonst Y.
#let _calmark-mode() = {
  let m = lower(str(param("ShowCalibrationMark", fallback: "Y")).trim())
  if m in ("n", "no", "false", "0") { "N" } else if m in ("v", "values") { "V" } else { "Y" }
}
#let _calmark(o, from, w, h, e) = {
  import "kalibriermarke.typ": dakks-mark
  let g(path) = _scalar(get(path, from: from, fallback: none)).trim()
  let own = str(param("MarkNumber1")).trim()
  let line1 = if own != "" { own.split(regex("\s+")).first() } else { g("calibration.certificate_display") }
  let line2 = html(param("MarkNumber2", fallback: "D-K-<br>YYYYY-ZZ-N").replace("\n", "<br>").replace("\\n", "<br>"))
  let anchor = _ha(e) + _va(e)
  let form = o.at("form", default: "horizontal")
  let mode = "Y"
  if form == "auto" {
    mode = _calmark-mode()
    let style = lower(param("CalibrationMarkStyle", fallback: "classic"))
    form = if mode == "Y" and style in ("horizontal", "vertical") { style } else { "classic" }
  }
  if mode == "N" { return box(width: w, height: h) }
  if form == "classic" {
    let stroke = o.at("stroke", default: 1) * 1pt
    let mark = box(width: 57pt, height: 74pt, {
      if mode == "Y" {
        place(top + left, rect(width: 57pt, height: 74pt, stroke: stroke))
        place(top + left, dy: 20pt, line(length: 57pt, stroke: stroke))
        place(top + left, dy: 53pt, line(length: 57pt, stroke: stroke))
      }
      place(top + left, dx: 3pt, dy: 2pt, _jr-fit(51pt, 17pt, 10pt, html(line1)))
      place(top + left, dx: 3pt, dy: 25pt, _jr-fit(51pt, 25pt, 10pt, line2))
      place(top + left, dx: 3pt, dy: 56pt, box(width: 51pt, height: 15pt,
        align(center + horizon, jr(9pt, g("calibration.calibration_month")))))
    })
    return box(width: w, height: h, align(anchor, mark))
  }
  if form == "vertical" and o.at("landscape", default: false) { form = "horizontal" }
  let ym(s) = if s.len() >= 7 { s.slice(0, 7) } else { "" }
  let next = if on("CalibrationMarkNextCalibration", fallback: "N") and ym(g("calibration.next_calibration_date")) != "" {
    ym(g("calibration.next_calibration_date"))
  }
  let symbol = {
    let v = lower(param("CalibrationMarkSymbol", fallback: "color"))
    if v in ("color", "black", "none") { v } else { "color" }
  }
  let qr = if o.at("qr", default: true) {
    let v = lower(param("CalibrationMarkQr", fallback: "none"))
    let value = if v == "asset_number" { g("device.asset_number") } else if v == "device_link" { g("qr.url") } else { "" }
    if value != "" { value }
  }
  let form = if form == "vertical" { "vertical" } else { "horizontal" }
  let mark = dakks-mark(html(line1), line2, g("calibration.calibration_month"), next: next, qr: qr, form: form,
    symbol: symbol, labels: (_tr("Kalibrierdatum", "Calibration date"), _tr("Nächste Kalibrierung", "Next calibration")),
    s: if form == "vertical" { 0.5pt } else { 0.6pt })
  context {
    let m = measure(mark)
    let f = calc.min(w / calc.max(m.width, 0.01pt), h / calc.max(m.height, 0.01pt))
    let f = if o.at("enlarge", default: false) { f } else { calc.min(1.0, f) }
    box(width: w, height: h, align(anchor, scale(f * 100%, origin: top + left, reflow: true, mark)))
  }
}

// Seitenzahl „Seite x von y“ nach den Parametern der Seitenzählung (Modul
// page_number): PageNumberPosition sagt, ob sie im Kopf oder im Fuß steht
// und links, mittig oder rechts; ein Baustein mit place header druckt nur
// die Lagen Header*, einer mit place footer nur Footer*.
// PageNumberShowTotal hängt „von y“ an, PageNumberBilingual setzt die
// zweite Sprache kursiv 17 pt darunter. PageNumberOffsetY verschiebt sie:
// im Kopf rückt ein positiver Wert sie samt allem darunter (Trennlinie,
// Seiteninhalt) nach unten, bis 300 pt, ein negativer hebt nur die Zahl,
// höchstens bis 4 pt unter die Blattkante; im Fuß von 20 pt höher bis
// 22 pt tiefer.
#let _pn-offset() = {
  let v = str(param("PageNumberOffsetY", fallback: "0")).trim().replace(",", ".")
  if v.match(regex("^-?\d+(\.\d+)?$")) != none { float(v) } else { 0.0 }
}
// Um so viel wächst ein Kopf mit der Seitenzahl.
#let _pn-grow(o) = if o.at("place", default: "header") == "header" { calc.max(0, calc.min(300, _pn-offset())) * 1pt } else { 0pt }
// Druckt dieser Baustein die Seitenzahl (Kopf oder Fuß, wie die Lage sagt)?
#let _pn-mine(o) = {
  let pos = param("PageNumberPosition", fallback: "HeaderLeft")
  pos != "None" and lower(pos).starts-with(o.at("place", default: "header"))
}
#let _page-number(o, e, w, h) = {
  let where = o.at("place", default: "header")
  let pos = param("PageNumberPosition", fallback: "HeaderLeft")
  let off = _pn-offset()
  let grow = _pn-grow(o)
  let mine = _pn-mine(o)
  let dy = if where == "header" {
    if off > 0 { grow } else { calc.max(off * 1pt, 4pt - L.page.at("margin", default: (:)).at("top", default: 40) * 1pt - e.y * 1pt) }
  } else { calc.max(-20, calc.min(22, off)) * 1pt }
  let al = if pos.ends-with("Center") { center } else if pos.ends-with("Right") { right } else { left }
  let total = on("PageNumberShowTotal")
  let de-pn = if total [Seite #page-no() von #page-total()] else [Seite #page-no()]
  let en-pn = if total [Page #page-no() of #page-total()] else [Page #page-no()]
  box(width: w, height: h + grow, if mine {
    place(top + left, dy: dy, box(width: w, align(al, jr(10pt, if _de { de-pn } else { en-pn }))))
    if on("PageNumberBilingual") {
      place(top + left, dy: dy + 17pt, box(width: w, align(al, jr(8pt, style: "italic", if _de { en-pn } else { de-pn }))))
    }
  })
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

// Logo der Installation: calServer legt es beim Erzeugen als Datei ins
// Paket und nennt den Pfad im Parameter Report_logo (das Logo aus dem
// Briefkopf, sonst das Firmenlogo). Es füllt den Rahmen, so groß es ohne
// Verzerren passt, links, mittig oder rechts (align) und senkrecht in der
// Mitte. Ohne Logo bleibt der Platz leer; die Vorschau des Editors zeigt
// dort einen gestrichelten Rahmen.
#let _logo(o, w, h) = {
  let src = str(param("Report_logo", fallback: "")).trim()
  let al = (left: left, center: center, right: right).at(o.at("align", default: "left"), default: left)
  box(width: w, height: h, if src != "" {
    context {
      let s = measure(image("/" + src, alt: "Logo"))
      let k = if s.width > 0pt and s.height > 0pt { calc.min(w / s.width, h / s.height) } else { 1 }
      align(al + horizon, image("/" + src, width: s.width * k, height: s.height * k, alt: "Logo"))
    }
  } else if design-preview {
    rect(width: w, height: h, stroke: (paint: luma(150), thickness: 0.5pt, dash: "dashed"),
      align(center + horizon, jr(8pt, "Logo", fill: luma(120))))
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
  page_number: ("PageNumberPosition", "PageNumberShowTotal", "PageNumberBilingual", "PageNumberOffsetY"),
  environment: ("environmental_conditions",),
  legend: ("Conformity_description_2", "Conformity_description_3"),
)
// Bausteine, die mit ihrem Inhalt nach unten wachsen; was darunter liegt
// und float trägt, rückt nach.
#let _growing = ("custom_fields", "page_number", "text_blocks", "environment", "standards", "legend")
#let _block(e, from) = {
  let o = e.at("options", default: (:))
  let (x, y, w, h) = (e.x * 1pt, e.y * 1pt, e.w * 1pt, e.h * 1pt)
  let body = if e.block == "address" { _address(o, from, w, h) }
    else if e.block == "barcode" { _barcode(o, from, w, h) }
    else if e.block == "calmark" { _calmark(o, from, w, h, e) }
    else if e.block == "stamp" { _stamp(o, w, h) }
    else if e.block == "logo" { _logo(o, w, h) }
    else if e.block == "custom_fields" { _custom-fields(o, from, w) }
    else if e.block == "page_number" { _page-number(o, e, w, h) }
    else if e.block in ("text_blocks", "environment", "standards", "legend") {
      import "certificate.typ": text-blocks-of, environment-rows, standards-table, conformity-legend
      if e.block == "text_blocks" { text-blocks-of(o.at("param", default: ""), w) }
      else if e.block == "environment" { environment-rows(from, w) }
      else if e.block == "standards" { standards-table(from, w) }
      else { conformity-legend(w) }
    }
    else { [] }
  // Ein Baustein, der nichts druckt (Seitenzahl am anderen Rand,
  // Kalibrierzeichen aus), meldet keinen Rahmen.
  let names = if e.block == "address" and o.at("sender", default: "") == "@parameters" {
    ("Company_sender_line", "Company_name", "Company_street", "Company_zip", "Company_city", "Company_country")
  } else if e.block == "calmark" and o.at("form", default: "") == "auto" {
    if _calmark-mode() == "N" { () } else { _block-params.calmark + ("ShowCalibrationMark", "CalibrationMarkStyle") }
  } else if e.block == "page_number" { if _pn-mine(o) { _block-params.page_number } else { () } }
  else if e.block == "text_blocks" { (o.at("param", default: ""),).filter(n => n != "") }
  else { _block-params.at(e.block, default: ()) }
  let names = if names.len() > 0 { (names + _rule-params(e.at("show", default: none))).dedup() } else { names }
  el(x, y, w, h, body, kind: "box", float: e.at("float", default: false), stretch: e.block in _growing,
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
    // stroke 0 ist kein Rand (eine Linie der Stärke 0 druckte sonst die
    // dünnste Linie des Druckers); radius rundet die Ecken, ab der halben
    // Seite wird aus dem Quadrat ein Kreis.
    let sw = e.at("stroke", default: 1)
    el(x, y, w, e.h * 1pt, none, kind: "rect", float: float, param: _mark(e),
      stroke: if sw > 0 { sw * 1pt + _color(e, "color", black) } else { none },
      fill: _fill(e), radius: e.at("radius", default: 0) * 1pt)
  } else {
    let size = e.at("size", default: 9) * 1pt
    let style = (weight: e.at("weight", default: "regular"), style: e.at("style", default: "normal"),
      fill: _color(e, "color", black)) + _highlight(e, from)
    let body = _body(e.at("content", default: ()), from)
    let justify = e.at("align", default: "left") == "justify"
    let body = if _running(e) or justify {
      // Fließtext mit Absätzen eine Zeile auseinander; Blocksatz bricht
      // ausgeglichen um.
      { set par(spacing: if _running(e) { 1.164em } else { 0pt }, justify: justify, linebreaks: auto); body }
    } else { body }
    let role = e.at("role", default: "text")
    if "slot" in e {
      // Platz, den calServer nach dem Erzeugen füllt (Name, Datum und
      // Unterschrift der Freigabe): der report-runner meldet seine Lage
      // über das metadata <stamp-slot> (ADR 2026-11-26). Was der Datensatz
      // schon kennt, steht gleich darin.
      let info = (key: e.slot, width: e.w, height: e.h, fontSize: e.at("size", default: 9),
        align: e.at("align", default: "left"), valign: e.at("valign", default: "top"))
      el(x, y, w, e.h * 1pt, box(width: w, height: e.h * 1pt, {
        place(top + left, [#metadata(info) <stamp-slot>])
        align(_ha(e) + _va(e), jr(size, body, ..style))
      }), kind: "box", float: float, param: _mark(e))
    } else if role in ("h1", "h2") {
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
#let _collapse(elements, from, height, keep: false) = {
  // Ein Band mit collapse false (ein Formular wie das Deckblatt) hält
  // seine Zeilen: Ausgeblendetes lässt eine Lücke.
  if keep { return (elements.filter(e => _shown(e, from)), height) }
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

#let _band(s, from, id: none, mark: none, marks: true) = {
  let (elements, height) = _collapse(s.at("elements", default: ()), from, s.height,
    keep: s.at("collapse", default: true) == false)
  // Der Anfang eines Abschnitts als metadata im Band selbst: so zählt die
  // Seite, auf der das Band steht, auch wenn es auf die nächste rückt.
  let start = if mark != none { (el(0pt, 0pt, 0pt, 0pt, [#metadata(mark) <layout-section>], kind: "box"),) } else { () }
  let items = elements.map(e => _element(e, from)).flatten()
  // marks false: das Band meldet keine Rahmen (Kopf und Fuß in der Vorschau
  // nach ihrer ersten Seite).
  let items = if marks { items } else { items.map(it => if type(it) == dictionary { it + (param: none) } else { it }) }
  band(height * 1pt, start + items,
    split: s.at("split", default: false),
    param: if not marks { none } else if design-preview { let name = if id != none { id } else { s.at("id", default: none) }; if name != none { (name,) } }
      else { let n = _rule-params(s.at("show", default: none)); if n.len() > 0 { n } })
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
      let f = c.at("format", default: none)
      let path = _source(c, r)
      cell(c, if f == "quantity" { _quantity(path, r) } else { _fmt(get(path, from: r, fallback: none), f) }, size,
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
  let cov = L.at("cover", default: none)
  let ml = m.at("left", default: 40) * 1pt
  let mt = m.at("top", default: 40) * 1pt
  let marks = p.at("fold_marks", default: false) == true and param("Show_fold_marks", fallback: "1") != "0"
  // Kopfband: fallen seine wahlweisen Zeilen weg, wird es kürzer, und der
  // Inhalt rückt hoch; eine Seitenzahl, die nach unten rückt, nimmt den
  // Inhalt mit.
  let hh = if hdr != none {
    let (shown, height) = _collapse(hdr.at("elements", default: ()), first, hdr.height,
      keep: hdr.at("collapse", default: true) == false)
    let grow = shown.filter(e => e.type == "block" and e.block == "page_number")
      .map(e => _pn-grow(e.at("options", default: (:)))).fold(0pt, calc.max)
    height * 1pt + grow
  }
  // Ein Deckblatt (cover) steht allein auf der ersten Seite eines
  // Datensatzes, ohne Kopfband; das Fußband trägt es mit.
  let on-cover(n) = query(<layout-cover>).any(m => m.location().page() == n)
  // Kopf- und Fußband melden ihre Rahmen (Parameter-Vorschau, Editor) nur
  // auf der ersten Seite, die sie tragen. Die Rahmen reisen in einem
  // Antwortkopf des Runners mit festem Budget (rund 6 KB); Wiederholungen
  // auf jeder Seite nähmen den Abschnitten weiter hinten den Platz.
  let first-header(n) = range(1, n + 1).find(k => cov == none or not on-cover(k))
  let width = (w - m.at("left", default: 40) - m.at("right", default: 40)) * 1pt
  show heading: it => it.body
  show: jr-page.with(
    width: w * 1pt, height: h * 1pt,
    left: ml, right: m.at("right", default: 40) * 1pt,
    top: mt, bottom: m.at("bottom", default: 40) * 1pt,
    back: if marks { n => if n == 1 { _fold-marks(ml, mt) } },
    header: if hdr != none { (hh, n => if cov == none or not on-cover(n) { _band(hdr, first, id: "header", marks: n == first-header(n)) }) },
    footer: if ftr != none { (ftr.height * 1pt, n => _band(ftr, first, id: "footer", marks: n == 1)) },
    title: if title.trim() != "" { title } else { param("title", fallback: tr("Bericht", "Report")) },
  )
  // Ein Lauf über mehrere Datensätze (Etikettenstapel): je Datensatz eine
  // neue Seite. Der Normalfall ist ein Datensatz.
  for (i, rec) in records.enumerate() {
    if type(rec) != dictionary { continue }
    if i > 0 and cov == none { pagebreak() }
    if cov != none {
      page(margin: (left: ml, right: m.at("right", default: 40) * 1pt, top: mt,
          bottom: m.at("bottom", default: 40) * 1pt + (if ftr != none { ftr.height * 1pt } else { 0pt })), {
        [#metadata("cover") <layout-cover>]
        _band(cov, rec, id: "cover")
      })
    }
    for s in L.sections {
      if not _shown(s, rec) { continue }
      // Seitenwechsel vor oder nach einem Abschnitt, nur wenn er steht und
      // die Seite nicht ohnehin frisch ist.
      if s.at("break_before", default: false) { pagebreak(weak: true) }
      let id = s.at("id", default: none)
      let start = if id != none { [#metadata(id) <layout-section>] }
      if s.type == "table" { start; _table(s, rec) }
      else if s.type == "block" {
        let b = s.at("block", default: "")
        start
        if b == "results" { _results(s, rec) } else if b in _price-blocks { _price(s, rec, width) }
      }
      else { _band(s, rec, mark: id) }
      if s.at("break_after", default: false) { pagebreak(weak: true) }
    }
  }
}
