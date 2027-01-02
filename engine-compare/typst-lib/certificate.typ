// certificate.typ: Bausteine des Kalibrierscheins für Vorlagen als Layout
// und den KI-Berichtseditor (ADR 2026-12-19, Bausteine). design.typ lädt
// die Datei nur, wenn ein Layout einen dieser Bausteine nutzt:
//
//   text_blocks   Textbausteine eines Abschnitts mit Bildern (JSON-Liste,
//                 die calServer je Abschnitt in einen Parameter legt)
//   environment   Umgebungsbedingungen: Temperatur, Feuchte, Luftdruck
//   standards     verwendete Normale und ihre Rückführung
//   legend        Legende der Konformitätsaussagen (Zeichen und Text)
//
// Gesetzt wie der handgeschriebene DAkkS-Kalibrierschein bis 2026-12: Text
// 10 pt mit dem Zeilenmaß von Jasper, Absätze eine Zeile auseinander.
#import "jr.typ": *

// Sprache des Scheins: calServer setzt den Parameter Sprache ("Deutsch"
// oder "Englisch") aus der Sprache der Kalibrierung; ohne Wert entscheidet
// die Locale des Auftrags, nicht die Vorgabe des Katalogs.
#let cert-de = {
  let s = (from-file + from-inputs).at("Sprache", default: none)
  if s != none and str(s) != "" { str(s) == "Deutsch" } else { de }
}
#let ctr(de-text, en-text) = if cert-de { de-text } else { en-text }

// Fließtext eines Abschnitts.
#let running(body) = {
  set text(size: 10pt, ..jr-edges)
  set par(leading: 0pt, spacing: 1.164em, justify: false)
  body
}

// ── Textbausteine mit Bildern ──
// calServer setzt je Abschnitt Text_blocks_<abschnitt> als JSON-Liste aus
// {kind: "text", html} und {kind: "image", image: <base64>, width: 25|50|75|100,
// position, caption}, nur wenn ein Bild darin ist. Bilder verhältnistreu
// auf ihren Anteil an der Breite, kleinere bleiben kleiner;
// Bildunterschrift 8 pt, 8 pt Abstand zwischen den Einträgen.
//
// Lage (`position`, ab Vertrag 1.20; fehlt sie, links):
//  - left, center, right: das Bild allein in seiner Zeile;
//  - left_with_text, right_with_text: der direkt folgende Texteintrag steht
//    in einer Spalte neben dem Bild (12 pt Abstand), ohne folgenden Text
//    steht das Bild allein links bzw. rechts;
//  - beside_previous: in derselben Zeile wie das Bild davor, die Zeile folgt
//    der Lage ihres ersten Bilds. Passen die Bilder samt Abständen nicht in
//    die Breite, werden sie gemeinsam verkleinert.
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
#let _tb-gutter = 12pt
#let _tb-with-text = ("left_with_text", "right_with_text")
// Ein Bild mit Bildunterschrift in der Breite `w`.
#let _tb-figure(r, w) = {
  let caption = str(r.at("caption", default: "")).trim()
  let alt = if caption != "" { caption.replace(regex("<[^>]*>"), " ").replace(regex("\\s+"), " ").trim() } else { ctr("Abbildung", "Figure") }
  block(width: w, above: 0pt, below: 0pt, align(left, {
    image(r.data, width: 100%, alt: alt)
    if caption != "" {
      v(2pt, weak: false)
      block(width: 100%, above: 0pt, below: 0pt, text(size: 8pt, html(caption)))
    }
  }))
}
#let text-blocks(rows, width) = {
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
    } else if position in _tb-with-text and next != none and next.kind == "text" {
      lines.push((kind: "beside", side: if position == "right_with_text" { "right" } else { "left" }, image: img, html: next.html))
      taken = true
    } else {
      let align = if position == "center" { "center" } else if position in ("right", "right_with_text") { "right" } else { "left" }
      lines.push((kind: "images", align: align, images: (img,)))
    }
  }
  // Breite eines Bilds: sein Anteil an der Breite, ein kleineres bleibt
  // kleiner (ein Pixel je Punkt).
  let natural(img) = {
    let limit = width * calc.min(100, calc.max(1, int(img.at("width", default: 100)))) / 100
    calc.min(measure(image(img.data)).width, limit)
  }
  for (n, line) in lines.enumerate() {
    if n > 0 { v(8pt, weak: false) }
    if line.kind == "text" {
      block(width: 100%, above: 0pt, below: 0pt, html(line.html))
    } else if line.kind == "beside" {
      context {
        let w = natural(line.image)
        let fig = _tb-figure(line.image, w)
        let body = block(width: 100%, above: 0pt, below: 0pt, html(line.html))
        grid(
          columns: if line.side == "right" { (1fr, w) } else { (w, 1fr) },
          column-gutter: _tb-gutter,
          ..if line.side == "right" { (body, fig) } else { (fig, body) },
        )
      }
    } else {
      context {
        let widths = line.images.map(natural)
        let gaps = _tb-gutter * (widths.len() - 1)
        let total = widths.fold(0pt, (a, b) => a + b)
        let room = width - gaps
        let factor = if total > room { room / total } else { 1 }
        let figs = line.images.zip(widths).map(((img, w)) => _tb-figure(img, w * factor))
        let row = stack(dir: ltr, spacing: _tb-gutter, ..figs)
        block(width: 100%, above: 0pt, below: 0pt,
          align(if line.align == "center" { center } else if line.align == "right" { right } else { left }, row))
      }
    }
  }
}
// Die Liste aus dem Parameter `name`; ohne Einträge nichts.
#let text-blocks-of(name, width) = {
  let raw = str(param(name)).trim()
  if raw == "" { return [] }
  let rows = json(bytes(raw))
  if type(rows) == array and rows.len() > 0 { block(width: width, running(text-blocks(rows, width))) } else { [] }
}

