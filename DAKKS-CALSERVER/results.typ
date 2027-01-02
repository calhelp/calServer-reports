// Ergebnistabelle des DAkkS-Scheins, Nachbau von subreports/Results.jrxml
// (DAKKS-JSON-SAMPLE). Eine Funktion je Spalte, dieselben Regeln wie die
// Variablen im JRXML; deren Namen stehen jeweils dabei, damit sich beide
// Vorlagen nebeneinander lesen lassen.
//
// Zahlen rechnet die Vorlage wie BigDecimal im JRXML: als Ziffernfolge mit
// Skala, nicht als Gleitkommazahl. Nur so bleiben erfasste Stellen erhalten
// ("0.3 K" wird "300 mK", nicht "300.0 mK") und die Rundung auf drei bzw.
// zwei signifikante Stellen trifft dieselbe Ziffer wie Jasper.

#import "jr.typ": param

// ---------- Felder ----------
#let fld(r, name) = {
  let v = r.at(name, default: none)
  if v == none { "" } else if type(v) in (int, float, decimal) { str(v) } else if type(v) == str { v.trim() } else { "" }
}
#let filled(v) = v != none and v.trim() != ""
#let ohm(s) = s.replace(regex("(?i)ohm"), "Ω")
// "1,5" wird "1.5", nur zwischen Ziffern (im JRXML (?<=\d),(?=\d)).
#let comma(s) = {
  let f = m => m.captures.at(0) + "." + m.captures.at(1)
  s.replace(regex("(\d),(\d)"), f).replace(regex("(\d),(\d)"), f)
}
#let number-re = regex("^[+-]?(\d+(\.\d*)?|\.\d+)([eE][+-]?\d+)?$")
#let is-number(s) = s.match(number-re) != none

// ---------- Dezimalzahlen (BigDecimal-Nachbau) ----------
// Darstellung: (neg: bool, digits: "unskalierte Ziffern ohne führende Nullen", scale: int),
// Wert = digits × 10^-scale.
#let dec-norm(neg, digits, scale) = {
  let d = digits.trim("0", at: start)
  if d == "" { (neg: false, digits: "0", scale: scale) } else { (neg: neg, digits: d, scale: scale) }
}
#let dec(s) = {
  let s = s.trim().replace(",", ".")
  if not is-number(s) { return none }
  let neg = s.starts-with("-")
  let s = s.trim(regex("[+-]"), at: start)
  let (mant, exp) = if lower(s).contains("e") {
    let p = lower(s).split("e")
    (p.at(0), int(p.at(1)))
  } else { (s, 0) }
  let (ip, fp) = if mant.contains(".") { let p = mant.split("."); (p.at(0), p.at(1)) } else { (mant, "") }
  dec-norm(neg, ip + fp, fp.len() - exp)
}
#let dec-zero(x) = x.digits == "0"
#let dec-abs(x) = (neg: false, digits: x.digits, scale: x.scale)
#let dec-scale10(x, n) = (neg: x.neg, digits: x.digits, scale: x.scale - n)
// Exponent der höchsten Stelle (BigDecimal precision() - scale() - 1).
#let dec-exp(x) = x.digits.len() - x.scale - 1
#let dec-plain(x) = {
  let sign = if x.neg and not dec-zero(x) { "-" } else { "" }
  if x.scale <= 0 { return sign + x.digits + "0" * (-x.scale) }
  let d = "0" * calc.max(0, x.scale - x.digits.len() + 1) + x.digits
  sign + d.slice(0, d.len() - x.scale) + "." + d.slice(d.len() - x.scale)
}
#let dec-strip(x) = {
  if dec-zero(x) { return (neg: false, digits: "0", scale: 0) }
  let d = x.digits.trim("0", at: end)
  (neg: x.neg, digits: d, scale: x.scale - (x.digits.len() - d.len()))
}
// Ziffernfolge um eins erhöhen ("199" -> "200", "99" -> "100").
#let inc(digits) = {
  let out = ""
  let carry = true
  for c in digits.rev() {
    if carry {
      if c == "9" { out = "0" + out } else { out = str(int(c) + 1) + out; carry = false }
    } else { out = c + out }
  }
  if carry { "1" + out } else { out }
}
// Auf n Stellen hinter dem Komma (scale n) runden; mode "up" = HALF_UP
// (weg von null), "even" = HALF_EVEN wie DecimalFormat.
#let dec-round-scale(x, n, mode: "up") = {
  if x.scale <= n { return x }
  let drop = x.scale - n
  let d = "0" * calc.max(0, drop - x.digits.len() + 1) + x.digits
  let keep = d.slice(0, d.len() - drop)
  let rest = d.slice(d.len() - drop)
  let first = int(rest.at(0))
  let tail-zero = rest.slice(1).trim("0") == ""
  let last = int(keep.at(keep.len() - 1))
  let up = if first > 5 or (first == 5 and not tail-zero) { true }
    else if first == 5 { mode == "up" or calc.rem(last, 2) == 1 }
    else { false }
  dec-norm(x.neg, if up { inc(keep) } else { keep }, n)
}
// Auf n signifikante Stellen runden (BigDecimal.round(new MathContext(n, HALF_UP))).
#let dec-round-sig(x, n) = {
  if dec-zero(x) or x.digits.len() <= n { return x }
  let r = dec-round-scale(x, x.scale - (x.digits.len() - n))
  if r.digits.len() > n { dec-norm(r.neg, r.digits.slice(0, n), r.scale - (r.digits.len() - n)) } else { r }
}
#let dec-of(v) = decimal(dec-plain(v))
#let from-decimal(v) = dec(str(v).replace("−", "-"))

