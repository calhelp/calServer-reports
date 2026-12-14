// DAkkS-Kalibrierschein als Vorlage (calServer-reports DAKKS-CALSERVER).
// Nachbau von DAKKS-JSON-SAMPLE (V0.8.2), Standardvariante, für die zweite
// Engine des report-runners.
// Daten: JSON-Vertrag "calibration-certificate" (ab 1.2). Der Runner legt den
// Datensatz unter /_runner/data.json und die Berichtsparameter unter
// /_runner/params.json ab; ohne Runner nimmt die Vorlage die Beispieldaten.
// Jeder Zugriff auf den Datensatz geht über get(): ein Feld, das eine
// Installation nicht füllt (leeres Labor, keine Normale), bleibt leer, statt
// die Erzeugung abzubrechen.

#import "results.typ": results-table
#import "kalibriermarke.typ": dakks-mark

#let d = json(sys.inputs.at("data", default: "sample-data.json"))

// ---------- Parameter ----------
// Eine Quelle für Vorlage, Editor und KI: der Katalog parameters.json des
// Pakets (Typ, Vorgabe, Optionen, Bezeichnung de/en). Werte kommen in dieser
// Reihenfolge, das Spätere gewinnt:
//   1. "default" aus dem Katalog
//   2. params.json (Berichtsvariablen des Berichts, Werte des Scheins)
//   3. einzelne --input Name=Wert (Live-Editor, Kommandozeile)
#let catalog = json(sys.inputs.at("catalog", default: "parameters.json"))
#let defaults = catalog.parameters.fold((:), (acc, p) => {
  let acc = acc
  if p.at("default", default: none) != none { acc.insert(p.name, p.default) }
  acc
})
#let from-file = if "params" in sys.inputs { json(sys.inputs.params) } else { (:) }
#let from-inputs = {
  let r = (:)
  for (k, v) in sys.inputs { if k not in ("data", "catalog", "params", "locale", "select") { r.insert(k, v) } }
  r
}
#let P = defaults + from-file + from-inputs
#let param(name, fallback: "") = {
  let v = P.at(name, default: none)
  if v == none or v == "" { fallback } else { str(v) }
}
#let on(name) = upper(param(name, fallback: "Y")) == "Y"
// Versionsvermerk oben links: leer oder „-“ blendet ihn ganz aus (Vorgabe),
// auch den Parameterbereich der Vorschau.
#let version = {
  let v = param("ReportVersion").trim()
  if v == "" or v == "-" { none } else { v }
}
// Sprache wie im JRXML: calServer setzt "Deutsch" oder "Englisch" aus der
// Locale des Datensatzes. Deutsch druckt die zweisprachigen Vorgabetexte,
// Englisch nur die englischen; die Beschriftungen bleiben zweisprachig.
// Ohne gesetzten Wert entscheidet die Locale des Auftrags, nicht die
// Katalogvorgabe.
#let sprache = (from-file + from-inputs).at("Sprache", default: none)
#let de = if sprache != none and str(sprache) != "" { str(sprache) == "Deutsch" } else {
  not lower(sys.inputs.at("locale", default: "de")).starts-with("en")
}
#let tr(de-text, en-text) = if de { de-text } else { en-text }

// ---------- Hilfsfunktionen ----------
// Wert unter einem Punkt-Pfad ("procedure.calibration_item") oder "".
#let get(path, from: d, fallback: "") = {
  let v = from
  for key in path.split(".") {
    if type(v) == dictionary and key in v { v = v.at(key) } else { return fallback }
  }
  if v == none { fallback } else if type(v) in (int, float) { str(v) } else { v }
}

// Textbausteine und HTML-Variablen kommen als HTML (für Jasper,
// markup="html"). Die Vorlage setzt die übliche Auszeichnung um: Absatz,
// Zeilenumbruch, fett, kursiv, unterstrichen, durchgestrichen, hoch- und
// tiefgestellt, Listen (Punkt bzw. Nummer, je Eintrag eine Zeile); andere
// Tags fallen weg, Bilder auch. Die Vorschau im Textbaustein-Dialog von
// calServer (utils/report-text-block-preview.ts) rechnet das nach.
#let entities(s) = {
  s.replace("&nbsp;", " ").replace("&lt;", "<").replace("&gt;", ">").replace("&quot;", "\"").replace("&#39;", "'").replace("&amp;", "&")
}
#let html(s) = {
  if s == none { return [] }
  let s = str(s)
  if not s.contains("<") and not s.contains("&") { return s }
  let out = ()
  let (bold, ital, under, strk, low, high) = (false, false, false, false, false, false)
  let lists = ()
  let pos = 0
  let fresh = true
  // Die Schalter gehen als Argument mit: Eine Typst-Funktion sieht die
  // Variablen, wie sie beim Anlegen waren, nicht ihren späteren Wert. (Bis
  // 2026-12-14 druckte html() deshalb weder fett noch kursiv.)
  let piece(t, f) = {
    let c = text(weight: if f.bold { "bold" } else { "regular" },
      style: if f.ital { "italic" } else { "normal" }, entities(t))
    if f.under { c = underline(c) }
    if f.strk { c = strike(c) }
    if f.low { c = sub(c) } else if f.high { c = super(c) }
    c
  }
  for m in s.matches(regex("<[^>]*>")) {
    let chunk = s.slice(pos, m.start).replace("\n", " ")
    if fresh { chunk = chunk.trim(at: start) }
    if chunk != "" {
      out.push(piece(chunk, (bold: bold, ital: ital, under: under, strk: strk, low: low, high: high)))
      fresh = false
    }
    pos = m.end
    let tag = lower(m.text).replace(" ", "").replace("/>", ">")
    if tag.starts-with("<br") { out.push(linebreak()); fresh = true }
    else if tag in ("</p>", "</div>", "</h1>", "</h2>", "</h3>") { out.push(parbreak()); fresh = true }
    else if tag in ("</ul>", "</ol>") {
      if lists.len() > 0 { let _ = lists.pop() }
      out.push(parbreak()); fresh = true
    }
    else if tag == "</li>" { out.push(linebreak()); fresh = true }
    else if tag in ("<ul>", "<ol>") { lists.push((tag == "<ol>", 0)) }
    else if tag.starts-with("<li") {
      if lists.len() > 0 {
        let (ordered, n) = lists.last()
        lists.last() = (ordered, n + 1)
        out.push(if ordered { [#(n + 1). ] } else { [• ] })
      } else { out.push([• ]) }
    }
    else if tag in ("<b>", "<strong>") { bold = true }
    else if tag in ("</b>", "</strong>") { bold = false }
    else if tag in ("<i>", "<em>") { ital = true }
    else if tag in ("</i>", "</em>") { ital = false }
    else if tag == "<u>" { under = true }
    else if tag == "</u>" { under = false }
    else if tag in ("<s>", "<strike>", "<del>") { strk = true }
    else if tag in ("</s>", "</strike>", "</del>") { strk = false }
    else if tag == "<sub>" { low = true }
    else if tag == "</sub>" { low = false }
    else if tag == "<sup>" { high = true }
    else if tag == "</sup>" { high = false }
  }
  let rest = s.slice(pos).replace("\n", " ")
  if fresh { rest = rest.trim(at: start) }
  if rest.trim() != "" { out.push(piece(rest, (bold: bold, ital: ital, under: under, strk: strk, low: low, high: high))) }
  out.join()
}
// "2026-06-30" (auch mit Uhrzeit dahinter) wird "30.06.2026"; alles andere
// bleibt, wie es kam.
#let iso-date(s) = {
  if type(s) != str or s.len() < 10 { return if s == none { "" } else { s } }
  let p = s.slice(0, 10).split("-")
  if p.len() != 3 { return s }
  p.at(2) + "." + p.at(1) + "." + p.at(0)
}
// Monatsnamen nach der Locale des Auftrags, wie Jasper sie über
// REPORT_LOCALE formatiert (nicht nach dem Parameter Sprache).
#let monate = if lower(sys.inputs.at("locale", default: "de")).starts-with("en") {
  ("January", "February", "March", "April", "May", "June", "July",
   "August", "September", "October", "November", "December")
} else {
  ("Januar", "Februar", "März", "April", "Mai", "Juni", "Juli",
   "August", "September", "Oktober", "November", "Dezember")
}
#let month-name(s) = {
  if type(s) != str or s.len() < 7 { return "" }
  let p = s.split("-")
  let m = int(p.at(1, default: "0"))
  if m < 1 or m > 12 { return s }
  monate.at(m - 1) + " " + p.at(0)
}
#let unit(u) = if u == "ohm" { "Ω" } else { u }
#let pretty(s) = str(s).replace("kOhm", "kΩ").replace("Ohm", "Ω")
#let present(v) = v != none and v != ""

