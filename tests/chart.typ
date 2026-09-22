#import "../src/lib.typ": *
#set page(width: 16cm, height: auto, margin: 10mm)
#set text(font: "Open Sans", size: 9pt)

#let d = (
  (year: 2019, region: "Global South", index: 100),
  (year: 2020, region: "Global South", index: 108),
  (year: 2021, region: "Global South", index: 126),
  (year: 2022, region: "Global South", index: 159),
  (year: 2023, region: "Global South", index: 148),
  (year: 2019, region: "Global North", index: 100),
  (year: 2020, region: "Global North", index: 103),
  (year: 2021, region: "Global North", index: 112),
  (year: 2022, region: "Global North", index: 131),
  (year: 2023, region: "Global North", index: 124),
)

#chart(
  data: d,
  mapping: gg.aes(x: "year", y: "index", colour: "region"),
  layers: (gg.geom-line(linewidth: 1.6pt), gg.geom-point(size: 3pt)),
  labels: gg.labels(x: "Year", y: "Food price index (2019 = 100)"),
  width: 13cm, height: 6cm,
)
