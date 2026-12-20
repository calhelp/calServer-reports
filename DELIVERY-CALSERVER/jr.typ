// jr.typ: gemeinsame Bausteine der Pakete <NAME>-CALSERVER.
//
// Quelle: die gemeinsame Bibliothek unter engine-compare/ in calServer-reports.
// Jedes Paket trägt eine Kopie (Pakete sind flach und eigenständig, der Runner
// lädt nichts nach); ein Skript unter scripts/ verteilt sie, der
// Engine-Vergleich prüft, dass alle Kopien gleich sind. Dort ändern, dann
// verteilen.
//
// Inhalt: Datensatz und Parameter lesen wie der report-runner sie übergibt,
// Text mit dem Zeilenmaß von JasperReports, und Bänder wie im JRXML (feste
// Höhe, Elemente an festen Stellen, StretchHeight und positionType="Float").

// ---------- Datensatz und Parameter ----------
// Der Runner legt den Datensatz unter /_runner/data.json und die Parameter
// unter /_runner/params.json ab; ohne Runner gelten die Beispieldaten.
#let d = json(sys.inputs.at("data", default: "sample-data.json"))

// Datensätze eines Laufs: mit select (Etikettenstapel: "stickers") die
// Einträge dieser Liste, sonst der Datensatz selbst als einziger.
#let records = {
  let sel = sys.inputs.at("select", default: "")
  if sel != "" {
    let v = d
    for key in sel.split(".") { v = if type(v) == dictionary { v.at(key, default: ()) } else { () } }
    if type(v) == array { v } else { () }
  } else if type(d) == array { d } else { (d,) }
}

// Werte in dieser Reihenfolge, das Spätere gewinnt: "default" aus dem
// Katalog parameters.json, params.json (Berichtsvariablen, Werte am
// Dokument), einzelne --input Name=Wert (Live-Editor).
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
#let on(name, fallback: "Y") = upper(param(name, fallback: fallback)) == "Y"
#let locale = sys.inputs.at("locale", default: "de-DE")
#let de = not lower(locale).starts-with("en")
#let tr(de-text, en-text) = if de { de-text } else { en-text }

// Wert unter einem Punkt-Pfad ("device.asset_number") oder fallback. Zahlen
// kommen als Text. Fehlt ein Feld, bleibt es leer, statt abzubrechen.
#let get(path, from: d, fallback: "") = {
  let v = from
  for key in path.split(".") {
    if type(v) == dictionary and key in v { v = v.at(key) } else { return fallback }
  }
  if v == none { fallback } else if type(v) in (int, float) { str(v) } else { v }
}
#let present(v) = v != none and v != ""
#let or-else(v, other) = if present(v) { v } else { other }

// "2026-06-30" (auch mit Uhrzeit) wird "30.06.2026"; alles andere bleibt.
#let iso-date(s) = {
  if type(s) != str or s.len() < 10 { return if s == none { "" } else { s } }
  let p = s.slice(0, 10).split("-")
  if p.len() != 3 { return s }
  p.at(2) + "." + p.at(1) + "." + p.at(0)
}

// Zahl wie java.text.DecimalFormat mit Muster "#,##0.##" (max-dec
// Nachkommastellen höchstens, min-dec mindestens), Tausender- und
// Dezimaltrenner nach der Locale. Rundung HALF_EVEN wie DecimalFormat.
#let fmt-num(v, max-dec: 2, min-dec: 0, group: true) = {
  if v == none or v == "" { return "" }
  let x = if type(v) == str { float(v.replace(",", ".")) } else { float(v) }
  let neg = x < 0
  let x = calc.abs(x)
  let f = calc.pow(10, max-dec)
  let scaled = x * f
  let fl = calc.floor(scaled)
  let frac = scaled - fl
  let n = if calc.abs(frac - 0.5) < 1e-9 { if calc.rem(fl, 2) == 0 { fl } else { fl + 1 } } else { calc.round(scaled) }
  let n = int(n)
  let ip = calc.quo(n, int(f))
  let fp = calc.rem(n, int(f))
  let fs = if max-dec > 0 { str(fp + int(f)).slice(1) } else { "" }
  while fs.len() > min-dec and fs.ends-with("0") { fs = fs.slice(0, fs.len() - 1) }
  let ints = str(ip)
  let (gs, ds) = if de { (".", ",") } else { (",", ".") }
  if group and ints.len() > 3 {
    let parts = ()
    while ints.len() > 3 { parts.insert(0, ints.slice(ints.len() - 3)); ints = ints.slice(0, ints.len() - 3) }
    parts.insert(0, ints)
    ints = parts.join(gs)
  }
  (if neg and (ip != 0 or fs != "") { "-" } else { "" }) + ints + (if fs != "" { ds + fs } else { "" })
}