// Zweisprachiges Etikett: deutsch fett, englisch kursiv klein darunter.
// Stempelplatz: eine Box fester Größe, deren Lage der Runner nach dem Satz
// abfragt (metadata mit Label <stamp-slot>, Vertrag im report-runner). Die
// Metadaten sitzen in der linken oberen Ecke, Maße in Punkt.
// Parameterbereiche (Vorschau im Parameter-Editor): unsichtbares metadata
// mit Label <param-area> oben links im Block, mit den Parameternamen und der
// Größe. Der report-runner meldet die Lage nach dem Umbruch, calServer legt
// dort einen anklickbaren Rahmen hin. Im PDF ändert sich nichts.
#let param-mark(names, w, h) = {
  let n = if type(names) == array { names } else { (names,) }
  if n.len() > 0 and w > 0pt and h > 0pt {
    place(top + left, [#metadata((params: n, width: w.pt(), height: h.pt())) <param-area>])
  }
}
// Für einen Inhalt beliebiger Größe: misst ihn und markiert ihn.
#let param-area(names, body) = context {
  let m = measure(body)
  box({ param-mark(names, m.width, m.height); body })
}

#let stamp-slot(key, width, height, size: 9pt, align: "left", valign: "middle", body) = box(
  width: width, height: height, {
    let info = (key: key, width: width.pt(), height: height.pt(), fontSize: size.pt(),
      align: align, valign: valign)
    place(top + left, [#metadata(info) <stamp-slot>])
    let h = (left: left, center: center, right: right).at(align)
    let v = (top: top, middle: horizon, bottom: bottom).at(valign)
    std.align(h + v, text(size: size, body))
  })

#let bi(de, en, size: 9pt) = [
  #text(size: size, weight: "bold", de) \
  #text(size: 7pt, style: "italic", en)
]
// Abschnittskopf wie im JRXML: GROSS fett, Englisch kursiv dahinter.
#let section(de, en) = block(above: 34pt, below: 7pt)[
  #text(size: 10pt, weight: "bold", upper(de)) #h(4pt)
  #text(size: 6.5pt, style: "italic", upper(en))
]

#let lab-name = get("laboratory.name", fallback: get("laboratory.company_name"))

// Kalibrierzeichen-Kasten: Scheinnummer, Akkreditierungszeichen, Monat.
// Y (Kasten), V (nur Werte), N (nichts); Schreibweisen wie im JRXML.
#let mark-mode = {
  let m = lower(str(param("ShowCalibrationMark", fallback: "Y")).trim())
  if m in ("n", "no", "false", "0") { "N" } else if m in ("v", "values") { "V" } else { "Y" }
}
#let mark-on-following = mark-mode != "N" and on("ShowMarkOnFollowingPages")

// DAkkS-Kalibriermarke statt des Kastens (Gruppe Kalibriermarke im Katalog).
// Gilt nur bei „Kalibrierzeichen anzeigen“ = Y; „nur Werte“ bleibt für
// Briefpapier mit gedrucktem Kasten beim alten Feldsatz.
#let mark-style = {
  let v = lower(param("CalibrationMarkStyle", fallback: "classic"))
  if mark-mode == "Y" and v in ("horizontal", "vertical") { v } else { "classic" }
}
#let mark-symbol = {
  let v = lower(param("CalibrationMarkSymbol", fallback: "color"))
  if v in ("color", "black", "none") { v } else { "color" }
}
#let ym(s) = if type(s) == str and s.len() >= 7 { s.slice(0, 7) } else { "" }
#let mark-next = if on("CalibrationMarkNextCalibration") and ym(get("calibration.next_calibration_date")) != "" {
  ym(get("calibration.next_calibration_date"))
}
// QR-Inhalt: Gerätenummer oder Geräte-QR-Link (der öffentliche Deep-Link,
// den auch der Geräteaufkleber trägt). Ohne Wert kein QR-Code.
#let mark-qr = {
  let v = lower(param("CalibrationMarkQr", fallback: "none"))
  let value = if v == "asset_number" { get("device.asset_number") } else if v == "device_link" { get("qr.url") } else { "" }
  if type(value) == str and value.trim() != "" { value.trim() }
}
// Erste Zeile des Kalibrierzeichens wie im JRXML: MarkNumber1 (erstes Wort),
// sonst die Nummer des Scheins.
#let mark-line1 = {
  let own = str(param("MarkNumber1")).trim()
  if own != "" { own.split(regex("\s+")).first() } else { get("calibration.certificate_display") }
}
#let new-mark(form, qr: none, s: 0.6pt) = dakks-mark(
  html(mark-line1),
  html(param("MarkNumber2", fallback: "D-K-<br>YYYYY-ZZ-N").replace("\n", "<br>").replace("\\n", "<br>")),
  get("calibration.calibration_month"),
  next: mark-next, qr: qr, form: form, symbol: mark-symbol,
  labels: (tr("Kalibrierdatum", "Calibration date"), tr("Nächste Kalibrierung", "Next calibration")), s: s)

// ---------- Dokument und Seiten ----------
#set document(title: tr("Kalibrierschein ", "Calibration certificate ") + get("calibration.certificate_display", fallback: tr("ohne Nummer", "without number")),
  author: if lab-name != "" { lab-name } else { () })
#set text(font: "DejaVu Sans", size: 9pt, lang: if de { "de" } else { "en" }, hyphenate: false)
#set par(leading: 0.55em, spacing: 0.9em)

#let pn-pos = param("PageNumberPosition", fallback: "HeaderLeft")
#let pn-in-header = pn-pos.starts-with("Header")
#let pn-align = if pn-pos.ends-with("Center") { center } else if pn-pos.ends-with("Right") { right } else { left }
#let compact = not mark-on-following and on("CompactHeaderWithoutMark")

// Text wie ein Jasper-Textfeld: Jasper (AWT) misst mit den hhea-Werten von
// DejaVu (Oberlänge 0,928 em, Unterlänge 0,236 em), ohne Vorgabe gälten die kleineren
// OS/2-Werte. Grundlinie also 0,928 em unter der Feldoberkante, Zeilenabstand
// 1,164 em („single“ im JRXML).
#let jr-edges = (top-edge: 0.928em, bottom-edge: -0.236em)
#let jr(size, body, ..args) = {
  set par(leading: 0pt, spacing: 0pt)
  text(size: size, ..jr-edges, ..args, body)
}
// textAdjust="ScaleFont": Schrift so weit verkleinern, bis der Text in die Box passt.
#let jr-fit(w, h, size, body) = context {
  let m = measure(jr(size, body))
  let f = calc.min(1.0, w / calc.max(m.width, 0.01pt), h / calc.max(m.height, 0.01pt))
  box(width: w, height: h, align(center + horizon, jr(size * f, body)))
}

