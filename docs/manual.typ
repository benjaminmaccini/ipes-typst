// Reference manual, generated from the docstrings in src/.
// Build with `make docs`.

#import "@preview/tidy:0.4.3"
#import "../src/theme.typ": ipes-theme

#let t = ipes-theme

#set page(
  paper: "a4",
  margin: (x: 24mm, y: 22mm),
  numbering: "1",
  header: context if counter(page).get().first() > 1 {
    set text(size: 7pt, fill: t.colors.muted, tracking: 0.14em)
    upper[dossier — reference]
    line(length: 100%, stroke: (thickness: 0.5pt, paint: t.colors.rule))
  },
)
#set text(font: t.fonts.body, size: 9.5pt, fill: t.colors.ink)
#set par(justify: true, leading: 0.62em)
#show link: set text(fill: t.colors.primary)

#align(center)[
  #text(font: t.fonts.display, size: 40pt, fill: t.colors.primary)[DOSSIER]
  #v(-0.4em)
  #text(size: 11pt, fill: t.colors.muted)[Reference manual · version 0.1.0]
  #v(0.6em)
  #line(length: 30%, stroke: (thickness: 3pt, paint: t.colors.accent, cap: "square"))
]

#v(1.5em)

#outline(depth: 1, title: [Contents])

#pagebreak()

#let chapter(file, name, blurb) = {
  heading(level: 1, name)
  blurb
  tidy.show-module(
    tidy.parse-module(read(file), name: name, scope: (:)),
    style: tidy.styles.default,
    show-module-name: false,
    first-heading-level: 1,
    // Helpers are named with a leading underscore; they are not API.
    omit-private-definitions: true,
    omit-private-parameters: true,
  )
}

#chapter("../src/theme.typ", "theme", [
  Design tokens. `make-theme` is the one call that decides how a report looks;
  everything else reads the result out of `theme-state`.
])

#chapter("../src/doc.typ", "doc", [
  The `report` show rule: page geometry, running headers, folios, and the
  front- and back-matter slots.
])

#chapter("../src/layout.typ", "layout", [
  The column grid, and `full-width` for the items that span it.
])

#chapter("../src/sections.typ", "sections", [
  Section openers and heading presentation.
])

#chapter("../src/covers.typ", "covers", [
  Front cover, credits page, back cover.
])

#chapter("../src/contents.typ", "contents", [
  Table of contents and the secondary indices.
])

#chapter("../src/callouts.typ", "callouts", [
  Boxes, case studies, key messages and recommendations.
])

#chapter("../src/quotes.typ", "quotes", [
  Pull quotes, epigraphs and statistic callouts.
])

#chapter("../src/notes.typ", "notes", [
  The dual note system: roman footnotes for asides, numbered endnotes for
  sources.
])

#chapter("../src/stories.typ", "stories", [
  Data stories — figures that carry an argument.
])

#chapter("../src/viz.typ", "viz", [
  Imported assets, gribouille charts and mercator maps, all bound to the theme.
])

#chapter("../src/marks.typ", "marks", [
  Small typographic primitives shared by the other modules.
])
