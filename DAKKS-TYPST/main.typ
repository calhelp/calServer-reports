// DAkkS-Kalibrierschein als Typst-Vorlage (calServer-reports DAKKS-TYPST).
// Nachbau von DAKKS-JSON-SAMPLE (V0.8.2), Standardvariante, für die zweite
// Engine des report-runners (ADR 2026-12-08-report-runner-zweite-engine-typst).
// Daten: JSON-Vertrag "calibration-certificate" (ab 1.2). Der Runner legt den
// Datensatz unter /_runner/data.json und die Berichtsparameter unter
// /_runner/params.json ab; ohne Runner nimmt die Vorlage die Beispieldaten.
// Jeder Zugriff auf den Datensatz geht über get(): ein Feld, das eine
// Installation nicht füllt (leeres Labor, keine Normale), bleibt leer, statt
// die Erzeugung abzubrechen.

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
#let version = param("ReportVersion", fallback: "V0.8.2")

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
// Zeilenumbruch, fett, kursiv, unterstrichen, Listenpunkt; andere Tags
// fallen weg, Bilder auch.
#let entities(s) = {
  s.replace("&nbsp;", " ").replace("&lt;", "<").replace("&gt;", ">").replace("&quot;", "\"").replace("&#39;", "'").replace("&amp;", "&")
}
#let html(s) = {
  if s == none { return [] }
  let s = str(s)
  if not s.contains("<") and not s.contains("&") { return s }
  let out = ()
  let (bold, ital, under) = (false, false, false)
  let pos = 0
  let fresh = true
  let piece(t) = {
    let c = text(weight: if bold { "bold" } else { "regular" },
      style: if ital { "italic" } else { "normal" }, entities(t))
    if under { underline(c) } else { c }
  }
  for m in s.matches(regex("<[^>]*>")) {
    let chunk = s.slice(pos, m.start).replace("\n", " ")
    if fresh { chunk = chunk.trim(at: start) }
    if chunk != "" { out.push(piece(chunk)); fresh = false }
    pos = m.end
    let tag = lower(m.text).replace(" ", "").replace("/>", ">")
    if tag.starts-with("<br") { out.push(linebreak()); fresh = true }
    else if tag in ("</p>", "</div>", "</li>", "</h1>", "</h2>", "</h3>") { out.push(parbreak()); fresh = true }
    else if tag == "<li>" { out.push([• ]) }
    else if tag in ("<b>", "<strong>") { bold = true }
    else if tag in ("</b>", "</strong>") { bold = false }
    else if tag in ("<i>", "<em>") { ital = true }
    else if tag in ("</i>", "</em>") { ital = false }
    else if tag == "<u>" { under = true }
    else if tag == "</u>" { under = false }
  }
  let rest = s.slice(pos).replace("\n", " ")
  if fresh { rest = rest.trim(at: start) }
  if rest.trim() != "" { out.push(piece(rest)) }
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
#let monate = ("Januar", "Februar", "März", "April", "Mai", "Juni", "Juli",
  "August", "September", "Oktober", "November", "Dezember")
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
#let mark-mode = upper(param("ShowCalibrationMark", fallback: "Y"))   // Y, V (nur Werte), N
#let mark-box(small: false) = if mark-mode == "N" { none } else { table(
  columns: 56pt, align: center + horizon, inset: 4pt,
  stroke: if mark-mode == "V" { none } else { 0.75pt },
  text(size: 7pt, get("calibration.certificate_display")),
  text(size: if small { 7pt } else { 8pt }, param("MarkNumber2", fallback: "D-K-\nYYYYY-ZZ-N")),
  text(size: if small { 7pt } else { 9pt }, get("calibration.calibration_month")),
) }
#let mark-on-following = mark-mode != "N" and on("ShowMarkOnFollowingPages")

// ---------- Dokument und Seiten ----------
#set document(title: "Kalibrierschein " + get("calibration.certificate_display", fallback: "ohne Nummer"),
  author: if lab-name != "" { lab-name } else { () })
#set text(font: "DejaVu Sans", size: 9pt, lang: "de", hyphenate: false)
#set par(leading: 0.55em, spacing: 0.9em)

#let pn-pos = param("PageNumberPosition", fallback: "HeaderLeft")
#let pn-in-header = pn-pos.starts-with("Header")
#let pn-align = if pn-pos.ends-with("Center") { center } else if pn-pos.ends-with("Right") { right } else { left }
#let page-number(n) = if pn-pos == "None" { [] } else { context {
  let total = counter(page).final().first()
  let de = if on("PageNumberShowTotal") [Seite #n von #total] else [Seite #n]
  let en = if on("PageNumberShowTotal") [Page #n of #total] else [Page #n]
  align(pn-align, move(dy: float(param("PageNumberOffsetY", fallback: "0")) * 1pt, [
    #text(size: 9pt, de)
    #if on("PageNumberBilingual") [ \ #text(size: 7pt, style: "italic", en)]
  ]))
} }
#let compact = not mark-on-following and on("CompactHeaderWithoutMark")