// Kopf der Folgeseiten nach dem pageHeader-Band des JRXML (Band ab y 12,
// x 17, Höhe 88). Seitenzahl links/mittig/rechts auf x 16/130/290; ohne
// Kalibrierzeichen 42 pt tiefer, im verkürzten Kopf ganz oben mit Linie bei 44.
// PageNumberOffsetY: positiv rückt die Seitenzahl nach unten, im Kopf samt
// Trennlinie und Seiteninhalt (bis 300). Negativ hebt nur die Seitenzahl an,
// höchstens bis 4 pt unter die Blattkante im Kopf bzw. 20 pt in der Fußzeile.
#let pn-raw = {
  let v = str(param("PageNumberOffsetY", fallback: "0")).trim().replace(",", ".")
  if v.match(regex("^-?\d+(\.\d+)?$")) != none { float(v) } else { 0.0 }
}
#let pn-offset = calc.max(0, calc.min(300, pn-raw)) * 1pt
#let pn-lift = calc.min(0, pn-raw) * 1pt
#let header-height = if compact { 46pt } else { 88pt }
#let page-number-at(n, y) = if pn-pos == "None" { none } else {
  // Anheben (negativ) nur bis knapp unter die Blattkante bzw. 20 pt im Fuß.
  let y = y + calc.max(pn-lift, if pn-in-header { 4pt - 12pt - y } else { -20pt })
  let total = counter(page).final().first()
  let de-pn = if on("PageNumberShowTotal") [Seite #n von #total] else [Seite #n]
  let en-pn = if on("PageNumberShowTotal") [Page #n of #total] else [Page #n]
  // Rechts und mittig richtet sich die Seitenzahl am Satzspiegel (Trennlinie)
  // aus. Nur im Kopf mit Kalibrierzeichen auf den Folgeseiten bleibt sie wie
  // im JRXML links vom Zeichen (bis x 488).
  let beside-mark = pn-in-header and mark-on-following
  let (x, w) = if pn-align == left { (16pt, 200pt) } else if beside-mark {
    if pn-align == center { (130pt, 300pt) } else { (290pt, 198pt) }
  } else { (16pt, 535pt) }
  // Zwei Textfelder wie im JRXML: 10 pt bei Band-y 8, zweisprachig 8 pt kursiv 17 pt tiefer.
  place(top + left, dx: 17pt + x, dy: 12pt + y + pn-offset,
    param-mark(("PageNumberPosition", "PageNumberShowTotal", "PageNumberBilingual", "PageNumberOffsetY"),
      w, if on("PageNumberBilingual") { 29pt } else { 12pt }))
  place(top + left, dx: 17pt + x, dy: 12pt + y + pn-offset,
    box(width: w, align(pn-align, jr(10pt, if de { de-pn } else { en-pn }))))
  if on("PageNumberBilingual") {
    place(top + left, dx: 17pt + x, dy: 12pt + y + 17pt + pn-offset,
      box(width: w, align(pn-align, jr(8pt, style: "italic", if de { en-pn } else { de-pn }))))
  }
}
#let follow-header(n) = {
  if mark-on-following and mark-style != "classic" {
    // Folgeseiten: die Marke quer und ohne QR-Code, auf die Höhe des
    // Kastens (74 pt) skaliert, rechtsbündig.
    context {
      let h = measure(new-mark("horizontal", s: 1pt)).height
      place(top + left, dx: 33pt, dy: 19pt, param-mark(("ShowMarkOnFollowingPages", "MarkNumber1", "MarkNumber2"), 534pt, 74pt))
      place(top + left, dx: 33pt, dy: 19pt, box(width: 534pt, height: 74pt,
        align(right + horizon, new-mark("horizontal", s: 1pt * (74pt / h)))))
    }
  } else if mark-on-following {
    let stroke = if mark-mode == "V" { none } else { 0.75pt }
    place(top + left, dx: 510pt, dy: 19pt, param-mark(("ShowMarkOnFollowingPages", "MarkNumber1", "MarkNumber2"), 57pt, 74pt))
    if stroke != none {
      place(top + left, dx: 510pt, dy: 19pt, rect(width: 57pt, height: 74pt, stroke: stroke))
      place(top + left, dx: 510pt, dy: 39pt, line(length: 57pt, stroke: stroke))
      place(top + left, dx: 510pt, dy: 72pt, line(length: 57pt, stroke: stroke))
    }
    place(top + left, dx: 513pt, dy: 21pt, jr-fit(51pt, 17pt, 10pt, html(mark-line1)))
    place(top + left, dx: 513pt, dy: 44pt, jr-fit(51pt, 25pt, 10pt,
      html(param("MarkNumber2", fallback: "D-K-<br>YYYYY-ZZ-N").replace("\n", "<br>").replace("\\n", "<br>"))))
    place(top + left, dx: 513pt, dy: 75pt, box(width: 51pt, height: 15pt,
      align(center + horizon, jr(9pt, get("calibration.calibration_month")))))
  }
  if pn-in-header {
    page-number-at(n, if mark-on-following or compact { 8pt } else { 50pt })
  }
  place(top + left, dx: 32pt, dy: 12pt + (if compact { 44pt } else { 83pt }) + pn-offset,
    line(length: 535pt, stroke: 0.75pt))
}

#set page(
  paper: "a4",
  margin: (left: 33pt, right: 27pt, top: 12pt, bottom: 40pt),
  // Seitenzahl im Fuß wie das pageFooter-Band des JRXML (63 pt über dem
  // unteren Rand von 12 pt, Text bei Band-y 8), gezeichnet im Hintergrund.
  footer: none,
  // Versionskennung oben links nur auf dem Deckblatt, wie im JRXML.
  background: context {
    let n = here().page()
    if n > 1 { follow-header(n) }
    if not pn-in-header { page-number-at(n, 842pt - 12pt - 63pt - 12pt + 8pt - pn-offset + calc.min(22pt, pn-offset)) }
  },
)

// ---------- Seite 1: Deckblatt ----------
// Wie das title-Band des JRXML (752 pt hoch, ab x 17/y 12): jedes Feld an
// seiner Stelle mit seiner Größe. at() rechnet JRXML-Koordinaten in den
// Satzspiegel des Deckblatts um (Rand links 33, oben 12).
#let at(x, y, body) = place(top + left, dx: x - 16pt, dy: y, body)
// Parameterbereich an JRXML-Koordinaten.
#let param-at(x, y, w, h, ..names) = at(x, y, param-mark(names.pos(), w, h))
// Textfeld: feste Box; StretchHeight lässt sie nach unten wachsen.
#let field(x, y, w, h, size, body, va: horizon, ha: left, ..args) = at(x, y, context {
  let c = jr(size, body, ..args)
  let ch = measure(box(width: w, c)).height
  box(width: w, height: calc.max(h, ch), align(ha + va, c))
})
// textAdjust="ScaleFont" mit Umbruch: Schrift verkleinern, bis der Text passt.
#let scaled(x, y, w, h, size, body, ha: left, justify: false) = at(x, y, context {
  let fits(sz) = measure(box(width: w, { set par(justify: justify); jr(sz, body) })).height <= h
  let sz = size
  while not fits(sz) and sz > 4pt { sz -= 0.25pt }
  box(width: w, height: h, align(ha + top, { set par(justify: justify); jr(sz, body) }))
})
#let hline(x, y, w) = at(x, y, line(length: w, stroke: 1pt))
#let vline(x, y, h) = at(x, y, line(angle: 90deg, length: h, stroke: 1pt))
#let label(x, y, w, h, de-text, en-y, en-h, en-text, va: horizon) = {
  field(x, y, w, h, 9pt, de-text, va: va, weight: "bold")
  field(x, en-y, w, en-h, 7.5pt, en-text, va: top, style: "italic")
}

