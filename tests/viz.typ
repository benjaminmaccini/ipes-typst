#import "../src/lib.typ": *
#set page(width: 18cm, height: auto, margin: 10mm)
#set text(font: "Open Sans", size: 9pt)

== Choropleth
#map(
  read("../template/assets/world.geojson", encoding: none),
  property: "import_share",
  projection: "natural_earth",
  legend-title: [Share of calories imported, %],
  width: 100%,
)

== Flat map
#map(read("../template/assets/world.geojson", encoding: none), projection: "robinson", graticule: (step: 30), width: 60%)