#set page(
  paper: "a4",
  margin: (left: 33pt, right: 27pt, top: if compact { 60pt } else { 106pt }, bottom: 40pt),
  footer: context {
    let n = here().page()
    if n > 1 and not pn-in-header { page-number(n) }
  },
  header-ascent: 12pt,
  // Versionskennung oben links nur auf dem Deckblatt, wie im JRXML.
  background: context if here().page() == 1 {
    place(top + left, dx: 17pt, dy: 14pt, text(size: 7.5pt, fill: luma(110), version))
  },
  header: context {
    let n = here().page()
    if n > 1 {
      let pn = if pn-in-header { page-number(n) } else { [] }
      if mark-on-following and not (pn-in-header and pn-align == right) {
        grid(columns: (1fr, auto), align: (left + top, right + top), pn, mark-box(small: true))
      } else if mark-on-following {
        grid(columns: (auto, 1fr), align: (left + top, right + top), mark-box(small: true), pn)
      } else { pn }
      v(-4pt)
      line(length: 100%, stroke: 0.75pt)
    }
  },
)

// ---------- Seite 1: Deckblatt ----------
// Oberes Drittel bleibt frei fürs Briefpapier (wie im JRXML).
#v(188pt)
#align(right, box(height: 74pt, if mark-mode != "N" {
  grid(columns: (auto, auto), column-gutter: 8pt, align: (left + horizon, left),
    if mark-mode == "Y" [#text(size: 10pt)[Kalibrierzeichen] \ #text(size: 7pt, style: "italic")[Calibration mark]],
    mark-box())
}))
#v(6pt)
#line(length: 100%, stroke: 0.75pt)
#v(4pt)

#let cover-row(de, en, value) = (bi(de, en), value)
#grid(columns: (186pt, 158pt, 1fr), column-gutter: 0pt,
  grid(columns: (186pt, 158pt), row-gutter: 7pt, align: (left + top, left + horizon),
    ..cover-row("Gegenstand", "Object", [#get("procedure.calibration_item") \ #get("device.model")]),
    ..cover-row("Hersteller", "Manufacturer", get("device.manufacturer")),
    ..cover-row("Typ", "Type", get("device.model")),
    ..cover-row("Fabrikat/Serien-Nr.", "Serial number",
      [#get("device.serial_number") \ #v(2pt) (Inv. Nr.: #get("device.asset_number"))]),
    grid.cell(colspan: 2, v(6pt)),
    ..cover-row("Auftraggeber", "Customer", get("customer.address_block")),
    grid.cell(colspan: 2, v(4pt)),
    ..cover-row("Datum der Kalibrierung", "Date of calibration", iso-date(get("calibration.calibration_date"))),
    ..cover-row("Auftragsnummer", "Order No.", get("calibration.custom_fields.C2314")),
    ..cover-row("Anzahl Seiten des Kalibrierscheins", "Number of Pages of the certificate",
      context [- #counter(page).final().first() -]),
  ),
  [],
  {
    set par(justify: true, leading: 0.32em)
    if param("Cert_description") != "" { html(param("Cert_description")) } else [Dieser Kalibrierschein dokumentiert die Rückführung auf
    nationale Normale zur Darstellung der Einheiten in Übereinstimmung mit dem Internationalen
    Einheitensystem (SI). Die DAkkS ist Unterzeichner der multilateralen Übereinkommen der
    European co-operation for Accreditation (EA) und der International Laboratory Accreditation
    Cooperation (ILAC) zur gegenseitigen Anerkennung der Kalibrierscheine. Für die Einhaltung
    einer angemessenen Frist zur Wiederholung der Kalibrierung ist der Benutzer verantwortlich.
    Die den Messwerten beigeordnete erweiterte Messunsicherheit ergibt sich aus der
    Standardmessunsicherheit durch Multiplikation mit dem Erweiterungsfaktor k = 2. Sie wurde
    gemäß DAkkS DKD-3 ermittelt. Der Wert der Messgröße liegt mit einer Wahrscheinlichkeit von
    95% im zugeordneten Werteintervall.]
  },
)
#v(8pt)
#par(leading: 0.35em)[Dieser Kalibrierschein darf nur vollständig und unverändert weiterverbreitet
  werden. Auszüge oder Änderungen bedürfen der Genehmigung sowohl der Deutschen
  Akkreditierungsstelle als auch des ausstellenden Kalibrierlaboratoriums. Kalibrierscheine ohne
  Unterschrift haben keine Gültigkeit.]
#v(10pt)
#line(length: 100%, stroke: 0.75pt)
#v(4pt)
#grid(columns: (176pt, 225pt, 1fr), row-gutter: 30pt,
  bi("Datum", "Date"),
  bi("Freigabe des Kalibrierscheins durch", "Approval of the certificate of calibration by"),
  bi("Bearbeiter", "Person in charge"),
  text(size: 10pt, iso-date(get("release.issue_date"))),
  if on("sign_names") { text(size: 7.5pt, get("release.approved_by_name")) },
  if on("sign_names") { text(size: 10pt, get("calibration.technician")) },
)

// ---------- Seiten 2 bis 4: Angaben zur Kalibrierung ----------
// Jeder Abschnitt hängt an seinem ShowGroup1*-Schalter; Texte, für die der
// Katalog einen Textbaustein oder ein *_override kennt, nehmen diesen zuerst.
#let group(flag, de, en, body) = if on(flag) { section(de, en); body }
#let text-or(name, fallback) = if param(name) != "" { html(param(name)) } else { fallback }

#pagebreak(weak: true)
#group("ShowGroup1CalibrationItem", "Kalibriergegenstand", "Unit under test",
  text-or("Asset_description", get("procedure.calibration_item")))
#group("ShowGroup1IncomingDate", "Datum der Anlieferung", "Incoming date",
  // im Beispiel trägt accuracy_class das Eingangsdatum
  text-or("IncomingDate_override", iso-date(get("device.accuracy_class"))))
#group("ShowGroup1Condition", "Zustand bei Eingang/Ausgang", "Incoming/outgoing condition",
  text-or("Condition_override",
    [Der Ergebnisbericht beschreibt den Zustand des Gerätes bei Eingang und bei Ausgang.]))