#if version != none {
  field(0pt, 0pt, 100pt, 10pt, 8pt, version, va: top, fill: rgb("#808080"))
  param-at(0pt, 0pt, 100pt, 10pt, "ReportVersion")
}

// Kalibrierzeichen: Kasten 57 × 74 mit Scheinnummer, Akkreditierungszeichen, Monat.
#if mark-style != "classic" {
  // DAkkS-Kalibriermarke rechts über der Linie, unten bündig mit dem alten Kasten.
  at(16pt, 120pt, box(width: 535pt, height: 213pt, align(right + bottom,
    param-area(("ShowCalibrationMark", "CalibrationMarkStyle", "CalibrationMarkSymbol", "CalibrationMarkQr",
        "CalibrationMarkNextCalibration", "MarkNumber1", "MarkNumber2"),
      new-mark(mark-style, qr: mark-qr, s: if mark-style == "vertical" { 0.5pt } else { 0.6pt })))))
} else if mark-mode == "Y" {
  hline(495pt, 259pt, 57pt); hline(495pt, 332pt, 57pt)
  vline(495pt, 259pt, 74pt); vline(551pt, 259pt, 74pt)
  hline(495pt, 279pt, 57pt); hline(495pt, 312pt, 57pt)
  field(395pt, 296pt, 90pt, 14pt, 10pt, [Kalibrierzeichen])
  field(395pt, 310pt, 90pt, 12pt, 8pt, [Calibration mark], va: top, style: "italic")
}
#if mark-mode != "N" and mark-style == "classic" {
  param-at(495pt, 259pt, 57pt, 74pt, "ShowCalibrationMark", "CalibrationMarkStyle", "MarkNumber1", "MarkNumber2")
  at(498pt, 261pt, jr-fit(51pt, 17pt, 10pt, html(mark-line1)))
  at(498pt, 284pt, jr-fit(51pt, 25pt, 10pt,
    html(param("MarkNumber2", fallback: "D-K-<br>YYYYY-ZZ-N").replace("\n", "<br>").replace("\\n", "<br>"))))
  field(498pt, 315pt, 51pt, 15pt, 9pt, get("calibration.calibration_month"), ha: center)
}

#hline(16pt, 346pt, 535pt)
#label(16pt, 356pt, 184pt, 14pt, [Gegenstand], 370pt, 12pt, [Object])
#label(16pt, 384pt, 184pt, 15pt, [Hersteller], 399pt, 12pt, [Manufacturer])
#label(16pt, 413pt, 184pt, 15pt, [Typ], 428pt, 12pt, [Type], va: top)
#label(16pt, 442pt, 184pt, 15pt, [Fabrikat/Serien-Nr.], 458pt, 12pt, [Serial number], va: top)
#label(16pt, 488pt, 184pt, 15pt, [Auftraggeber], 503pt, 12pt, [Customer], va: top)
#label(16pt, 531pt, 184pt, 15pt, [Datum der Kalibrierung], 546pt, 12pt, [Date of calibration], va: top)
#label(16pt, 560pt, 184pt, 15pt, [Auftragsnummer], 575pt, 12pt, [Order No.], va: top)
#label(16pt, 589pt, 184pt, 15pt, [Anzahl Seiten des Kalibrierscheins], 604pt, 12pt, [Number of Pages of the certificate], va: top)

#let or-dash(v, dash) = if present(v) { v } else { dash }
// Gegenstand ist wie im JRXML die Gerätebezeichnung (I4204 = device.description),
// nicht der Kalibriergegenstand der Prüfprozedur (der steht auf Seite 2). Lange
// Werte werden kleiner statt über die nächste Zeile zu laufen: jede Zeile hat
// 28 pt bis zur nächsten, die Seriennummer 16 pt bis zur Inventarnummer.
#let grid-value(y, room, body) = context {
  // Passt der Wert in sein 16-pt-Feld, steht er wie bisher; sonst darf er
  // bis zur nächsten Zeile wachsen und wird nötigenfalls kleiner.
  if measure(box(width: 116pt, jr(9pt, body))).height <= 16pt { field(202pt, y, 116pt, 16pt, 9pt, body) }
  else { scaled(202pt, y, 116pt, room, 9pt, body) }
}
#grid-value(356pt, 28pt, or-dash(get("device.description"), "--"))
#grid-value(384pt, 28pt, or-dash(get("device.manufacturer"), "--"))
#grid-value(413pt, 28pt, or-dash(get("device.model"), "--"))
#grid-value(442pt, if present(get("device.asset_number")) { 16pt } else { 44pt }, get("device.serial_number"))
#if present(get("device.asset_number")) {
  field(202pt, 459pt, 116pt, 16pt, 9pt, "(Inv. Nr.: " + get("device.asset_number") + ")", va: top)
}
#scaled(202pt, 488pt, 116pt, 40pt, 9pt, or-dash(get("customer.address_block"), "intern"))
#field(202pt, 531pt, 116pt, 20pt, 9pt, iso-date(get("calibration.calibration_date")))
#field(202pt, 560pt, 116pt, 20pt, 9pt, or-dash(get("calibration.custom_fields.C2314"), "ohne"))
// Als Zeichenkette: in Markup wäre "- " der Anfang einer Aufzählung.
#field(202pt, 589pt, 116pt, 20pt, 9pt, context ("- " + str(counter(page).final().first()) + " -"))

#param-at(329pt, 356pt, 222pt, 253pt, "Cert_description")
#param-at(16pt, 618pt, 535pt, 38pt, "Cert_description_1")
#scaled(329pt, 356pt, 222pt, 253pt, 9pt, justify: true,
  if param("Cert_description") != "" { html(param("Cert_description").replace("\\n", "<br>")) } else [Dieser Kalibrierschein dokumentiert die Rückführung auf
    nationale Normale zur Darstellung der Einheiten in Übereinstimmung mit dem Internationalen
    Einheitensystem (SI). Die DAkkS ist Unterzeichner der multilateralen Übereinkommen der
    European co-operation for Accreditation (EA) und der International Laboratory Accreditation
    Cooperation (ILAC) zur gegenseitigen Anerkennung der Kalibrierscheine. Für die Einhaltung
    einer angemessenen Frist zur Wiederholung der Kalibrierung ist der Benutzer verantwortlich.
    Die den Messwerten beigeordnete erweiterte Messunsicherheit ergibt sich aus der
    Standardmessunsicherheit durch Multiplikation mit dem Erweiterungsfaktor k = 2. Sie wurde
    gemäß DAkkS DKD-3 ermittelt. Der Wert der Messgröße liegt mit einer Wahrscheinlichkeit von
    95% im zugeordneten Werteintervall.])
#scaled(16pt, 618pt, 535pt, 38pt, 9pt,
  if param("Cert_description_1") != "" { html(param("Cert_description_1").replace("\\n", "<br>")) } else [Dieser Kalibrierschein darf nur vollständig und unverändert weiterverbreitet
    werden. Auszüge oder Änderungen bedürfen der Genehmigung sowohl der Deutschen
    Akkreditierungsstelle als auch des ausstellenden Kalibrierlaboratoriums. Kalibrierscheine ohne
    Unterschrift haben keine Gültigkeit.])