// ── Umgebungsbedingungen ──
// Temperatur und Feuchte aus dem Messplatz (environment.working_hours als
// „Temperatur|Feuchte“), sonst aus dem Parameter environmental_conditions
// in derselben Form, sonst die an der Kalibrierung erfassten Werte mit
// Einheit; dazu der Luftdruck der Kalibrierung, wenn eingetragen (sonst
// fällt die Zeile weg). Zeilen im Abstand von 16 pt, Wert ab 148 pt.
#let _env-value(from, i, measured, unit) = {
  let pick(raw) = { let parts = str(raw).split("|"); parts.at(i, default: "").trim() }
  let a = pick(get("environment.working_hours", from: from))
  if a != "" { return a }
  // Ein Ressourcenname ohne Trenner (aufgelöst landet er in working_hours)
  // wird nie als Temperatur gedruckt.
  let own = str(param("environmental_conditions"))
  let b = if own.contains("|") { pick(own) } else { "" }
  if b != "" { return b }
  let m = str(get(measured, from: from)).trim()
  if m != "" { m + " " + unit } else { "" }
}
#let environment-rows(from, width, label-w: 148pt) = {
  let rows = (
    (ctr("Umgebungstemperatur:", "Temperature:"), _env-value(from, 0, "calibration.temperature", "°C")),
    (ctr("Relative Luftfeuchte:", "Humidity:"), _env-value(from, 1, "calibration.humidity", "%")),
  )
  let p = str(get("calibration.pressure", from: from)).trim()
  if p != "" and p != "none" {
    rows.push((ctr("Luftdruck:", "Air pressure:"), if p.match(regex("[A-Za-z]")) != none { p } else { p + " hPa" }))
  }
  block(width: width, height: rows.len() * 16pt, above: 0pt, below: 0pt, {
    for (i, (label, value)) in rows.enumerate() {
      place(top + left, dy: i * 16pt, box(width: label-w, jr(10pt, label)))
      place(top + left, dx: label-w, dy: i * 16pt, box(width: width - label-w, jr(10pt, value)))
    }
  })
}