// ---------- SI-Vorsätze ----------
#let prefixes = "pnµm kMGT"
#let norm-prefix(p) = p.trim().replace("μ", "µ").replace("u", "µ")
#let is-prefix(p) = p.clusters().len() == 1 and "pnµmkMGT".contains(p)
#let prefix-exp(p) = if is-prefix(p) { (prefixes.clusters().position(c => c == p) - 4) * 3 } else { 0 }
#let si-units = regex("^(V|A|Ω|Hz|W|F|H|S|K|s|m|g|Pa|bar|N|VA)$")
// Wert mit SI-Vorsatz in Dreierschritten (MetTolAuto/MetDevAuto/MetMuEng).
#let with-prefix(x, unit, strip: true) = {
  if x == none { return "" }
  let e3 = if dec-zero(x) or unit.match(si-units) == none { 0 }
    else { calc.max(-12, calc.min(12, calc.floor(dec-exp(x) / 3) * 3)) }
  let v = dec-scale10(x, -e3)
  let v = if strip { dec-strip(v) } else { v }
  let p = prefixes.clusters().at(int(e3 / 3) + 4).trim()
  dec-plain(v) + if p + unit == "" { "" } else { " " + p + unit }
}

// ---------- Zellen ----------
// Wert, Vorsatz und Einheit zu einer Zelle (FixqDisplay, VarqDisplay, ...):
// trägt der Text hinter der Zahl schon Buchstaben, kommt nichts dazu.
#let display(value, prefix, unit) = {
  if not filled(value) { return "" }
  let v = value.trim()
  let rest = v.replace(regex("^[+-]?\d+([.,]\d+)?([eE][+-]?\d+)?"), "")
  let pu = prefix.trim() + unit.trim()
  ohm((comma(v) + if rest.match(regex("\p{L}")) != none or pu == "" { "" } else { " " + pu }).trim())
}
// Sollwert/Messwert mit Rückgriff auf die Schwesterspalte (FixqValue usw.):
// (Wert, Vorsatz, Einheit) aus dem eigenen Paar, sonst aus dem anderen.
#let pair(r, own, other) = {
  let src = if filled(fld(r, own)) { own } else { other }
  (fld(r, src), fld(r, src + "_p"), fld(r, src + "_u"))
}
#let raw-cell(v) = if filled(v) { ohm(comma(v.trim())) } else { "" }