#hline(16pt, 660pt, 535pt)
#field(16pt, 674pt, 134pt, 15pt, 9pt, [Datum], va: top, weight: "bold")
#field(16pt, 689pt, 134pt, 15pt, 7pt, [Date], va: top, style: "italic")
#field(192pt, 674pt, 189pt, 15pt, 9pt, [Freigabe des Kalibrierscheins durch], va: top, weight: "bold")
#field(192pt, 689pt, 189pt, 15pt, 7pt, [Approval of the certificate of calibration by], va: top, style: "italic")
#field(416pt, 674pt, 134pt, 15pt, 9pt, [Bearbeiter], va: top, weight: "bold")
#field(416pt, 689pt, 135pt, 15pt, 7pt, [Person in charge], va: top, style: "italic")
// Datum, Name und Unterschrift der Freigabe sind Stempelplätze: beim Antrag
// wird der Schein leer eingefroren, bei der Entscheidung stempelt calServer
// Name, Datum und Unterschriftsbild genau in diese Boxen (ADR 2026-11-26).
// Was der Datensatz schon kennt (Freigabeknopf, approver_field), steht gleich
// darin.
#at(192pt, 703pt, stamp-slot("stamp.release_signature", 120pt, 21pt, []))
#at(16pt, 720pt, stamp-slot("stamp.release_date", 134pt, 20pt, size: 10pt, jr(10pt, iso-date(get("release.issue_date")))))
// Auch ausgeschaltet anklickbar: dort erscheinen die Namen, wenn man sie einschaltet.
#param-at(192pt, 720pt, 359pt, 20pt, "sign_names")
#if on("sign_names") {
  at(192pt, 720pt, stamp-slot("stamp.release_name", 179pt, 20pt, size: 8pt, jr(8pt, get("release.approved_by_name"))))
  field(416pt, 720pt, 135pt, 20pt, 10pt, get("calibration.technician"))
}
#hline(14pt, 748pt, 535pt)

// ---------- Seiten 2 bis 4: Angaben zur Kalibrierung ----------
// Ab hier gilt der Rand der Folgeseiten: Kopf-Band 88 pt ab y 12.
#set page(margin: (left: 33pt, right: 27pt, top: 12pt + header-height + pn-offset, bottom: 75pt), footer-descent: 0pt)

// Abschnitte als Bänder wie im JRXML (Gruppe Group1): feste Höhe, Elemente
// an festen Stellen relativ zum Band (x ab 16 = linker Rand), ein Textfeld
// mit Stretch lässt das Band um seinen Überstand wachsen. Kopf 12 pt fett,
// Untertitel 8 pt kursiv, Text 10 pt.
#let body-text(body) = {
  set text(size: 10pt, ..jr-edges)
  set par(leading: 0pt, spacing: 1.164em, justify: false)
  body
}
// Kopf und Untertitel stehen im JRXML unten bündig in 20 pt hohen Feldern.
#let band-head(head-y, de, sub-x, sub-y, en) = {
  place(top + left, dy: head-y, box(height: 20pt, align(bottom, jr(12pt, weight: "bold", upper(de)))))
  place(top + left, dx: sub-x, dy: sub-y, box(height: 20pt, align(bottom, jr(8pt, style: "italic", upper(en)))))
}
#let band(flag, h, head-y, de, sub-x, sub-y, en, body: none, body-y: 0pt, body-h: 0pt, extra: none,
  params: ()) = if on(flag) {
  context {
    let b = if body != none { block(width: 535pt, body-text(body)) }
    let grow = if b != none { calc.max(0pt, measure(b).height - body-h) } else { 0pt }
    block(width: 100%, height: h + grow, breakable: false, above: 0pt, below: 0pt, {
      param-mark((flag,) + params, 535pt, h + grow)
      band-head(head-y, de, sub-x, sub-y, en)
      if b != none { place(top + left, dy: body-y, b) }
      if extra != none { extra }
    })
  }
}
// Textbausteine mit Bildern (TextBlocks.jrxml): calServer setzt je Abschnitt
// Text_blocks_<abschnitt> als JSON-Liste aus {kind: "text", html} und
// {kind: "image", image: <base64>, width: 25|50|75|100, position, caption},
// nur wenn ein Bild darin ist. Bilder verhältnistreu auf ihren Anteil an
// 535 pt, kleinere bleiben kleiner; Bildunterschrift 8 pt, 8 pt Abstand
// zwischen den Einträgen.
//
// Lage (`position`, ab Vertrag 1.20; fehlt sie, links):
//  - left, center, right: das Bild allein in seiner Zeile;
//  - left_with_text, right_with_text: der direkt folgende Texteintrag steht
//    in einer Spalte neben dem Bild (12 pt Abstand), ohne folgenden Text
//    steht das Bild allein links bzw. rechts;
//  - beside_previous: in derselben Zeile wie das Bild davor, die Zeile folgt
//    der Lage ihres ersten Bilds. Passen die Bilder samt Abständen nicht in
//    die Textbreite, werden sie gemeinsam verkleinert.
// Die Vorschau im Textbaustein-Dialog von calServer
// (utils/report-text-block-preview.ts) rechnet dieselben Zeilen.
#let _b64-map = {
  let m = (:)
  for (i, c) in "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/".clusters().enumerate() { m.insert(c, i) }
  m
}
#let b64-decode(s) = {
  let codes = s.replace(regex("[^A-Za-z0-9+/]"), "").clusters().map(c => _b64-map.at(c))
  let n = codes.len()
  let full = n - calc.rem(n, 4)
  let out = ()
  for i in range(0, full, step: 4) {
    let (a, b, c, d) = codes.slice(i, i + 4)
    out.push(a * 4 + calc.quo(b, 16))
    out.push(calc.rem(b, 16) * 16 + calc.quo(c, 4))
    out.push(calc.rem(c, 4) * 64 + d)
  }
  let rest = n - full
  if rest >= 2 {
    let (a, b) = codes.slice(full, full + 2)
    out.push(a * 4 + calc.quo(b, 16))
    if rest == 3 { out.push(calc.rem(b, 16) * 16 + calc.quo(codes.at(full + 2), 4)) }
  }
  bytes(out)
}
#let tb-gutter = 12pt
#let tb-with-text = ("left_with_text", "right_with_text")
// Ein Bild mit Bildunterschrift in der Breite `w`.
#let tb-figure(r, w) = {
  let caption = str(r.at("caption", default: "")).trim()
  let alt = if caption != "" { caption.replace(regex("<[^>]*>"), " ").replace(regex("\\s+"), " ").trim() } else { tr("Abbildung", "Figure") }
  block(width: w, above: 0pt, below: 0pt, align(left, {
    image(r.data, width: 100%, alt: alt)
    if caption != "" {
      v(2pt, weak: false)
      block(width: 100%, above: 0pt, below: 0pt, text(size: 8pt, html(caption)))
    }
  }))
}
#let text-blocks(rows) = {
  let shown = rows.filter(r => type(r) == dictionary and (
    (r.at("kind", default: "") == "text" and str(r.at("html", default: "")).trim() != "")
    or (r.at("kind", default: "") == "image" and str(r.at("image", default: "")).trim() != "")))
  // Zeilen bauen: (kind: "text", html) | (kind: "images", align, images)
  // | (kind: "beside", side, image, html). Bilder tragen ihre Bytes.
  let lines = ()
  let taken = false
  for (i, r) in shown.enumerate() {
    if taken { taken = false; continue }
    if r.kind == "text" {
      lines.push((kind: "text", html: r.html))
      continue
    }
    let position = str(r.at("position", default: "left"))
    let img = r + (data: b64-decode(str(r.image)))
    let next = shown.at(i + 1, default: none)
    if position == "beside_previous" and lines.len() > 0 and lines.last().kind == "images" {
      let line = lines.last()
      line.images.push(img)
      lines.last() = line
    } else if position in tb-with-text and next != none and next.kind == "text" {
      lines.push((kind: "beside", side: if position == "right_with_text" { "right" } else { "left" }, image: img, html: next.html))
      taken = true
    } else {
      let align = if position == "center" { "center" } else if position in ("right", "right_with_text") { "right" } else { "left" }
      lines.push((kind: "images", align: align, images: (img,)))
    }
  }
  // Breite eines Bilds: sein Anteil an 535 pt, ein kleineres bleibt kleiner
  // (ein Pixel je Punkt).
  let natural(img) = {
    let limit = 535pt * calc.min(100, calc.max(1, int(img.at("width", default: 100)))) / 100
    calc.min(measure(image(img.data)).width, limit)
  }
  for (n, line) in lines.enumerate() {
    if n > 0 { v(8pt, weak: false) }
    if line.kind == "text" {
      block(width: 100%, above: 0pt, below: 0pt, html(line.html))
    } else if line.kind == "beside" {
      context {
        let w = natural(line.image)
        let fig = tb-figure(line.image, w)
        let body = block(width: 100%, above: 0pt, below: 0pt, html(line.html))
        grid(
          columns: if line.side == "right" { (1fr, w) } else { (w, 1fr) },
          column-gutter: tb-gutter,
          ..if line.side == "right" { (body, fig) } else { (fig, body) },
        )
      }
    } else {
      context {
        let widths = line.images.map(natural)
        let gaps = tb-gutter * (widths.len() - 1)
        let total = widths.fold(0pt, (a, b) => a + b)
        let room = 535pt - gaps
        let factor = if total > room { room / total } else { 1 }
        let figs = line.images.zip(widths).map(((img, w)) => tb-figure(img, w * factor))
        let row = stack(dir: ltr, spacing: tb-gutter, ..figs)
        block(width: 100%, above: 0pt, below: 0pt,
          align(if line.align == "center" { center } else if line.align == "right" { right } else { left }, row))
      }
    }
  }
}
#let blocks-or(name, fallback) = {
  let raw = str(param(name)).trim()
  if raw == "" { return fallback }
  let rows = json(bytes(raw))
  if type(rows) == array and rows.len() > 0 { text-blocks(rows) } else { fallback }
}
#let text-or(name, fallback) = if param(name) != "" { html(param(name).replace("/n", "\n").replace("\\n", "\n")) } else { fallback }
// Seite, auf der die Ergebnistabelle beginnt ({0} im Text wie im JRXML).
#let results-page = context {
  let found = query(<results-start>)
  if found.len() > 0 { str(found.first().location().page()) } else { str(counter(page).final().first()) }
}
// Wie im JRXML: der Datensatz geht vor, die Variable ist nur Rückfall (die
// Namen sind dort über Kreuz: Calibration_document speist das
// Kalibrierverfahren, Calibration_procedure_1 die Verfahrensanweisung).
#let data-or(path, name, fallback) = {
  let v = get(path)
  if v != "" { html(v) } else { text-or(name, fallback) }
}

