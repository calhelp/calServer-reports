// STICKER-INV-40X30MM-QR-CALSERVER: Inventaraufkleber 40×30 mm mit QR-Code
// (113×85 pt), Nachbau von STICKER-INV-40X30MM-QR-JSON-SAMPLE. Vertrag
// inventory-datasheet; der QR trägt qr.url (Geräte-Link), ohne Link steht
// rechts die Inventarnummer groß. Im Stapeldruck kommen die Aufkleber als
// Liste unter "stickers" (select).
#import "jr.typ": *
#import "codes.typ": *

#set document(title: "Inventaraufkleber 40×30 mm")
#set text(font: "DejaVu Sans", size: 5pt, lang: "de", hyphenate: false)
#set page(width: 113pt, height: 85pt, margin: 0pt)

#let trimmed(v) = if v == none { "" } else { str(v).trim() }
#let field(r, path) = trimmed(get(path, from: r))
// "2026-06-30" wird "2026-06" (substring(0, 7)), kürzer bleibt leer.
#let ym(v) = if v.len() < 7 { "" } else { v.slice(0, 7) }
// Akkreditierungszeichen: Zeile 1 nur das erste Wort, Zeile 2 mit "\n" oder
// "/n" als Umbruch.
#let mark1(r) = { let m = field(r, "accreditation.mark_number_1"); if m == "" { "" } else { m.split(regex("\\s+")).at(0) } }
#let mark2(r) = trimmed(get("accreditation.mark_number_2", from: r).replace("/n", "\n").replace("\\n", "\n"))
#let has-mark(r) = field(r, "accreditation.mark_number_1") != "" or field(r, "accreditation.mark_number_2") != ""
#let t(x, y, w, h, body, size, ..a) = el(x, y, w, h, body, size: size * 1pt, ha: center, va: horizon, scale-font: true, ..a)
#let s(x, y, w, h, body, size, ..a) = el(x, y, w, h, body, size: size * 1pt, ha: center, va: horizon, ..a)
#let label(r) = {
  let desc = field(r, "device.description")
  let man = field(r, "device.manufacturer")
  let model = field(r, "device.model")
  let what = if desc != "" { desc } else { man + (if man != "" and model != "" { " " } else { "" }) + model }
  let bv = field(r, "barcode.value")
  let readable = if bv != "" { bv } else { field(r, "device.asset_number") }
  let next = field(r, "device.next_calibration_date")
  let code = field(r, "qr.url")
  let deep = code != ""
  band(85pt, (
    el(2pt, 2pt, 109pt, 81pt, none, kind: "rect", stroke: 1pt),
    vline(55pt, 2pt, 81pt, stroke: 0.75pt),
    hline(2pt, 28pt, 53pt, stroke: 0.75pt),
    hline(2pt, 52pt, 53pt, stroke: 0.75pt),
    s(5pt, 4pt, 47pt, 6pt, [Inventar-Nr.], 5),
    t(4pt, 11pt, 49pt, 15pt, field(r, "device.asset_number"), 10, weight: "bold"),
    t(4pt, 30pt, 49pt, 20pt, what, 4.5),
    if next != "" { s(4pt, 54pt, 49pt, 7pt, [Nächste Kal.], 5) },
    t(4pt, 63pt, 49pt, 12pt, next, 9, weight: "bold"),
    if deep { el(58pt, 6pt, 50pt, 50pt, qr-box(code, 50pt, ecc: 2), kind: "box") },
    if deep { s(56pt, 58pt, 54pt, 8pt, [Gerät scannen], 5) },
    if not deep { s(56pt, 24pt, 54pt, 10pt, [Inventar-Nr.], 7) },
    if not deep { t(56pt, 36pt, 54pt, 26pt, readable, 14, weight: "bold") },
    if deep { t(56pt, 66pt, 54pt, 13pt, readable, 8, weight: "bold") },
  ))
}

#for (i, r) in records.enumerate() {
  if i > 0 { pagebreak() }
  label(r)
}
