// codes.typ: Barcodes und QR-Codes der Etiketten-Pakete <NAME>-CALSERVER.
//
// Quelle: engine-compare/typst-lib/codes.typ, verteilt wie jr.typ von
// scripts/sync_typst_lib.py (mit vendor/tiaoma/, dem Zint-Plugin).
#import "jr.typ": jr
#import "vendor/tiaoma/lib.typ": qrcode, data-matrix, code128, code39

// Codes wie die Jasper-Komponenten: QR (ZXing) mit 4 Modulen Ruhezone,
// DataMatrix (barcode4j) mit einem Modul, beide mittig ins Feld eingepasst;
// Strichcodes (barcode4j) mit 10 Modulen Ruhezone links und rechts und der
// Klarschrift ohne Start-/Stoppzeichen unter den Strichen.
#let qr-box(code, size, ecc: 1) = box(width: size, height: size, align(center + horizon,
  qrcode(code, options: (option-1: ecc, whitespace-width: 4, whitespace-height: 4), width: size, height: size, fit: "contain")))
#let dm-box(code, size) = box(width: size, height: size, align(center + horizon,
  data-matrix(code, options: (whitespace-width: 1, whitespace-height: 1), width: size, height: size, fit: "contain")))
#let linear-box(kind, code, w, bars, hrt) = box(width: w, {
  kind(code, options: (show-hrt: false, whitespace-width: 10), width: w, height: bars, fit: "stretch")
  v(0pt, weak: true)
  align(center, jr(hrt, code))
})
