// Two-column body: text flows around spanning items, numbering stays in source
// order, references resolve, margin notes fall back to footnotes.
#import "../src/lib.typ": *
#show: report.with(title: [Columns], cover: none, contents: false, columns: 2)

#section-opener[First]
== Text
#lorem(120)#margin-note[A note that becomes a footnote.] See @col, @wide and @tab.

#data-story(title: [In a column], tag: <col>)[#rect(width: 100%, height: 3cm)]
#lorem(60)
#data-story(title: [Across the page], width: "wide", tag: <wide>)[#rect(width: 100%, height: 4cm)]
#lorem(90)
#pull-quote[#lorem(12)]
#data-story(title: [In a column again])[#rect(width: 100%, height: 3cm)]
#lorem(160)
#stat-row(stat(value: 1, label: [a]), stat(value: 2, label: [b]), stat(value: 3, label: [c]))
#full-width(placement: bottom)[#figure(table(columns: (1fr,) * 4, [a], [b], [c], [d]), caption: [T]) <tab>]
#lorem(300)
#data-story(title: [Landscape], width: "spread")[#rect(width: 100%, height: 8cm)]
#lorem(60)

// Numbering follows the source, not where the floats land.
#context {
  let n = query(figure.where(kind: "story")).map(f => f.counter.at(f.location()).first())
  assert.eq(n, (1, 2, 3, 4))
}
