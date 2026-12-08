// STICKER-CAL-INV-ZEBRA-CALSERVER: Inventar-/Kalibrier-Etikett für Zebra
// ZD621 30×15 mm (240×120 pt), Nachbau von STICKER-CAL-INV-ZEBRA-JSON-SAMPLE.
// Vertrag inventory-datasheet; im Stapeldruck kommen die Etiketten als Liste
// unter "stickers" (select), je Etikett eine Seite.
#import "jr.typ": *
#import "codes.typ": *

#set document(title: "Inventar-/Kalibrier-Etikett")
#set text(font: "DejaVu Sans", size: 6pt, lang: "de", hyphenate: false)
#set page(width: 240pt, height: 120pt, margin: 0pt)

#let trimmed(v) = if v == none { "" } else { str(v).trim() }
#let label(r) = {
  let raw = r.at("barcode", default: none)
  let bv = if type(raw) == dictionary { trimmed(raw.at("value", default: none)) } else { "" }
  let code = if bv != "" { bv } else { trimmed(get("device.asset_number", from: r)) }
  let sym = if type(raw) == dictionary and raw.at("type", default: none) != none { raw.type } else { "datamatrix" }
  let has = code != ""
  let loc2 = get("device.active_location.location_2", from: r)
  let bar = if not has { none }
    else if sym == "qrcode" { el(6pt, 20pt, 80pt, 80pt, qr-box(code, 80pt, ecc: 1), kind: "box") }
    else if sym == "datamatrix" { el(6pt, 20pt, 80pt, 80pt, dm-box(code, 80pt), kind: "box") }
    else if sym == "code128" { el(6pt, 34pt, 80pt, 52pt, linear-box(code128, code, 80pt, 44.3pt, 6.4pt), kind: "box") }
    else if sym == "code39" { el(6pt, 34pt, 80pt, 52pt, linear-box(code39, code, 80pt, 45.8pt, 5.9pt), kind: "box") }
  band(120pt, (
    bar,
    if has { el(6pt, 102pt, 80pt, 10pt, [Inventar-Nr.], size: 6pt, ha: center) },
    el(94pt, 6pt, 140pt, 12pt, get("device.asset_number", from: r), size: 9pt, weight: "bold"),
    el(94pt, 20pt, 140pt, 10pt, get("customer.name", from: r), size: 6pt),
    el(94pt, 32pt, 140pt, 10pt, "Kostenstelle: " + get("device.cost_center", from: r), size: 6pt),
    el(94pt, 44pt, 140pt, 10pt, "Ort: " + get("device.active_location.location_1", from: r)
      + (if loc2 == "" { "" } else { " / " + loc2 }), size: 6pt),
    hline(94pt, 58pt, 140pt),
    el(94pt, 62pt, 70pt, 10pt, [Kalibriert:], size: 6pt),
    el(164pt, 62pt, 70pt, 10pt, get("device.last_calibration_date", from: r), size: 6pt, weight: "bold", ha: right),
    el(94pt, 76pt, 70pt, 10pt, [Nächste Kal.:], size: 6pt),
    el(164pt, 76pt, 70pt, 12pt, get("device.next_calibration_date", from: r), size: 8pt, weight: "bold", ha: right),
  ))
}

#for (i, r) in records.enumerate() {
  if i > 0 { pagebreak() }
  label(r)
}
