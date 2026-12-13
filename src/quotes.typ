// ===========================================================================
// quotes.typ — pull quotes, epigraphs and statistic callouts.
//
// These are the "picked-out" elements that break up long policy prose. `wide`
// gives one the full page width through `full-width`: a bleed into the margin
// in a one-column report, a span across the grid in a multi-column one.
// ===========================================================================

#import "@preview/zero:0.7.0"
#import "theme.typ": get-theme, section-accent
#import "layout.typ": full-width, is-multi-column
#import "marks.typ": source-note

/// A pull quote: a sentence lifted from the body and set large.
///
/// ```typ
/// #pull-quote(attribution: [IPES-Food, 2024])[
///   Territorial markets feed the majority of the world's population.
/// ]
/// ```
#let pull-quote(
  /// Who said it. Set small beneath the quote.
  attribution: none,
  /// Override the accent.
  accent: auto,
  /// `true` gives the block the full page width. `auto` does so in a
  /// one-column report and keeps the quote in its column otherwise.
  wide: auto,
  /// Set `false` to drop the leading rule.
  rule: true,
  /// The quotation.
  body,
) = context {
  let t = get-theme()
  let c = if accent == auto { section-accent() } else { accent }

  let inner = block(
    width: 100%,
    above: t.spacing.section,
    below: t.spacing.section,
    breakable: false,
    {
      if rule {
        line(length: 18%, stroke: (thickness: 3pt, paint: c, cap: "square"))
        v(0.6em)
      }
      set text(size: t.scale.h2, weight: 300, fill: t.colors.ink)
      set par(leading: 0.66em, justify: false)
      body
      if attribution != none {
        v(0.6em)
        set text(size: t.scale.fine, weight: 700, tracking: 0.16em, fill: c)
        upper(attribution)
      }
    },
  )

  let wide = if wide == auto { not is-multi-column() } else { wide }
  if wide { full-width(inner) } else { inner }
}

/// An epigraph: a short quotation set above or beneath a heading.
#let epigraph(
  /// Attribution line.
  source: none,
  /// The quotation.
  body,
) = context {
  let t = get-theme()
  block(width: 82%, above: t.spacing.block, below: t.spacing.section, {
    set text(size: t.scale.base, style: "italic", fill: t.colors.muted)
    set par(leading: 0.64em)
    body
    if source != none {
      v(0.35em)
      set text(size: t.scale.fine, style: "normal", tracking: 0.12em, weight: 600)
      upper[— #source]
    }
  })
}

/// A statistic callout: one big number carrying one claim.
///
/// `value` may be a number (grouped with `zero`), a string, or content.
///
/// ```typ
/// #stat(value: 70, unit: [%], label: [of the world is fed by small-scale producers])
/// ```
#let stat(
  /// The figure itself.
  value: none,
  /// Unit or suffix, set smaller beside the value.
  unit: none,
  /// The claim the figure supports.
  label: none,
  /// Provenance, set beneath the label.
  source: none,
  /// Override the accent.
  accent: auto,
  /// Size of the figure. `auto` is sized to work both on its own and inside a
  /// `stat-row`; pass `theme.scale.mega` for the full-page treatment.
  size: auto,
  /// `true` gives the block the full page width.
  wide: false,
) = context {
  let t = get-theme()
  let c = if accent == auto { section-accent() } else { accent }
  let size = if size == auto { t.scale.display * 1.2 } else { size }

  let shown = if type(value) in (int, float) {
    zero.num(str(value))
  } else { value }

  let inner = block(
    width: 100%,
    above: t.spacing.block * 1.2,
    below: t.spacing.block * 1.2,
    breakable: false,
    {
      set par(leading: 0.4em)
      // One box, so the unit can never be orphaned onto its own line.
      box({
        text(font: t.fonts.display, size: size, fill: c)[#shown]
        if unit != none {
          text(font: t.fonts.display, size: size * 0.45, fill: c)[#unit]
        }
      })
      if label != none {
        v(0.25em)
        block(width: 100%)[
          // Narrow columns plus justification plus hyphenation is how a stat
          // row turns into a wall of broken words.
          #set text(size: t.scale.small, weight: 300, fill: t.colors.ink, hyphenate: false)
          #set par(leading: 0.6em, justify: false)
          #label
        ]
      }
      if source != none {
        v(0.3em)
        source-note(source)
      }
    },
  )

  if wide { full-width(inner) } else { inner }
}

/// A row of statistics, sized evenly. Pass the results of `stat`.
#let stat-row(
  /// `true` gives the row the full page width. `auto` does so only in a
  /// multi-column report, where a single column is too narrow for a row.
  wide: auto,
  /// Where a spanning row goes: `auto`, `top` or `bottom`. See `full-width`.
  placement: auto,
  /// The results of `stat`.
  ..items,
) = context {
  let t = get-theme()
  let cells = items.pos()
  let wide = if wide == auto { is-multi-column() } else { wide }
  let row = block(width: 100%, above: t.spacing.section, below: t.spacing.section, grid(
    columns: cells.map(_ => 1fr),
    column-gutter: 1.4em,
    ..cells,
  ))
  if wide { full-width(placement: placement, row) } else { row }
}
