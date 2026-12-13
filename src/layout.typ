// ===========================================================================
// layout.typ — single- or multi-column body, and the items that span it.
//
// The column flow is Typst's own: `report(columns: 2)` sets page-level columns
// and `full-width` is a parent-scoped float. Those are the only primitives
// that let running text *and* footnotes flow on around a spanning item, which
// is why no layout package is involved.
//
// Components never ask "how many columns?" themselves. They call `full-width`,
// which bleeds into the margin in a one-column report and spans the columns in
// a multi-column one, so the same source compiles either way.
// ===========================================================================

#import "@preview/marginalia:0.3.1" as marginalia
#import "theme.typ": get-theme

/// `true` when the body is set in more than one column. Requires context.
#let is-multi-column() = get-theme().page.columns > 1

/// Give `body` the full width of the page.
///
/// In a one-column report this extends the block into the outer margin, in
/// place. In a multi-column report it spans every column and floats to the top
/// or bottom of the page, because text cannot flow past a spanning block in
/// the middle of a page.
///
/// A spanning item has to sit directly in the report body: inside a `block`,
/// `box` or grid cell there are no page columns left for it to span.
///
/// ```typ
/// #full-width[#figure(table(..), caption: [..]) <tab:prices>]
/// ```
#let full-width(
  /// Where the item goes in a multi-column report: `auto` (whichever end of
  /// the page is nearer), `top` or `bottom`. Ignored in one column.
  placement: auto,
  /// Space between the item and the text. `auto` follows the theme.
  clearance: auto,
  /// The item.
  body,
) = context {
  let t = get-theme()
  if t.page.columns > 1 {
    place(
      placement,
      scope: "parent",
      float: true,
      clearance: if clearance == auto { t.spacing.section } else { clearance },
      // `place` hands its own alignment down; spanning items should read the
      // same wherever they land.
      align(start + top, block(width: 100%, body)),
    )
  } else {
    marginalia.wideblock(body)
  }
}

/// The page margins for the active column mode, as `marginalia.setup` options.
/// One column keeps the wide note margins; several columns need that room for
/// text, so the note column is dropped.
#let _margins(t) = if t.page.columns > 1 {
  let m = t.page.column-margin
  (inner: (far: m, width: 0mm, sep: 0mm), outer: (far: m, width: 0mm, sep: 0mm))
} else {
  (inner: t.page.inner, outer: t.page.outer)
}

/// Set `body` in the theme's columns. Applied by `report`.
#let _column-body(t, body) = if t.page.columns > 1 {
  set columns(gutter: t.page.gutter)
  set page(columns: t.page.columns)
  body
} else { body }