#let rel-error(r) = {                                     // RoundedRelError
  let e = fld(r, "rel_err")
  if not filled(e) { return "" }
  let (fv, _, _) = pair(r, "fixq", "sys_actual")
  let fx = dec(fv.replace(regex("[^0-9.,+eE-]"), ""))
  if fx != none and dec-zero(fx) { return "--" }
  let x = dec(e.replace(regex("[^0-9.,+eE-]"), ""))
  if x == none { e } else { dec-plain(dec-round-scale(x, 1, mode: "even")) }
}
#let tol-error(r) = {                                     // RoundedTolErr
  let e = fld(r, "tol_err")
  if not filled(e) { return "" }
  let x = dec(e.replace(regex("[^0-9.,+eE-]"), ""))
  if x == none { return comma(e) }
  if not x.neg and dec-exp(x) >= 2 and dec-of(x) > 500 { return ">500" }
  dec-plain(dec-round-scale(x, 0, mode: "even"))
}
#let mu-unit(r) = fld(r, "exp_uncert_u").replace(regex("(?i)°\s*C"), "K")   // ExpUncertaintyUnit
#let mu-value(r) = comma(fld(r, "exp_uncert").replace(regex("(?i)°\s*C"), "K"))  // ExpUncertaintyValue
#let mu-display(r) = display(mu-value(r), fld(r, "exp_uncert_p"), mu-unit(r))   // ExpUncertaintyDisplay
// "3.1E-1" wird "3.1 ×10⁻¹" (FormattedUncertainty); <sup> aus MET/TEAM bleibt hochgestellt.
// Die Zellen sind im JRXML markup="html": <sup> aus den Daten wird hochgestellt.
#let sup-text(s) = {
  if not s.contains("<sup>") { return s }
  let out = ()
  for (i, part) in s.split("<sup>").enumerate() {
    if i == 0 { out.push(part); continue }
    let p = part.split("</sup>")
    out.push(super(p.at(0)))
    out.push(p.slice(1).join("</sup>"))
  }
  out.join()
}
#let mu-iso(r, field) = {                                 // DisplayUncertainty / ...IsoP
  let u = fld(r, "exp_uncert_u")
  let iso = fld(r, field)
  if u.contains("°C") or u.contains("%fF") or not filled(iso) { return sup-text(mu-display(r)) }
  let iso = if iso.contains("<sup>") { iso } else {
    iso.replace(regex("(\d)\s*[eE]\s*([+-]?\d+)"), m => m.captures.at(0) + " ×10<sup>" + m.captures.at(1) + "</sup>")
  }
  sup-text(ohm(iso))
}
// Ein Schein ohne Akkreditierung (Accredited = N) hat keinen Umfang, von dem
// ein Punkt abweichen könnte: kein Sternchen, keine Legende dazu.
#let accred-mark(r) = {                                   // AccredMark
  if param("Accredited") == "N" { return "" }
  let m = r.at("accred_mark", default: none)
  if m != none { return if str(m).trim() == "*" { "*" } else { "" } }
  if lower(fld(r, "accred")).match(regex("^([1-9][0-9]*|y|yes|ja|true|t)$")) != none { "*" } else { "" }
}
#let conformity(r) = {
  let pf = lower(fld(r, "pass_fail"))
  let s = if pf == "pass" { "i.T." } else if pf == "fail" { "!" } else if pf == "pass indeterminate" { "?" }
    else if pf == "fail indeterminate" { "!?" } else { "" }
  s + accred-mark(r)
}
#let has-data(r) = ("fixq", "varq", "sys_actual", "uut_ind").any(n => filled(fld(r, n)))