// HTML aus Textbausteinen (markup="html" bei Jasper): Absatz,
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

// ---------- Text wie ein Jasper-Textfeld ----------
// Jasper (AWT) misst DejaVu mit den hhea-Werten (Oberlänge 0,928 em,
// Unterlänge 0,236 em, Zeilenabstand 1,164 em); ohne Vorgabe gälten die kleineren
// OS/2-Werte. Textfelder haben keinen Innenabstand.
#let jr-edges = (top-edge: 0.928em, bottom-edge: -0.236em)
#let jr(size, body, ..args) = {
  // Jasper bricht gierig um (Zeile für Zeile), nicht absatzweise.
  set par(leading: 0pt, spacing: 0pt, justify: false, linebreaks: "simple")
  text(size: size, ..jr-edges, ..args, body)
}

// ---------- Bänder ----------
// Ein Element des Bands, Koordinaten wie im JRXML (Punkt, relativ zum Band).
// kind: "text" | "line" | "rect" | "box" (beliebiger Inhalt).
// stretch: textAdjust="StretchHeight" (wächst mit dem Text nach unten),
// float: positionType="Float" (rückt um das Wachstum darüberliegender
// Elemente nach unten).
// param: Name (oder Liste) der Parameter, die das Element prägt; die
// Vorschau im Parameter-Editor legt dort einen anklickbaren Rahmen hin.
#let el(x, y, w, h, body, kind: "text", size: 9pt, ha: left, va: top,
  stretch: false, float: false, scale-font: false, param: none, ..style) = (
  x: x, y: y, w: w, h: h, body: body, kind: kind, size: size, ha: ha, va: va,
  stretch: stretch, float: float, scale-font: scale-font, param: param, style: style.named(),
)

// Parameterbereiche (Vorschau im Parameter-Editor): ein unsichtbares
// metadata mit Label <param-area> oben links im Block, mit den Namen der
// Parameter und der Größe des Blocks. Der report-runner fragt die Lage nach
// dem Umbruch ab (nur wenn die Vorschau danach fragt), calServer legt dort
// einen Rahmen hin; ein Klick wählt den Parameter im Editor. Im PDF ändert
// sich nichts.
#let _param-names(p) = if p == none { () } else if type(p) == array { p } else { (p,) }
#let param-mark(names, w, h) = {
  let n = _param-names(names)
  if n.len() > 0 and w > 0pt and h > 0pt {
    place(top + left, [#metadata((params: n, width: w.pt(), height: h.pt())) <param-area>])
  }
}
// Für einen Inhalt beliebiger Größe (Box): misst ihn und markiert ihn.
#let param-area(names, body) = context {
  let m = measure(body)
  box({ param-mark(names, m.width, m.height); body })
}
#let hline(x, y, w, float: false, stroke: 1pt) = el(x, y, w, 0pt, none, kind: "line", float: float, stroke: stroke)
#let vline(x, y, h, float: false, stroke: 1pt) = el(x, y, 0pt, h, none, kind: "vline", float: float, stroke: stroke)

// Jasper richtet ohne Leerzeichen am Zeilenende aus ("Seite 1 von " endet
// rechtsbündig mit "von").
// Java bricht auch nach einem Bindestrich zwischen Buchstaben und Ziffern um
// ("INV-|9000"): ein Umbruchpunkt (U+200B) dahinter gleicht das an.
#let _jbreaks(t) = t.replace(regex("(\\w)-(\\w)"), m => m.captures.at(0) + "-\u{200B}" + m.captures.at(1))
#let _content(e) = if e.kind == "text" {
  jr(e.size, if type(e.body) == str { _jbreaks(e.body.trim(at: end)) } else { e.body }, ..e.style)
} else { e.body }

