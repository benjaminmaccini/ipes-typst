#import "../src/theme.typ": *
#set page(width: 14cm, height: auto, margin: 8mm)
#set text(size: 9pt)
#let swatches(t, label) = {
  text(weight: 700)[#label]
  linebreak()
  for c in t.colors.sequential { box(width: 1.6cm, height: 0.9cm, fill: c) }
  h(4mm)
  for c in t.colors.categorical { box(width: 1.6cm, height: 0.9cm, fill: c) }
  linebreak(); v(2mm)
}
#swatches(make-theme(), "IPES default")
#swatches(make-theme(primary: rgb("#2b3a67"), accent: rgb("#c94f7c")), "Retheme")
base=#make-theme().scale.base / caps=#make-theme().options.caps-headers
