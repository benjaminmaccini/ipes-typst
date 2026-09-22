// Retheme test: the same content under two unrelated palettes. If any component
// hard-codes a colour, it shows up here as a swatch that did not move.
#import "../src/lib.typ": *
#set page(width: 17cm, height: auto, margin: 10mm)

#let specimen(t, name) = {
  theme-state.update(t)
  block(width: 100%, inset: 6mm, fill: t.colors.paper)[
    #set text(font: t.fonts.body, size: 9pt, fill: t.colors.ink)
    #text(font: t.fonts.display, size: 16pt, fill: t.colors.primary)[#upper(name)]
    #v(3mm)
    #stat(value: 70, unit: [%], label: [Share of something])
    #box-note(title: [A definition])[#lorem(18)]
    #case-study(title: [Somewhere], region: [Brazil])[#lorem(14)]
    #recommendation(title: [Do the thing])[#lorem(12)]
    #pull-quote(attribution: [Someone], wide: false)[#lorem(10)]
    #grid(
      columns: 11,
      ..t.colors.sequential.map(c => box(width: 100%, height: 8mm, fill: c)),
      box(width: 100%, height: 8mm),
      ..t.colors.categorical.map(c => box(width: 100%, height: 8mm, fill: c)),
    )
  ]
}

#specimen(make-theme(), "IPES default")
#v(6mm)
#specimen(
  make-theme(
    primary: rgb("#22223b"),
    accent: rgb("#c9184a"),
    support: rgb("#00a6a6"),
    paper: rgb("#fbf7f0"),
    ink: rgb("#1b1b1e"),
  ),
  "Rethemed",
)
