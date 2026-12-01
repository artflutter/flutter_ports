# 0.1.0

- Port d3-axis 3.0.0: `axisTop`, `axisRight`, `axisBottom`, `axisLeft`, `AxisOrientation`,
  `Axis<D>`, `AxisScale<D>`, `AxisTick<D>`, `AxisLayout<D>`, and `AxisTickSpec`
  (`AxisTickCount`, `AxisTickInterval`).
- Fully statically typed native Dart API with zero `dynamic`, zero `Object?` escape hatches, and
  zero JavaScript runtime. Includes typed `AxisScale` factories and `.toAxisScale()` extensions
  for `ScaleLinear`, `ScaleLog`, `ScalePow`, `ScaleSymlog`, `ScaleIdentity`, `ScaleRadial`,
  `ScaleTime`, `ScaleBand`, `ScalePoint`, and `ScaleOrdinal`.
- `lib/d3_axis.dart` is 100% pure Dart (zero Flutter import), computing axis layouts, tick
  positions, band centering, formatted labels, SVG `domainPath()`, and `CanvasPath` drawing.
- `lib/flutter_d3_axis_port.dart` adds native Flutter `Canvas` rendering (`paintAxis`, `AxisStyle`,
  `AxisPaintCache`, `D3AxisPainter`).
- Optimized hot paths: zero-closure tick layout generation, direct `Float64List` tick coordinate
  emission, single-pass `CanvasPath`/`UiPathContext` domain + tick batching, and pre-sized tick
  lists.
