// STICKER-DAKKS-18MM-CALSERVER: DAkkS-Kalibrieraufkleber 18 mm (51×70 pt),
// Nachbau von STICKER-DAKKS-18MM-JSON-SAMPLE. Vertrag calibration-certificate;
// im Stapeldruck kommen die Aufkleber als Liste unter "stickers" (select).
#import "jr.typ": *

#set document(title: "DAkkS-Kalibrieraufkleber 18 mm")
#set text(font: "DejaVu Sans", size: 5pt, lang: "de", hyphenate: false)
#set page(width: 51pt, height: 70pt, margin: 0pt)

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
  let cert = field(r, "calibration.certificate_display")
  let mark = has-mark(r)
  band(70pt, (
    el(1pt, 1pt, 49pt, 68pt, none, kind: "rect", stroke: 1pt),
    hline(1pt, 30pt, 49pt, stroke: 0.75pt),
    hline(1pt, 50pt, 49pt, stroke: 0.75pt),
    if mark { t(3pt, 4pt, 45pt, 9pt, mark1(r), 6) },
    if mark { t(3pt, 13pt, 45pt, 16pt, mark2(r), 8, weight: "bold") },
    if not mark and cert != "" { s(3pt, 5pt, 45pt, 7pt, [Schein-Nr.], 5) },
    if not mark and cert != "" { t(3pt, 13pt, 45pt, 15pt, cert, 8, weight: "bold") },
    s(3pt, 31pt, 45pt, 6pt, [Kalibriert], 5),
    t(3pt, 37pt, 45pt, 12pt, ym(field(r, "calibration.calibration_date")), 9, weight: "bold"),
    s(3pt, 51pt, 45pt, 6pt, [Nächste], 5),
    t(3pt, 57pt, 45pt, 12pt, ym(field(r, "calibration.next_calibration_date")), 9),
  ))
}

#for (i, r) in records.enumerate() {
  if i > 0 { pagebreak() }
  label(r)
}