// ---------- MET/CAL-Layout (5, 51, 52) ----------
#let met-test(r) = {                                      // MetTestDisplay
  let t = fld(r, "test_step")
  let n = t.replace(regex("[.,].*$"), "")
  if n.match(regex("^\d{1,4}$")) != none { "0" * (4 - n.len()) + n } else { t }
}
#let met-range(r) = {                                     // MetRangeDisplay
  let v = fld(r, "uut_range")
  if v == "" { return "" }
  let pu = fld(r, "uut_range_p") + fld(r, "uut_range_u")
  let rest = v.replace(regex("^[+-]?\d+([.,]\d+)?([eE][+-]?\d+)?"), "")
  ohm(comma(v) + if pu == "" or rest.match(regex("\p{L}")) != none { "" } else { " " + pu })
}
#let met-true(r) = {                                      // MetTrueValueDisplay
  let (v, p, u) = pair(r, "sys_actual", "fixq")
  let sys = display(v, p, u)
  let c2 = fld(r, "condition2")
  let cond = ohm(if c2 != "" { c2 } else if fld(r, "mod1") != "" { "@" + fld(r, "mod1") + fld(r, "mod1_p") + fld(r, "mod1_u") } else { "" })
  if cond == "" { sys } else if sys == "" { cond } else { [#sys \ #cond] }
}
#let unit-norm(p, u) = ohm((if is-prefix(p) { "" } else { p }) + u).replace("°C", "K")
#let met-tol(r) = {                                       // MetTolNum/MetTolUnitNorm
  let own = filled(fld(r, "tol_pos"))
  let v = if own { fld(r, "tol_pos") } else { fld(r, "tol") }
  let p = norm-prefix(if own { fld(r, "tol_pos_p") } else { fld(r, "tol_p") })
  let u = if own { fld(r, "tol_pos_u") } else { fld(r, "tol_u") }
  let x = dec(v)
  if x != none { return (value: v, prefix: p, unit: u, num: dec-scale10(dec-abs(x), prefix-exp(p)), norm: unit-norm(p, u)) }
  let (hi, lo) = (dec(fld(r, "upper_limit")), dec(fld(r, "lower_limit")))
  let lp = norm-prefix(fld(r, "upper_limit_p"))
  let norm = unit-norm(lp, fld(r, "upper_limit_u"))
  if hi == none or lo == none { return (value: v, prefix: p, unit: u, num: none, norm: norm) }
  let half = from-decimal(calc.abs(dec-of(hi) - dec-of(lo)) / 2)
  (value: v, prefix: p, unit: u, num: dec-scale10(half, prefix-exp(lp)), norm: norm)
}
#let met-tol-neg(r) = {                                   // MetTolNegNum
  if not filled(fld(r, "tol_pos")) { return none }
  let x = dec(fld(r, "tol_neg"))
  if x == none { none } else { dec-scale10(dec-abs(x), prefix-exp(norm-prefix(fld(r, "tol_neg_p")))) }
}
#let asym(t, neg) = t.num != none and neg != none and dec-of(neg) != dec-of(t.num)
#let met-tol-display(r) = {                               // MetTolDisplay
  let t = met-tol(r)
  let neg = met-tol-neg(r)
  let fmt3(x) = with-prefix(if x == none { none } else { dec-round-sig(x, 3) }, t.norm)
  if asym(t, neg) { [+#fmt3(t.num) \ -#fmt3(neg)] } else { fmt3(t.num) }
}
#let met-tol-raw(r) = {                                   // MetTolRawDisplay
  let t = met-tol(r)
  if not is-number(t.value.replace(",", ".")) { return met-tol-display(r) }
  let neg = met-tol-neg(r)
  let pos = t.value.replace(",", ".").trim(regex("[+-]"), at: start) + if t.prefix + t.unit == "" { "" } else { " " + t.prefix + t.unit }
  if asym(t, neg) {
    let pu = fld(r, "tol_neg_p") + fld(r, "tol_neg_u")
    [+#ohm(pos) \ -#ohm(fld(r, "tol_neg").replace(",", ".").trim(regex("[+-]"), at: start) + if pu == "" { "" } else { " " + pu })]
  } else { ohm(pos) }
}
#let met-dev(r) = {                                       // MetDevNum/MetDevAuto
  let e = fld(r, "error")
  let (num, norm) = if filled(e) {
    let x = dec(e)
    let p = norm-prefix(fld(r, "error_p"))
    (if x == none { none } else { dec-scale10(x, prefix-exp(p)) }, unit-norm(p, fld(r, "error_u")))
  } else {
    let (uv, up, uu) = pair(r, "uut_ind", "varq")
    let (sv, sp, su) = pair(r, "sys_actual", "fixq")
    let p = norm-prefix(up)
    let (a, b) = (dec(uv), dec(sv))
    let ok = a != none and b != none and up.trim() == sp.trim() and uu.trim() == su.trim()
    (if ok { dec-scale10(from-decimal(dec-of(a) - dec-of(b)), prefix-exp(p)) } else { none }, unit-norm(p, uu))
  }
  with-prefix(if num == none { none } else { dec-round-sig(num, 3) }, norm)
}
#let met-mu-eng(r) = {                                    // MetMuEng
  let x = dec(mu-value(r))
  if x == none { return mu-display(r) }
  let p = norm-prefix(fld(r, "exp_uncert_p"))
  let norm = ohm((if is-prefix(p) { "" } else { p }) + mu-unit(r))
  with-prefix(dec-round-sig(dec-scale10(dec-abs(x), prefix-exp(p)), 2), norm, strip: false)
}
#let met-tol-err(r) = {                                   // MetTolErrDisplay
  let e = fld(r, "tol_err")
  if e == "" { return "" }
  let x = dec(e)
  if x == none { return e }
  if calc.abs(dec-of(x)) < decimal("0.0005") { "0" } else { dec-plain(dec-strip(dec-round-sig(x, 3))) }
}
#let met-pass(r) = {
  let pf = lower(fld(r, "pass_fail"))
  if pf.starts-with("pass") { "Pass" } else if pf.starts-with("fail") { "Fail" } else { "" }
}
#let met-hint(r) = {
  let pf = lower(fld(r, "pass_fail"))
  (if pf == "fail" { "!" } else if pf == "pass indeterminate" { "?" } else if pf == "fail indeterminate" { "!?" } else { "" }) + accred-mark(r)
}
#let words(..parts) = parts.pos().filter(p => p != "").join(" ", default: "")

