# dossier

A Typst template for comprehensive, design-forward **policy reports** — the
genre of IPES-Food's *The New Geopolitics of Food* and *Food From Somewhere*:
section openers over full-bleed photography, numbered boxes and case studies,
data stories that get a landscape spread when they need one, pull quotes, a
dual footnote/endnote system, and a palette you change in one line.

The defaults are the IPES look. Nothing about the library assumes it.

```typ
#import "@local/dossier:0.1.0": *

#show: report.with(
  title: [The new geopolitics of food],
  subtitle: [Navigating policies for resilient self-reliance],
  eyebrow: [A Special Report],
  publisher: [IPES-Food],
  date: [September 2026],
  theme: make-theme(primary: rgb("#1f4d3d"), accent: rgb("#e0562a")),
  cover: (image: read("assets/cover.jpg", encoding: none), treatment: "scrim"),
  endnotes: bibliography("refs.bib", style: "nature"),
  back: (contact: [...], url: "https://example.org"),
)

#section-opener(lede: [...])[The new geopolitics of food]

== What is driving this shift?

Prose with an explanatory aside#aside[Numbered i, ii, iii at the foot of the
page.] and a source citation. @clapp2020food

#pull-quote(attribution: [IPES-Food])[Territorial markets feed most of the world.]

#box-note(title: [Supply management], tag: <box:sm>)[A definition.]   // → BOX 1

#case-study(title: [Public procurement], region: [Brazil])[...]        // → CASE STUDY 1

#data-story(title: [Import dependence], width: "spread")[               // → FIGURE 1
  #map(read("assets/world.geojson", encoding: none), property: "import_share")
]
```

## Getting started

```sh
make fonts    # fetch the vendored OFL fonts (once)
make link     # register as @local/dossier:0.1.0 on this machine
make build    # compile the demo report to build/demo.pdf
make columns  # the same demo in two columns, to build/demo-columns.pdf
make watch    # recompile on save
make docs     # generate build/manual.pdf from the docstrings
make test     # compile everything under tests/
```

`template/main.typ` is a full worked demo exercising every public function. The
prose is `lorem()` on purpose — it is there to show the machinery and to act as
a visual regression test.

## One column or two

```typ
#show: report.with(columns: 2, ..)
```

`columns: 1` (the default) is the classic measure with a note margin.
`columns: 2` drops the note margin and sets the body on a two-column grid;
section openers, covers, contents and endnotes keep their own layout. The same
source compiles either way:

| | `columns: 1` | `columns: 2` |
|---|---|---|
| `full-width[..]`, `data-story(width: "wide")` | bleeds into the margin, in place | spans both columns, floats to the top or bottom of the page |
| `stat-row` | in the measure | spans both columns |
| `pull-quote` | bleeds into the margin | stays in its column |
| boxes, case studies, `figure`, `data-story` | in the measure | stay in their column |
| `margin-note` | in the margin | becomes a footnote |

`wide: true` / `wide: false` overrides the default on `pull-quote`, `stat` and
`stat-row`. Wrap any other block in `full-width` to span it, including tables:

```typ
#full-width[#figure(table(..), caption: [..]) <tab:prices>]
#data-story(width: "wide", placement: top, ..)[..]
```

Spanning items must sit directly in the report body, not inside a `block` or
`grid`. The geometry is in the theme: `make-theme(page: (gutter: 7mm,
column-margin: 18mm))`. This is Typst's own page columns and parent-scoped
floats; columns are filled in order, so the last page of a section is not
balanced.

## Using it in typst.app

The web app has no `@local` namespace and no `--font-path`, so a project there
needs the library and the fonts uploaded into it. `make webapp` assembles
exactly that:

```sh
make webapp     # -> build/webapp/
```

Upload the *contents* of `build/webapp/` to a new typst.app project — keeping
`assets/` and `fonts/` as folders — set the project's compiler version to
**0.14.x**, and open `main.typ`. Nothing else changes: the `@preview` packages
resolve from Universe, fonts uploaded into a project take precedence over the
server's, and the WASM-backed packages (`mercator`, `muchpdf`, `grayness`,
`tiaoma`) run in the browser.

`build/dossier.typ` is the whole library flattened into one file, generated
from `src/` by `make bundle` — there is no second copy to maintain. In the web
app you import it directly:

```typ
#import "dossier.typ": *
```

## What's in it