// Höhe, die ein Element mit seinem Inhalt braucht (nur bei stretch größer).
#let _need(e) = {
  if not e.stretch or e.kind not in ("text", "box") { return e.h }
  // Jasper rundet die gemessene Texthöhe auf ganze Punkt auf.
  calc.max(e.h, calc.ceil(measure(box(width: e.w, _content(e))).height / 1pt - 0.001) * 1pt)
}

// Ein Textfeld ohne Stretch zeigt bei Jasper nur die Zeilen, die ganz in
// seine Höhe passen; der Rest fehlt (nicht nur unsichtbar). Gleiche Zeilen
// wie beim vollen Text, weil der Umbruch gierig ist: längster Wortanfang,
// der noch passt.
#let _fit(e) = {
  if e.kind != "text" or e.stretch or type(e.body) != str { return e }
  let t = _jbreaks(e.body.trim(at: end))
  let tall(s) = measure(box(width: e.w, jr(e.size, s, ..e.style))).height > e.h + 0.01pt
  if not tall(t) { return e }
  let cuts = t.matches(regex("[ \n\u{200B}]")).map(m => m.start)
  let (lo, hi) = (0, cuts.len())  // lo passt (leer), hi ungeprüft
  while lo < hi {
    let mid = calc.div-euclid(lo + hi + 1, 2)
    if tall(t.slice(0, cuts.at(mid - 1))) { hi = mid - 1 } else { lo = mid }
  }
  let body = if lo == 0 { "" } else { t.slice(0, cuts.at(lo - 1)).trim(at: end) }
  (..e, body: body)
}

// textAdjust="ScaleFont" wie JRFillTextElement: passt der Text nicht ganz in
// das Feld, sucht Jasper den Faktor per Halbierung, Schriftgrößen auf
// 0,5 pt gerastet (scale.font.step.limit), und nimmt den letzten passenden.
// Ein Wort (bis zum nächsten Umbruchpunkt, auch nach einem Bindestrich), das
// breiter als das Feld ist, passt nicht (Java bräche es mitten im Wort um).
#let _scale-size(e) = {
  let size = e.size / 1pt
  let fits(sz) = {
    let c = _content((..e, size: sz * 1pt))
    if measure(box(width: e.w, c)).height > e.h + 0.001pt { return false }
    if type(e.body) != str { return true }
    _jbreaks(e.body).split(regex("[\\s\u{200B}]+")).filter(x => x != "").all(wd =>
      measure(jr(sz * 1pt, wd, ..e.style)).width <= e.w + 0.001pt)
  }
  if fits(size) { return e.size }
  let step = 0.5
  let scaled(f) = calc.max(calc.trunc(100 * calc.round(f * size / step) * step) / 100, step)
  let (factor, delta, cur, ok) = (1.0, 1.0, size, false)
  let (good, bad, old-sign, old-diff) = (1.0, 1.0, -1, 0.0)
  let keep = true
  while keep {
    delta = delta / 2
    let sign = if ok { 1 } else { -1 }
    if ok { good = factor; factor += delta } else { bad = factor; factor -= delta }
    let next = scaled(factor)
    let diff = calc.abs(next - cur)
    cur = next
    keep = diff != 0 and (diff != step or sign * diff != -old-sign * old-diff)
    if keep { ok = fits(cur) }
    old-sign = sign
    old-diff = diff
  }
  if good == 1.0 { good = bad }
  scaled(good) * 1pt
}

// Inhalt eines Elements an seiner Stelle; h ist die gewachsene Höhe.
#let _draw(e, h) = {
  if e.kind == "line" {
    line(length: e.w, stroke: e.style.at("stroke", default: 1pt))
  } else if e.kind == "vline" {
    line(angle: 90deg, length: e.h, stroke: e.style.at("stroke", default: 1pt))
  } else if e.kind == "rect" {
    rect(width: e.w, height: h, ..e.style)
  } else if e.scale-font {
    // textAdjust="ScaleFont": Schrift verkleinern, bis der Text passt.
    box(width: e.w, height: h, align(e.ha + e.va, _content((..e, size: _scale-size(e)))))
  } else {
    box(width: e.w, height: h, align(e.ha + e.va, _content(_fit(e))))
  }
}