#group("ShowGroup1Procedure", "Kalibrierverfahren", "Calibration procedure",
  text-or("Calibration_procedure_1", get("procedure.calibration_method")))
#group("ShowGroup1ProcedureDocument", "Verfahrensanweisung", "Procedural document",
  text-or("Calibration_document", get("procedure.description")))
#group("ShowGroup1MeasurementConditions", "Messbedingungen", "Measurement condition",
  text-or("Measurements_description", get("procedure.measurement_conditions")))
#group("ShowGroup1CalibrationPlace", "Ort der Kalibrierung", "Place of calibration",
  text-or("CalibrationPlace_override", get("calibration.place")))
#group("ShowGroup1EnvironmentalConditions", "Umgebungsbedingungen", "Environmental conditions", {
  let env = get("environment.working_hours").split("|")
  grid(columns: (130pt, auto), row-gutter: 8pt,
    [Umgebungstemperatur:], env.at(0, default: ""),
    [Relative Luftfeuchte:], env.at(1, default: ""))
})
#group("ShowGroup1StandardsTraceability", "Verwendete Normale / Rückführung",
  "Standards used / traceability", {
  set text(size: 7pt)
  let h(de, en) = [#text(weight: "bold", de) \ #text(size: 5.5pt, style: "italic", en)]
  table(
    columns: (1fr, 1.3fr, 1fr, 0.8fr, 1.1fr, 1.7fr), align: center + horizon,
    stroke: (x, y) => if y == 0 { (top: 0.75pt, bottom: 0.75pt) } else { none },
    inset: (x: 3pt, y: 4pt),
    table.header(h("Inv.Nr", "Inventory No"), h("Beschreibung", "Description"),
      h("Hersteller", "Manufacturer"), h("Typ", "Type"), h("nächste Kal", "Cal Due"),
      h("Kalibrierscheinnummer", "Calibration certificate no.")),
    ..get("standards", fallback: ()).map(s => (get("asset_number", from: s), get("description", from: s),
      get("manufacturer", from: s), get("model", from: s),
      month-name(get("next_calibration_date", from: s)),
      get("certificate_number", from: s))).flatten(),
  )
})

#pagebreak(weak: true)
#group("ShowGroup1ResultsIntro", "Messergebnisse", "Measurements results",
  text-or("Results_description", [
    Die Messergebnisse sind ab Seite #context counter(page).final().first() wiedergegeben. \
    Alle angegebenen Messergebnisse beschreiben den kalibrierten Gegenstand zum Zeitpunkt und am
    Ort der Kalibrierung. Eine Aussage über das Langzeitverhalten ist damit nicht verbunden.]))
