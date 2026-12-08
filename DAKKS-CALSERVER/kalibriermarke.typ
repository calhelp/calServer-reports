// DAkkS-Kalibriermarke (Marke mit Haken-Symbol): Symbol, Datenkasten mit
// Scheinnummer, Akkreditierungszeichen, Kalibrierdatum und optional nächster
// Kalibrierung, optional QR-Code. Quer: Symbol | Daten | QR nebeneinander,
// hoch: untereinander. Die Maße folgen der DAkkS-Vorlage (in Pixeln der
// Vorlage gemessen, `s` = Punkt je Pixel).
//
// Das Symbol selbst liegt nicht im öffentlichen Repository: die DAkkS stellt
// die Bilddateien nur akkreditierten Laboren zur Verfügung. Das Paket bringt
// Platzhalter mit, das Labor ersetzt kalibriermarke/symbol-farbig.png und
// symbol-schwarz.png durch seine Dateien (siehe README).

#import "vendor/tiaoma/lib.typ": qrcode

#let mark-symbol-file(kind) = if kind == "black" { "kalibriermarke/symbol-schwarz.png" } else { "kalibriermarke/symbol-farbig.png" }

// form: "horizontal" | "vertical"; symbol: "color" | "black" | "none";
// next: none oder Text; qr: none oder der Inhalt des QR-Codes;
// labels: (cal-date, next-cal).
#let dakks-mark(number, dk, cal, next: none, qr: none, form: "horizontal",
  symbol: "color", labels: ("Kalibrierdatum", "Nächste Kalibrierung"), s: 0.6pt) = {
  let px(n) = n * s
  let cell-stroke = px(1.6)
  let t(size, body, ..args) = text(size: px(size), top-edge: 0.928em, bottom-edge: -0.236em, ..args, body)
  let cell(h, body) = box(width: px(99), height: px(h), align(center + horizon, body))
  let data = box(stroke: cell-stroke, std.stack(
    cell(29, t(14, number)),
    line(length: px(99), stroke: cell-stroke),
    cell(32, { set par(leading: 0pt, spacing: 0pt); t(13, dk) }),
    line(length: px(99), stroke: cell-stroke),
    cell(29, { set par(leading: 0pt, spacing: 0pt); t(9, labels.at(0)); linebreak(); t(13, cal) }),
    ..if next != none { (
      line(length: px(99), stroke: cell-stroke),
      cell(31, { set par(leading: 0pt, spacing: 0pt); t(9, labels.at(1)); linebreak(); t(13, next) }),
    ) },
  ))
  let sym = if symbol != "none" { image(mark-symbol-file(symbol), alt: "DAkkS-Symbol", width: px(if form == "vertical" { 86 } else { 78 })) }
  let code = if qr != none and qr != "" { box(width: px(90), height: px(90), qrcode(qr, width: px(90))) }
  let parts = (sym, data, code).filter(p => p != none)
  let body = if form == "vertical" {
    std.stack(dir: ttb, spacing: px(8), ..parts.map(p => align(center, p)))
  } else {
    grid(columns: parts.len(), column-gutter: px(9), align: horizon, ..parts)
  }
  box(stroke: px(2.2), radius: px(4), inset: (x: px(8), y: px(8)), body)
}