// Ein Band: feste Höhe, Elemente an festen Stellen. Wächst ein Element
// (stretch), rücken Float-Elemente darunter um dieses Wachstum nach unten,
// und das Band wird um den Überstand höher. split: false entspricht
// splitType="Prevent" (das Band bleibt auf einer Seite).
#let band(h, items, split: false, param: none) = context {
  let items = items.filter(e => e != none)
  let placed = ()
  for (i, e) in items.enumerate().sorted(key: ((i, e)) => e.y) {
    let off = 0pt
    if e.float {
      for p in placed {
        // Jasper schiebt nur, was darunter liegt und sich waagerecht mit
        // dem schiebenden Element überschneidet (setDependentElements).
        let overlap = p.e.w + e.w > calc.max(p.e.x + p.e.w, e.x + e.w) - calc.min(p.e.x, e.x)
        if p.e.y + p.e.h <= e.y and overlap { off = calc.max(off, p.off + p.grow) }
      }
    }
    let need = _need(e)
    placed.push((i: i, e: e, off: off, grow: need - e.h, rel: e.y + off, below: 0pt))
  }
  // Wegfallende Zeilen (isRemoveLineWhenBlank, removeBlankLines): eine Lücke
  // (gap) verschwindet, wenn kein gedrucktes Element sie überlappt; alles
  // darunter rückt um ihre Höhe hoch. Reihenfolge wie im JRXML.
  let printed(p) = p.e.kind != "gap"
  let tall(p) = if p.e.kind in ("line", "vline") { calc.max(p.e.h, 1pt) } else { p.e.h + p.grow }
  let sh = h
  for gi in range(items.len()) {
    let k = placed.position(p => p.i == gi)
    let r = placed.at(k)
    if r.e.kind != "gap" or r.e.h <= 0pt or r.rel + r.e.h > sh or r.rel < 0pt { continue }
    let (by, bh) = (r.rel, r.e.h)
    let blocked = placed.any(p => printed(p) and bh + tall(p) > calc.max(by + bh, p.rel + tall(p)) - calc.min(by, p.rel))
    if blocked { continue }
    placed = placed.map(p => {
      let p = p
      if p.rel + tall(p) <= by { p.below += bh }
      if p.rel >= by + bh { p.rel -= bh }
      p
    })
    sh -= bh
  }
  let shown = placed.filter(printed)
  let bottom = if shown.len() == 0 { sh } else {
    shown.fold(0pt, (acc, p) => calc.max(acc, p.rel + p.e.h + p.grow
      + calc.max(0pt, h - p.e.y - p.e.h - p.below)))
  }
  block(width: 100%, height: bottom, breakable: split, above: 0pt, below: 0pt, {
    if param != none { layout(size => param-mark(param, size.width, bottom)) }
    for p in shown {
      place(top + left, dx: p.e.x, dy: p.rel, {
        if p.e.at("param", default: none) != none { param-mark(p.e.param, p.e.w, p.e.h + p.grow) }
        _draw(p.e, p.e.h + p.grow)
      })
    }
  })
}
// Wachsendes Textfeld in einem teilbaren Band (splitType="Stretch"), das
// eigenständig untereinander steht: Jasper bricht es zeilenweise auf die
// nächste Seite um, ohne Schusterjungen-Regel. Mindesthöhe ist die
// Entwurfshöhe, die gemessene Höhe rundet Jasper auf ganze Punkt auf.
#let flow-text(e) = context {
  let need = _need(e)
  let mark = if e.at("param", default: none) != none { place(top + left, dx: e.x, param-mark(e.param, e.w, need)) }
  if need <= e.h {
    block(width: 100%, height: e.h, breakable: false, above: 0pt, below: 0pt, {
      mark
      place(top + left, dx: e.x, box(width: e.w, _content(e)))
    })
  } else {
    let real = measure(box(width: e.w, _content(e))).height
    set text(costs: (orphan: 0%, widow: 0%))
    block(width: 100%, breakable: true, above: 0pt, below: 0pt, inset: (left: e.x), {
      if mark != none { place(top + left, param-mark(e.param, e.w, need)) }
      block(width: e.w, breakable: true, above: 0pt, below: 0pt, _content(e))
      v(need - real)
    })
  }
}
// Platzhalter eines nicht gedruckten Elements mit isRemoveLineWhenBlank.
#let gap(x, y, w, h, float: false) = el(x, y, w, h, none, kind: "gap", float: float)