#group("ShowGroup1MeasurementUncertainty", "Messunsicherheiten", "Uncertainty of measurements",
  text-or("Uncertainty_description", [
Angegeben ist die erweiterte Messunsicherheit, die sich aus der Standardmessunsicherheit durch
Multiplikation mit dem Erweiterungsfaktor k = 2 ergibt. Sie wurde gemäß EA-4/02 M: 2022
Ermittlung der Messunsicherheit bei Kalibrierungen und JCGM 104:2009 Leitfaden zur Angabe der
Messunsicherheit (GUM) ermittelt. Der Wert der Messgröße liegt mit einer Wahrscheinlichkeit von
> 95 % im zugeordneten Werteintervall.

#emph[The uncertainties shown are the expanded uncertainties, which are calculated from the
standard uncertainties, multiplied by a coverage factor k = 2. They were calculated in accordance
with EA-4/02 M: 2022 Evaluation of the uncertainty of measurement in calibration and JCGM104:2009
Guide to the expression of uncertainty in measurement (GUM). The measured value is within the
corresponding interval with a probability of > 95%.]

Die Messunsicherheiten wurden mit der Software „GUM-Workbench“ abgeschätzt, die Ergebnisse
werden dokumentiert.

#emph[The calculations of uncertainty were performed using the software „GUM-Workbench“, the
results are documented.]]))
#group("ShowGroup1Conformity", "Konformität", "Conformity", [
  #text-or("Conformity_description_1", [Sofern Konformitätsaussagen erfolgen, werden diese unter
    Berücksichtigung der Messunsicherheit gemacht. Einschränkungen werden wie folgt
    gekennzeichnet:])
  #v(14pt)
  #grid(columns: (60pt, 1fr), row-gutter: 12pt,
    [?], [Messwert innerhalb der Herstellerspezifikationen. Es kann jedoch unter Berücksichtigung
      der Messunsicherheit keine Konformitätsaussage gemacht werden.],
    [!?], [Messwert außerhalb der Herstellerspezifikationen. Es kann jedoch unter Berücksichtigung
      der Messunsicherheit keine negative Konformitätsaussage gemacht werden.],
    [!], [Messwert außerhalb der Herstellerspezifikationen.],
    [\*], [Messergebnisse nicht im Akkreditierungsumfang des Kalibrierlaboratoriums.])
])

#pagebreak(weak: true)
#group("ShowGroup1AdditionalInformation", "Weitere Hinweise", "Additional information",
  text-or("Additional_information", [Die Deutsche Akkreditierungsstelle GmbH ist Unterzeichner
    der EA- und ILAC-Abkommen zur gegenseitigen Anerkennung von Kalibrierscheinen. Weitere
    Unterzeichner sind auf den Seiten von EA (www.european-accreditation.org) und ILAC
    (www.ilac.org) gelistet.]))

// ---------- Letzte Seite quer: Messergebnisse ----------
#set page(flipped: true)
#if on("ShowGroup1ResultsDetails") [
#section("Messergebnisse", "Measurements results")
#v(10pt)
#{
  set text(size: 6.5pt)
  let h(de, en) = [#text(weight: "bold", de) \ #v(3pt) #text(size: 5pt, style: "italic", en)]
  let verdict(r) = {
    let pf = get("pass_fail", from: r)
    let base = if pf == "Pass" { "i.T." } else if pf == "Fail" { "a.T." } else { pf }
    base + if get("accred", from: r) == "1" { "*" } else { "" }
  }
  let rows = ()
  for r in get("results", fallback: ()) {
    let f(name) = get(name, from: r)
    if present(f("remark")) and not present(f("test_desc")) {
      rows.push(table.cell(colspan: 9, align: left, text(size: 7pt, weight: "bold", f("remark"))))
    } else {
      rows += (align(left, pretty(f("test_desc"))), f("fixq"), f("lower_limit"),
        if present(f("uut_ind")) { f("uut_ind") } else { f("varq") },
        f("upper_limit"), f("rel_err"), f("exp_uncert"), f("tol_err"), verdict(r))
    }
  }
  table(
    columns: (1.4fr, 1fr, 1fr, 1fr, 1fr, 1.4fr, 1.5fr, 0.5fr, 1.1fr),
    align: (left, right, right, right, right, center, right, center, right),
    stroke: none, inset: (x: 3pt, y: 3pt),
    fill: (x, y) => if y == 0 { luma(243) },
    table.header(
      h("Messbedingungen", "Measuring Condition"), h("Sollwert", "True Value"),
      h("untere Spezifikation", "Lower Limit"), h("Messwert", "Measured Value"),
      h("obere Spezifikation", "Upper Limit"), h("% rel. Abweichung", "% rel. Deviation"),
      h("erweiterte Messunsicherheit", "Expanded Uncertainty of Measurement"),
      h("% Tol", "% Tol"), h("Konformität", "Conformity"),
    ),
    table.hline(stroke: 0.5pt + luma(150)),
    ..rows,
  )
  v(8pt)
  align(center, text(size: 6.5pt, param("Results_end_note", fallback: "---Ende des Ergebnisberichts---")))
}
]