// Wie im JRXML: der Kalibriergegenstand der Prozedur (oder ihr Textbaustein,
// den calServer dort einsetzt) vor Asset_description.
#band("ShowGroup1CalibrationItem", params: ("Asset_description",), 58pt, 0pt, "Kalibriergegenstand", 168pt, -1pt, "Unit under test",
  body: blocks-or("Text_blocks_item", data-or("procedure.calibration_item", "Asset_description", "")), body-y: 24pt, body-h: 30pt)
// im Beispiel trägt accuracy_class das Eingangsdatum
#band("ShowGroup1IncomingDate", params: ("IncomingDate_override",), 48pt, 6pt, "Datum der Anlieferung", 185pt, 5pt, "Incoming date",
  body: text-or("IncomingDate_override", iso-date(get("device.accuracy_class"))), body-y: 28pt, body-h: 20pt)
#band("ShowGroup1Condition", params: ("Condition_override",), 56pt, 8pt, "Zustand bei Eingang/Ausgang", 231pt, 7pt, "Incoming/outgoing condition",
  body: text-or("Condition_override",
    [Der Ergebnisbericht beschreibt den Zustand des Gerätes bei Eingang und bei Ausgang.]),
  body-y: 30pt, body-h: 20pt)
#band("ShowGroup1Procedure", params: ("Calibration_document",), 73pt, 4pt, "Kalibrierverfahren", 161pt, 3pt, "Calibration procedure",
  body: blocks-or("Text_blocks_method", data-or("procedure.calibration_method", "Calibration_document",
    tr("Verfahrensanweisung nicht angegeben", "Procedure document not provided"))), body-y: 27pt, body-h: 42pt)
#band("ShowGroup1ProcedureDocument", params: ("Calibration_procedure_1",), 62pt, 4pt, "Verfahrensanweisung", 176pt, 3pt, "Procedural document",
  body: blocks-or("Text_blocks_document", data-or("procedure.description", "Calibration_procedure_1",
    tr("Kalibrierverfahren nicht angegeben", "Calibration procedure not specified"))), body-y: 28pt, body-h: 30pt)
#band("ShowGroup1MeasurementConditions", 62pt, 4pt, "Messbedingungen", 143pt, 3pt, "Measurement condition",
  body: blocks-or("Text_blocks_conditions", {
    let m = get("procedure.measurement_conditions")
    if m != "" { html(m) } else { tr("im permanenten Labor", "in the permanent laboratory") }
  }), body-y: 28pt, body-h: 30pt)
// Ort der Kalibrierung: der Ort, den calServer aus Labor und Messplatz
// rechnet (`calibration.place_display`, ab Vertrag 1.18), sonst die
// Kalibrierstelle. `ShowWorkstation` = Y hängt den Messplatz an, außer im
// Außeneinsatz: dort steht schon „Vor Ort: Kunde“.
#let place-text = {
  let base = get("calibration.place_display", fallback: get("calibration.place"))
  let ws = get("calibration.workstation", fallback: none)
  let name = if type(ws) == dictionary { str(ws.at("name", default: "")) } else { "" }
  let mobile = type(ws) == dictionary and ws.at("mobile", default: false) == true
  if upper(param("ShowWorkstation", fallback: "N")) == "Y" and name != "" and not mobile {
    // „Messplatz Elektrik 1“ trägt das Wort schon im Namen.
    let prefix = tr("Messplatz", "Workstation")
    base + ", " + if lower(name).starts-with(lower(prefix)) { name } else { prefix + " " + name }
  } else { base }
}
#band("ShowGroup1CalibrationPlace", params: ("CalibrationPlace_override", "ShowWorkstation"), 54pt, 7pt, "Ort der Kalibrierung", 169pt, 6pt, "Place of calibration",
  body: text-or("CalibrationPlace_override", place-text), body-y: 29pt, body-h: 20pt)