| | |
|---|---|
| **Document** | `report` · `front-cover` · `credits-page` · `back-cover` · `contents` · `index-of` |
| **Sections** | `section-opener` with `"scrim"` / `"tint"` / `"flat"` image treatments; per-section accent cycling |
| **Blocks** | `box-note` · `case-study` · `key-messages` · `recommendation` |
| **Emphasis** | `pull-quote` · `epigraph` · `stat` · `stat-row` |
| **Layout** | `report(columns: 1)` or `2` · `full-width` for items that span the page |
| **Notes** | `aside` (roman footnotes) · `margin-note` · `endnotes` (numbered, from BibTeX) |
| **Figures** | `data-story` at `"column"` / `"wide"` / `"full"` / `"spread"` |
| **Data** | `asset` · `chart` · `map` · `chart-theme` · `chart-colours` |
| **Theme** | `make-theme` · `ipes-theme` · `get-theme` · `themed` · `section-accent` |

### Three ideas worth knowing

**One themed state.** `report(theme: ..)` resolves a theme into a `state` that
every component reads through `context`. The palette is role-based — `ink`,
`paper`, `primary`, `accent`, `support`, `muted`, plus `sequential` and
`categorical` ramps — and anything left `auto` is *derived* from what you did
pass, hue-rotated onto explicit tonal targets. Change `make-theme(..)` and the
whole document moves, charts and maps included. `tests/retheme.typ` is the proof.

**Blocks are figures.** Boxes, case studies, recommendations and data stories
are `figure`s with custom `kind`s, so numbering, `@ref` and
`index-of(kind: "box")` come for free. Because they carry their own `show`
rules, a label has to be passed in rather than attached at the call site:
`box-note(.., tag: <box:sm>)`, then `@box:sm`.

**Two note streams, kept apart.** `aside[..]` makes an explanatory footnote
numbered i, ii, iii at the foot of the page. `@key` makes a source citation,
numbered 1, 2, 3, collected into an `ENDNOTES` section at the back. Typst reads
BibTeX natively, so citations need no package — the endnote list is just
`bibliography(..)` in a numeric CSL style. The default is `nature`, which gives
the superscript numerals the source reports use; `vancouver` and `ieee` also
work, as does a custom `.csl`.

## Packages it builds on

Nothing here is reimplemented that a package already does well, and the
underlying engines stay reachable — `lib.typ` re-exports them so a report needs
one import line.

| Package | Doing what |
|---|---|
| [`meander`](https://typst.app/universe/package/meander) | text threading and image wrap-around. Deliberately **not** wrapped: hand it a page and it governs that page, nothing else. |
| [`hydra`](https://typst.app/universe/package/hydra) | running headers that know which section they are in |
| [`marginalia`](https://typst.app/universe/package/marginalia) | margin notes, and the wide-blocks that pull quotes and wide figures bleed into |
| [`outrageous`](https://typst.app/universe/package/outrageous) | outline entry styling (the dot leaders) |
| [`showybox`](https://typst.app/universe/package/showybox) | the box frames |
| [`gribouille`](https://typst.app/universe/package/gribouille) | grammar-of-graphics charts, pre-themed by `chart` |
| [`mercator`](https://typst.app/universe/package/mercator) | GeoJSON/TopoJSON maps, 30+ projections |
| [`muchpdf`](https://typst.app/universe/package/muchpdf) | PDF exports placed as vectors, not rasters |
| [`grayness`](https://typst.app/universe/package/grayness) | desaturation for the `"tint"` image treatment |
| [`droplet`](https://typst.app/universe/package/droplet) · [`zero`](https://typst.app/universe/package/zero) · [`tiaoma`](https://typst.app/universe/package/tiaoma) · [`tidy`](https://typst.app/universe/package/tidy) | drop caps · number formatting · the back-cover QR · this manual |

Worth layering in when you need them, already compatible: `glossarium`
(acronym lists — policy reports are acronym-dense), `alexandria` (per-section
bibliographies), `cetz` (bespoke diagrams, re-exported), `subpar` (sub-figures),
`zebraw` (code), `pillar` (table column specs).

## Notes and constraints

- **Typst 0.14.2.** `gribouille` is pinned to 0.6.0 and `faboxyst` is unusable;
  both 0.7.0 and faboxyst require Typst 0.15.
- **Typst 0.14 cannot use variable fonts** — it silently collapses them to the
  regular weight. `make fonts` therefore fetches *static* Open Sans instances
  plus Bebas Neue, all OFL. Every font stack also declares a macOS fallback
  (`Bebas Neue → DIN Alternate`, `Open Sans → Avenir Next`), so `make fallback`
  compiles without `--font-path` — with warnings, and a different look.
- **Image and data paths must be bytes or root-absolute.** Typst resolves a
  relative path against the file containing the call, so a bare relative path
  handed to a library function resolves *inside the package*. Pass
  `read("assets/x.png", encoding: none)`. See `bleed` for the full rule.
- `grayness` emits one deprecation warning per build (`path` → `curve`);
  it is upstream and harmless.
- The demo's `assets/world.geojson` is Natural Earth (public domain),
  simplified, with **synthetic** `import_share` values — illustrative only.