// ── Verwendete Normale ──
// Kopf zweisprachig (17 + 15 pt) zwischen zwei Linien, Zeilen mindestens
// 16 pt, Werte mittig; lange Werte brechen in ihrer Zeile um. Die
// nächste Kalibrierung als Monat und Jahr in der Sprache des Auftrags.
#let _monate = if lower(locale).starts-with("en") {
  ("January", "February", "March", "April", "May", "June", "July",
   "August", "September", "October", "November", "December")
} else {
  ("Januar", "Februar", "März", "April", "Mai", "Juni", "Juli",
   "August", "September", "Oktober", "November", "Dezember")
}
#let _month-name(s) = {
  if type(s) != str or s.len() < 7 { return "" }
  let p = s.split("-")
  let m = int(p.at(1, default: "0"))
  if m < 1 or m > 12 { return s }
  _monate.at(m - 1) + " " + p.at(0)
}
#let standards-table(from, width) = {
  // Anteile wie die Breiten 62/150/70/62/78/113 pt bei 535 pt.
  let widths = (62, 150, 70, 62, 78, 113).map(w => width * w / 535)
  let cell(h, size, body, ..args) = box(height: h, width: 100%, align(center + horizon, jr(size, body, ..args)))
  let row-cell(body) = box(width: 100%, inset: (x: 2pt, y: 3.35pt), align(center + horizon, jr(8pt, body)))
  let rows = get("standards", from: from, fallback: ())
  let rows = if type(rows) == array { rows.filter(r => type(r) == dictionary) } else { () }
  table(
    columns: widths, inset: 0pt, align: center + horizon,
    stroke: (x, y) => if y == 0 { (top: 0.75pt) } else if y == 1 { (bottom: 0.75pt) } else { none },
    table.header(
      ..("Inv.Nr", "Beschreibung", "Hersteller", "Typ", "nächste Kal", "Kalibrierscheinnummer")
        .map(t => cell(17pt, 8pt, t, weight: "bold")),
      ..("Inventory No", "Description", "Manufacturer", "Type", "Cal Due", "Calibration certificate no.")
        .map(t => cell(15pt, 7pt, t, style: "italic")),
    ),
    ..rows.map(s => (get("asset_number", from: s), get("description", from: s),
      get("manufacturer", from: s), get("model", from: s),
      _month-name(get("next_calibration_date", from: s)),
      get("certificate_number", from: s)).map(row-cell)).flatten(),
  )
}

// ── Legende der Konformitätsaussagen ──
// Zeichen aus Conformity_description_2 (eines je Zeile), Texte aus
// Conformity_description_3 (ein Absatz je Zeichen); leer gelten die
// V1-Vorgaben. Zeichen und Absatz stehen paarweise in einer Zeile, das
// Zeichen in einer Spalte von 55 pt. Ein Schein ohne Akkreditierung
// (Parameter Accredited = N) erklärt kein „*“: es kennzeichnet Punkte
// außerhalb des Akkreditierungsumfangs, und results.typ druckt es dort nicht.
#let _legend-symbols() = {
  let own = param("Conformity_description_2")
  let raw = if own != "" { own } else { "?\n\n\n!?\n\n\n!\n\n*" }
  raw.replace("/n", "\n").replace("\\n", "\n").replace("\r", "")
    .replace(regex("(?i)<br\s*/?>"), "\n").split("\n").map(t => t.trim()).filter(t => t != "")
}
#let _legend-texts() = {
  let own = param("Conformity_description_3")
  let raw = if own != "" { own } else if cert-de {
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
#let conformity-legend(width, symbol-w: 55pt) = {
  let symbols = _legend-symbols()
  let texts = _legend-texts()
  let n = calc.max(symbols.len(), texts.len())
  let rows = range(n).map(i => (symbols.at(i, default: ""), texts.at(i, default: "")))
  let rows = if param("Accredited") == "N" { rows.filter(r => r.at(0) != "*") } else { rows }
  block(width: width, above: 0pt, below: 0pt, running(grid(columns: (symbol-w, width - symbol-w), row-gutter: 1.164 * 10pt,
    ..rows.map(r => r.map(html)).flatten())))
}