// Wie im JRXML: Wert aus dem Messplatz (working_hours), sonst aus dem
// Parameter environmental_conditions („Temperatur|Feuchte“), sonst die an der
// Kalibrierung erfassten Werte mit Einheit.
#let env-value(i, measured, unit) = {
  let pick(raw) = { let parts = str(raw).split("|"); parts.at(i, default: "").trim() }
  let a = pick(get("environment.working_hours"))
  if a != "" { return a }
  // Wie das JRXML: der Parameter selbst als „Temp|Feuchte“ (V1-Form). Ein
  // Ressourcenname ohne Trenner (aufgelöst landet er in working_hours) wird
  // nie als Temperatur gedruckt.
  let own = str(param("environmental_conditions"))
  let b = if own.contains("|") { pick(own) } else { "" }
  if b != "" { return b }
  let m = str(get(measured)).trim()
  if m != "" { m + " " + unit } else { "" }
}
// Umgebungsbedingungen: Temperatur und Feuchte wie im JRXML, dazu der
// Luftdruck der Kalibrierung, wenn eingetragen (sonst fällt die Zeile weg).
// Zeilen im gleichen Abstand von 16 pt, das Band wächst mit.
#let env-rows = {
  let rows = (
    (tr("Umgebungstemperatur:", "Temperature:"), env-value(0, "calibration.temperature", "°C")),
    (tr("Relative Luftfeuchte:", "Humidity:"), env-value(1, "calibration.humidity", "%")),
  )
  let p = str(get("calibration.pressure")).trim()
  if p != "" and p != "none" {
    rows.push((tr("Luftdruck:", "Air pressure:"), if p.match(regex("[A-Za-z]")) != none { p } else { p + " hPa" }))
  }
  rows
}
#band("ShowGroup1EnvironmentalConditions", params: ("environmental_conditions",), 27pt + env-rows.len() * 16pt + 16pt, 5pt, "Umgebungsbedingungen", 191pt, 4pt, "Environmental conditions",
  extra: {
    for (i, (label, value)) in env-rows.enumerate() {
      let y = 27pt + i * 16pt
      place(top + left, dy: y, box(width: 148pt, jr(10pt, label)))
      place(top + left, dx: 148pt, dy: y, box(width: 387pt, jr(10pt, value)))
    }
  })
// Normale nach Standard.jrxml: Kopf 17 + 15 pt, Zeilen mindestens 16 pt.
// Breiten zugunsten der Beschreibung (wortreichste Spalte) verschoben; lange
// Werte brechen in ihrer Zeile um und lassen sie wachsen, statt in den Kopf
// zu ragen.
#let standards-table = {
  let widths = (62pt, 150pt, 70pt, 62pt, 78pt, 113pt)
  let cell(h, size, body, ..args) = box(height: h, width: 100%, align(center + horizon, jr(size, body, ..args)))
  let row-cell(body) = box(width: 100%, inset: (x: 2pt, y: 3.35pt), align(center + horizon, jr(8pt, body)))
  table(
    columns: widths, inset: 0pt, align: center + horizon,
    stroke: (x, y) => if y == 0 { (top: 0.75pt) } else if y == 1 { (bottom: 0.75pt) } else { none },
    table.header(
      ..("Inv.Nr", "Beschreibung", "Hersteller", "Typ", "nächste Kal", "Kalibrierscheinnummer")
        .map(t => cell(17pt, 8pt, t, weight: "bold")),
      ..("Inventory No", "Description", "Manufacturer", "Type", "Cal Due", "Calibration certificate no.")
        .map(t => cell(15pt, 7pt, t, style: "italic")),
    ),
    ..get("standards", fallback: ()).map(s => (get("asset_number", from: s), get("description", from: s),
      get("manufacturer", from: s), get("model", from: s),
      month-name(get("next_calibration_date", from: s)),
      get("certificate_number", from: s)).map(row-cell)).flatten(),
  )
}
#band("ShowGroup1StandardsTraceability", 50pt, 8pt, "Verwendete Normale / Rückführung", 284pt, 8pt,
  "Standards used / traceability", body: standards-table, body-y: 32pt, body-h: 15pt)

#if on("ShowGroup1StandardsTraceability") { pagebreak(weak: true) }
// Einleitung der Messergebnisse: im JRXML zwei Felder, der erste Satz bei
// y 32, der Rest bei y 46 (je 14 pt, der Rest wächst).
#if on("ShowGroup1ResultsIntro") { context {
  let own = param("Results_description")
  let full = if own != "" { own.replace("/n", "\n").replace("\\n", "\n") } else if de {
    "Die Messergebnisse sind ab Seite {0} wiedergegeben. Alle angegebenen Messergebnisse beschreiben den kalibrierten Gegenstand zum Zeitpunkt und am Ort der Kalibrierung. Eine Aussage über das Langzeitverhalten ist damit nicht verbunden."
  } else {
    "The measurement results are listed from page {0} on. All listed results describe the unit under test at the time and site of the calibration. A statement about the long-term stability is not included."
  }
  // Satzende wie im JRXML (Results_intro_head): bis zum ersten ". "
  let cut = full.position(". ")
  let (head, tail) = if cut == none { (full, "") } else { (full.slice(0, cut + 1), full.slice(cut + 2)) }
  let fill(t) = t.split("{0}").map(html).join(results-page)
  let head-b = block(width: 535pt, body-text(fill(head)))
  let tail-b = block(width: 535pt, body-text(fill(tail)))
  let grow = calc.max(0pt, measure(head-b).height - 14pt) + calc.max(0pt, measure(tail-b).height - 14pt)
  block(width: 100%, height: 67pt + grow, breakable: false, above: 0pt, below: 0pt, {
    param-mark(("ShowGroup1ResultsIntro", "Results_description"), 535pt, 67pt + grow)
    band-head(8pt, "Messergebnisse", 131pt, 6pt, "Measurements results")
    place(top + left, dy: 32pt, head-b)
    place(top + left, dy: 46pt + calc.max(0pt, measure(head-b).height - 14pt), tail-b)
  })
} }
#band("ShowGroup1MeasurementUncertainty", params: ("Uncertainty_description",), 64pt, 4pt, "Messunsicherheiten", 178pt, 3pt, "Uncertainty of measurements",
  // Vorgabe wörtlich aus dem JRXML, samt seiner festen Umbrüche (<br/>).
  body: blocks-or("Text_blocks_uncertainty", text-or("Uncertainty_description", html(if de {
    "Angegeben ist die erweiterte Messunsicherheit, die sich aus der Standardmessunsicherheit durch Multiplikation<br/>mit dem Erweiterungsfaktor k = 2 ergibt. Sie wurde gemäß EA-4/02 M: 2022 Ermittlung der Messunsicherheit bei<br/>Kalibrierungen und JCGM 104:2009 Leitfaden zur Angabe der Messunsicherheit (GUM) ermittelt. Der Wert der<br/>Messgröße liegt mit einer Wahrscheinlichkeit von > 95 % im zugeordneten Werteintervall.<br/><br/><i>The uncertainties shown are the expanded uncertainties, which are calculated from the standard uncertainties, multiplied by a<br/>coverage factor k = 2. They were calculated in accordance with EA-4/02 M: 2022 Evaluation of the uncertainty of measurement<br/>in calibration and JCGM104:2009 Guide to the expression of uncertainty in measurement (GUM). The measured value is within<br/>the corresponding interval with a probability of > 95%.</i><br/><br/>Die Messunsicherheiten wurden mit der Software „GUM-Workbench“ abgeschätzt, die Ergebnisse werden<br/>dokumentiert.<br/><br/><i>The calculations of uncertainty were performed using the software „GUM-Workbench“, the results are documented.</i>"
  } else {
    "<i>The uncertainties shown are the expanded uncertainties, which are calculated from the standard uncertainties, multiplied by a<br/>coverage factor k = 2. They were calculated in accordance with EA-4/02 M: 2022 Evaluation of the uncertainty of measurement<br/>in calibration and JCGM104:2009 Guide to the expression of uncertainty in measurement (GUM). The measured value is within<br/>the corresponding interval with a probability of > 95%.</i><br/><br/><i>The calculations of uncertainty were performed using the software „GUM-Workbench“, the results are documented.</i>"
  }))), body-y: 30pt, body-h: 30pt)