// ---------- Varianten ----------
// Spalten: (Breite in pt wie im JRXML, Ausrichtung, Kopf de, Kopf en, Zelle).
#let base-cols = (
  (70, left, "Messbedingungen", "Measuring Condition", r => ohm(fld(r, "test_desc"))),
  (54, right, "Sollwert", "True Value", r => raw-cell(pair(r, "fixq", "sys_actual").at(0))),
  (54, right, "untere Spezifikation", "Lower Limit", r => raw-cell(fld(r, "lower_limit"))),
  (54, right, "Messwert", "Measured Value", r => raw-cell(pair(r, "varq", "uut_ind").at(0))),
  (54, right, "obere Spezifikation", "Upper Limit", r => raw-cell(fld(r, "upper_limit"))),
  (68, right, "% rel. Abweichung", "% rel. Deviation", rel-error),
  (77, right, "erweiterte Messunsicherheit", "Expanded Uncertainty of Measurement", r => ohm(mu-value(r))),
  (16, right, "% Tol", "% Tol", tol-error),
  (88, right, "Konformität", "Conformity", conformity),
)
#let unit-cols(nominal, reading) = (
  (110, left, "Messbedingungen", "Measuring Condition", r => ohm(fld(r, "test_desc"))),
  (60, right, "Sollwert", "True Value", r => display(..pair(r, ..nominal))),
  (60, right, "untere Spezifikation", "Lower Limit", r => display(fld(r, "lower_limit"), fld(r, "lower_limit_p"), fld(r, "lower_limit_u"))),
  (60, right, "Messwert", "Measured Value", r => display(..pair(r, ..reading))),
  (60, right, "obere Spezifikation", "Upper Limit", r => display(fld(r, "upper_limit"), fld(r, "upper_limit_p"), fld(r, "upper_limit_u"))),
  (45, right, "% rel. Abweichung", "% rel. Deviation", rel-error),
  (65, right, "erweiterte Messunsicherheit", "Expanded Uncertainty of Measurement", r => sup-text(mu-display(r))),
  (22, right, "% Tol", "% Tol", tol-error),
  (53, right, "Konformität", "Conformity", conformity),
)
#let short-cols = (
  (156, left, "Messbedingungen", "Measuring Condition", r => ohm(fld(r, "test_desc")) + accred-mark(r)),
  (96, right, "Sollwert", "True Value", r => display(..pair(r, "sys_actual", "fixq"))),
  (96, right, "Messwert", "Measured Value", r => display(..pair(r, "uut_ind", "varq"))),
  (61, right, "% rel. Abweichung", "% rel. Deviation", rel-error),
  (126, right, "erweiterte Messunsicherheit", "Expanded Uncertainty of Measurement", r => sup-text(mu-display(r))),
)
#let iso-cols(field, suffix) = (
  (120, left, "Messbedingungen", "Measuring Condition", r => ohm(fld(r, "test_desc"))),
  (80, right, "Sollwert", "True Value", r => display(..pair(r, "fixq", "sys_actual"))),
  (80, right, "Messwert", "Measured Value", r => display(..pair(r, "varq", "uut_ind"))),
  (70, right, "% rel. Abweichung", "% rel. Deviation", rel-error),
  (100, right, "erweiterte Messunsicherheit" + suffix, "Expanded Uncertainty of Measurement" + suffix, r => mu-iso(r, field)),
  (25, right, "% Tol", "% Tol", tol-error),
  (60, right, "Konformität", "Conformity", conformity),
)
#let met-cols(symbols) = (
  (36, left, "Test", "Test", met-test),
  (62, right, "Bereich", "Range", met-range),
  (82, right, "Richtiger Wert / Messbedingung", "Conventional true value / condition", met-true),
  (72, right, "Anzeige", "Reading", r => display(..pair(r, "uut_ind", "varq"))),
  (62, right, "Toleranz", "Tolerance", met-tol-display),
  (62, right, "Abweichung", "Deviation", met-dev),
  (70, right, "Erweiterte Messunsicherheit", "Expanded uncertainty of measurement",
    r => if symbols { met-mu-eng(r) } else { sup-text(mu-display(r)) }),
  (62, right, "% Tol. / Hinweise", "% of tol. / Remarks", r => words(met-tol-err(r), if symbols { "" } else { met-pass(r) })),
  (27, left, "", "", met-hint),
)
#let factory-cols = (
  (36, left, "Test", "Test", met-test),
  (60, right, "Bereich", "Range", met-range),
  (80, right, "Richtiger Wert / Messbedingung", "Conventional true value / condition", met-true),
  (70, right, "Anzeige", "Reading", r => display(..pair(r, "uut_ind", "varq"))),
  (68, right, "Toleranz", "Tolerance", met-tol-raw),
  (58, right, "Abweichung", "Deviation", met-dev),
  (58, right, "% Tol.", "% of tol.", r => words(met-tol-err(r), met-pass(r))),
  (68, right, "Erweiterte Messunsicherheit", "Expanded uncertainty of measurement", r => sup-text(mu-display(r))),
  (37, center, "Hinweise", "Remarks", met-hint),
)
#let variant-cols(v) = {
  if v == 2 { unit-cols(("fixq", "sys_actual"), ("varq", "uut_ind")) }
  else if v == 22 { unit-cols(("sys_actual", "fixq"), ("uut_ind", "varq")) }
  else if v == 21 { short-cols }
  else if v == 3 { iso-cols("exp_uncert_iso_e", "") }
  else if v == 4 { iso-cols("exp_uncert_iso_p", " (p)") }
  else if v == 5 { met-cols(false) }
  else if v == 52 { met-cols(true) }
  else if v == 51 { factory-cols }
  else { base-cols }
}