// Jasper prüft vor jedem Band, ob seine Entwurfshöhe noch auf die Seite passt
// (getBreakHeight), auch wenn das Band danach durch wegfallende Zeilen
// schrumpft. fit(h) vor einem Band bildet das nach: ein unsichtbarer Block der
// Entwurfshöhe rückt bei Platzmangel auf die nächste Seite, danach geht es um
// seine Höhe zurück (ohne Introspektion, konvergiert sofort).
#let fit(h) = {
  block(height: h, width: 100%, breakable: false, above: 0pt, below: 0pt)
  v(-h)
}

// Fallen in einem Band über einem Unterbericht Zeilen weg, misst Jasper den
// Platz des Unterberichts auf seiner ersten Seite trotzdem von der alten Lage
// aus: so viel bleibt dort unten frei. reserve-here(h) vor den Zeilen hält
// den Platz auf der laufenden Seite frei (Float am Seitenende).
#let reserve-here(h) = if h > 0pt { place(bottom, float: true, clearance: 0pt, block(height: h)) }

// ---------- Seite ----------
// Seite wie im JRXML: Ränder, pageHeader und pageFooter als feste Bänder an
// ihrer Stelle (header/footer: (Höhe, n => Band)); der Inhalt läuft
// dazwischen. footer-on: n => bool, etwa nur ab Seite 2.
#let jr-page(width: 595pt, height: 842pt, left: 17pt, right: 17pt, top: 12pt, bottom: 12pt,
  header: none, footer: none, back: none, title: "", body) = {
  let hh = if header != none { header.at(0) } else { 0pt }
  let fh = if footer != none { footer.at(0) } else { 0pt }
  set document(title: title)
  set text(font: "DejaVu Sans", size: 10pt, lang: if de { "de" } else { "en" }, hyphenate: false)
  set page(width: width, height: height,
    margin: (left: left, right: right, top: top + hh, bottom: bottom + fh),
    header: none, footer: none,
    background: context {
      let n = here().page()
      // background-Band: ab dem oberen Rand, auf jeder Seite.
      if back != none { place(std.top + std.left, dx: left, dy: top, box(width: width - left - right, back(n))) }
      if header != none { place(std.top + std.left, dx: left, dy: top, box(width: width - left - right, (header.at(1))(n))) }
      if footer != none { place(std.top + std.left, dx: left, dy: height - bottom - fh, box(width: width - left - right, (footer.at(1))(n))) }
    })
  body
}
// Unterbericht mit columnHeader: Kopfband wiederholt sich auf jeder Seite,
// Zeilenbänder darunter (wie Jasper ein Unterbericht über den Seitenwechsel).
// reserve: Platz, den Jasper unter dem Unterbericht auf seiner ersten Seite
// frei hält. Fallen darüber Zeilen weg (isRemoveLineWhenBlank), rückt der
// Unterbericht hoch, Jasper misst seine verfügbare Höhe aber von der alten
// Lage aus; auf Folgeseiten steht er oben und hat die ganze Seite.
#let rows-with-header(header, rows, reserve: 0pt) = context {
  let first = here().page()
  table(columns: 1, inset: 0pt, stroke: none, row-gutter: 0pt, table.header(header), ..rows,
    ..if reserve > 0pt { (table.footer(context if here().page() == first {
      block(height: reserve, above: 0pt, below: 0pt) }),) } else { () })
}
#let page-no() = context str(here().page())
#let page-total() = context str(counter(page).final().first())