// Legende nach der Entscheidungsregel: calServer setzt Zeichen
// (Conformity_description_2, eines je Zeile) und Texte (_3, ein Absatz je
// Zeichen); leer gelten die V1-Vorgaben. Zeichen und Absatz stehen paarweise
// in einer Zeile, statt wie im JRXML in zwei Feldern, die nur über Leerzeilen
// zueinander passen.
#let legend-symbols = {
  let own = param("Conformity_description_2")
  let raw = if own != "" { own } else { "?\n\n\n!?\n\n\n!\n\n*" }
  raw.replace("/n", "\n").replace("\\n", "\n").replace("\r", "")
    .replace(regex("(?i)<br\s*/?>"), "\n").split("\n").map(t => t.trim()).filter(t => t != "")
}
#let legend-texts = {
  let own = param("Conformity_description_3")
  let raw = if own != "" { own } else if de {
    "Messwert innerhalb der Herstellerspezifikationen. Es kann jedoch unter Berücksichtigung der Messunsicherheit keine Konformitätsaussage gemacht werden.\n\nMesswert außerhalb der Herstellerspezifikationen. Es kann jedoch unter Berücksichtigung der Messunsicherheit keine negative Konformitätsaussage gemacht werden.\n\nMesswert außerhalb der Herstellerspezifikationen.\n\nMessergebnisse nicht im Akkreditierungsumfang des Kalibrierlaboratoriums."
  } else {
    "Measured value within tolerance limit. A statement of conformity is not possible, taking the measurement uncertainty into account.\n\nMeasured value out of tolerance. A statement of non-conformity is not possible, taking the measurement uncertainty into account.\n\nMeasured value out of tolerance.\n\nMeasurement results that are not covered by the DAkkS accreditation."
  }
  // Zwei und mehr Umbrüche trennen die Absätze. Ein Umbruch am Anfang oder
  // Ende eines Absatzes (V1-Werte, die Texte über Leerzeilen an die Zeichen
  // angeglichen haben) fällt weg, sonst steht der Text eine Zeile unter
  // seinem Zeichen.
  raw.replace("/n", "\n").replace("\\n", "\n").replace("\r", "")
    .replace(regex("(?i)(\s*<br\s*/?>\s*){2,}"), "\n\n").split(regex("\n\s*\n"))
    .map(t => t.replace(regex("(?i)^(\s*<br\s*/?>)+|(<br\s*/?>\s*)+$"), "").trim()).filter(t => t != "")
}
// Konformität: Einleitung bei y 30, Legende bei y 100 (Zeichen 48 pt breit,
// Texte ab x 55, 480 pt breit), Band 186 pt; die Legende lässt es wachsen.
#if on("ShowGroup1Conformity") { context {
  let intro = block(width: 535pt, body-text(text-or("Conformity_description_1", if de [Sofern
    Konformitätsaussagen erfolgen, werden diese unter Berücksichtigung der Messunsicherheit gemacht.
    \ Einschränkungen werden wie folgt gekennzeichnet:] else [If statements of conformity are made,
    they consider the uncertainty of measurement. \ Limitations are marked as follows:])))
  let n = calc.max(legend-symbols.len(), legend-texts.len())
  let legend = block(width: 535pt, body-text(grid(columns: (55pt, 480pt), row-gutter: 1.164 * 10pt,
    ..range(n).map(i => (html(legend-symbols.at(i, default: "")), html(legend-texts.at(i, default: "")))).flatten())))
  // Wie Jasper rechnet: Einleitung und Legende stehen in 10 pt hohen Rahmen
  // (Felder darin 20 bzw. 80 pt); das Band wächst um den Überstand des
  // größeren Rahmens über diese 10 pt, nicht über die Feldhöhe.
  let grow = calc.max(0pt, measure(intro).height - 10pt, measure(legend).height - 10pt)
  block(width: 100%, height: 186pt + grow, breakable: false, above: 0pt, below: 0pt, {
    param-mark(("ShowGroup1Conformity", "Conformity_description_1", "Conformity_description_2",
      "Conformity_description_3"), 535pt, 186pt + grow)
    band-head(4pt, "Konformität", 106pt, 3pt, "Conformity")
    place(top + left, dy: 30pt, intro)
    place(top + left, dy: 100pt, legend)
  })
} }
// Kein Seitenwechsel davor: im JRXML fließt der Abschnitt hinter die
// Konformität und bricht nur um, wenn die Seite voll ist.
#band("ShowGroup1AdditionalInformation", params: ("Additional_information",), 55pt, 3pt, "Weitere Hinweise", 137pt, 2pt, "Additional information",
  body: blocks-or("Text_blocks_notes", text-or("Additional_information", if not de [The Deutsche Akkreditierungsstelle GmbH is a
    signatory to the EA and ILAC agreements on mutual recognition of calibration certificates.
    Other signatories are listed on the EA (www.european-accreditation.org) and ILAC
    (www.ilac.org) websites.] else [Die Deutsche Akkreditierungsstelle GmbH ist Unterzeichner
    der EA- und ILAC-Abkommen zur gegenseitigen Anerkennung von Kalibrierscheinen. Weitere
    Unterzeichner sind auf den Seiten von EA (www.european-accreditation.org) und ILAC
    (www.ilac.org) gelistet.])), body-y: 25pt, body-h: 25pt)

// ---------- Messergebnisse (Results.jrxml) ----------
// Spaltenvariante über MeasurementDetails, Regeln und Kopfzeilen wie im
// Unterbericht; der Nachbau steht in results.typ.
#if on("ShowGroup1ResultsDetails") [
#pagebreak(weak: true)
// Kopf wie das ResultsGroup-Band: Überschrift bei y 17, Untertitel bei x 149/
// y 15 (je 20 pt, unten bündig), ExpUncType ab y 39 (20 pt, wächst mit),
// Tabelle ab y 57.
#context {
  let exp = param("ExpUncType").replace("/n", "\n").replace("\\n", "\n")
  let e = block(width: 535pt, body-text(exp))
  let grow = if exp != "" { calc.max(0pt, measure(e).height - 20pt) } else { 0pt }
  block(width: 100%, height: 57pt + grow, breakable: false, above: 0pt, below: 0pt, {
    place(top + left, [#metadata("results") <results-start>])
    param-mark(("ShowGroup1ResultsDetails", "ExpUncType", "MeasurementDetails", "ModernResultsHeader"),
      535pt, 57pt + grow)
    band-head(17pt, "Messergebnisse", 133pt, 15pt, "Measurements results")
    if exp != "" { place(top + left, dy: 39pt, e) }
  })
}
#block(above: 0pt, below: 0pt, results-table(get("results", fallback: ()), variant: param("MeasurementDetails", fallback: "1"),
  modern: upper(param("ModernResultsHeader", fallback: "Y")) != "N"))
// summary-Band: 28 pt, Schlussvermerk bei y 8 in 14 pt.
#block(height: 28pt, above: 0pt, below: 0pt, breakable: false, {
  place(top + left, dy: 8pt, param-mark("Results_end_note", 535pt, 14pt))
  place(top + left, dy: 8pt, box(width: 535pt, height: 14pt,
    align(center + top, jr(8pt, param("Results_end_note", fallback: "---Ende des Ergebnisberichts---")))))
})
]