// Messwerte brechen nicht um: passt ein Wert nicht in seine Spalte, wird die
// Schrift kleiner (bis 5 pt). Bewusste Abweichung vom JRXML, das lange Zahlen
// umbrach (René, 2026-12-08).
#let shrink(cell, avail) = context {
  let w = measure(cell).width
  if w <= avail { cell } else {
    let f = calc.max(5 / 8, avail / w)
    text(size: 8pt * f, cell)
  }
}

// Zeile wie das detail-Band: mindestens 14 pt, Text oben ohne Innenabstand,
// länger wird sie nur, wenn ein Feld umbricht (StretchHeight).
#let jr-row(width: 0pt, body) = context {
  let h = measure(block(width: width, body)).height
  block(width: width, height: calc.max(14pt, h), body)
}

// Die Tabelle. `variant` ist der Parameter MeasurementDetails (Text), unbekannte
// Werte fallen wie im JRXML auf Variante 1 zurück; `modern` = ModernResultsHeader.
#let results-table(rows, variant: "1", modern: true) = {
  let v = if variant.trim().match(regex("^-?\d+$")) != none { int(variant.trim()) } else { 1 }
  let met = v in (5, 51, 52)
  let cols = variant-cols(v)
  let n = cols.len()
  let line = 0.5pt + rgb("#9CA3AF")
  let head-rows = if met { 2 } else { 1 }
  // Kopf wie im JRXML: deutsch fett 6 pt, darunter englisch kursiv 5 pt.
  let head(de, en) = block(inset: (y: 4pt))[#text(size: 6pt, weight: "bold", de) #std.v(6pt, weak: true) #text(size: 5pt, style: "italic", en)]
  // Grundvarianten: Kopf wie das columnHeader-Band, deutsch in 21 pt, englisch
  // in 19 pt, beide mittig; das Band ist 54 pt hoch (Rest bleibt frei).
  let head-fixed(de, en) = std.stack(
    box(height: 21pt, width: 100%, align(center + horizon, text(size: 6pt, weight: "bold", de))),
    box(height: 19pt, width: 100%, align(center + horizon, text(size: 5pt, style: "italic", en))),
  )
  // MET-Layouts fassen Anzeige bis Abweichung (bzw. % Tol.) unter
  // „Kalibriergegenstand / unit under test" zusammen; der Hinweis teilt sich
  // bei 5/52 den Kopf mit „% Tol. / Hinweise".
  let header = if met {
    let span = if v == 51 { 4 } else { 3 }
    let after = cols.slice(3 + span)
    (
      ..cols.slice(0, 3).map(c => table.cell(rowspan: 2, head(c.at(2), c.at(3)))),
      table.cell(colspan: span, inset: (y: 1pt), text(size: 5pt, style: "italic", "Kalibriergegenstand / unit under test")),
      ..after.enumerate().map(((i, c)) => if c.at(2) == "" { none } else {
        table.cell(rowspan: 2, colspan: if v != 51 and i == after.len() - 2 { 2 } else { 1 }, head(c.at(2), c.at(3)))
      }).filter(c => c != none),
      ..cols.slice(3, 3 + span).map(c => head(c.at(2), c.at(3))),
    )
  } else if modern { cols.map(c => table.cell(inset: 0pt, head-fixed(c.at(2), c.at(3)))) }
  else { cols.map(c => head(c.at(2), c.at(3))) }

  let body = ()
  for r in rows {
    if type(r) != dictionary { continue }
    if has-data(r) {
      // Schmale Spalten (% Tol) brechen wie Jasper mitten im Wort, aber nur,
      // wenn der Wert nicht in die Spalte passt (">500" passt, Jasper setzt es
      // in eine Zeile; Maßstab ist die Spaltenbreite wie bei Jasper, nicht
      // die Breite abzüglich des Zellabstands).
      body += cols.enumerate().map(((i, c)) => {
        let cell = c.at(4)(r)
        jr-row(width: c.at(0) * 1pt - 4pt, if i > 0 and type(cell) == str { shrink(cell, c.at(0) * 1pt - 4pt) } else { cell })
      })
    } else if filled(fld(r, "remark")) {
      let fsc = upper(fld(r, "fsc"))
      let pf = if filled(fld(r, "pass_fail")) and (fsc.contains("EVAL") or fsc.contains("PICE")) { fld(r, "pass_fail") } else { "" }
      // Bemerkungszeile über die ganze Breite, Spalten wie im JRXML fest
      // (Text, bei EVAL/PICE das Urteil, Akkreditierungszeichen).
      body.push(table.cell(colspan: n, align: left, jr-row(width: 531pt, if met {
        grid(columns: (497pt - 4pt, 38pt), align: (left, right), fld(r, "remark"), accred-mark(r))
      } else {
        set text(weight: "bold")
        grid(columns: (442pt - 4pt, 55pt, 38pt), align: (left, center, right),
          text(size: 9pt, fld(r, "remark")), pf, accred-mark(r))
      })))
    }
  }

  set text(size: 8pt, top-edge: 0.928em, bottom-edge: -0.236em)
  set par(leading: 0pt)
  table(
    columns: cols.map(c => c.at(0) * 1pt),
    align: (x, y) => if y < head-rows { center + horizon } else { cols.at(x).at(1) + top },
    stroke: if modern { none } else { 0.5pt },
    // Zeilenhöhe macht jr-row (detail-Band), hier nur der seitliche Rand.
    inset: (x: 2pt, y: 0pt),
    fill: (x, y) => if modern and y < head-rows { rgb("#F5F7FA") },
    table.header(..header, ..if modern {
      (table.hline(stroke: line),)
      (table.cell(colspan: n, inset: 0pt, box(height: 14pt)),)
    } else { () }),
    ..body,
  )
}
