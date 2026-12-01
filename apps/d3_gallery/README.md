# D3 Gallery for Flutter

An interactive gallery of native Dart and Flutter data visualizations modeled
after the official [Observable D3 Gallery](https://observablehq.com/@d3/gallery).

Every chart renders directly onto Flutter's `Canvas` using the native Dart D3
module ports in `packages/flutter_d3_*_port` — with no WebView and no
JavaScript.

## Categories

The gallery follows the 12-category organization of `observablehq.com/@d3/gallery`:

1. **Animation** — Bar chart race
2. **Interaction** — Zoomable scatterplot
3. **Analysis** — Volcano contours
4. **Hierarchies** — Treemap
5. **Networks** — Force-directed graph
6. **Bars** — Bar chart
7. **Lines** — Line chart
8. **Areas** — Streamgraph
9. **Radial** — Donut chart
10. **Annotation** — Inline labels
11. **Maps** — Orthographic globe
12. **Just for fun** — Voronoi diagram

## Running

From the workspace root:

```bash
flutter pub get
dart run melos run d3:gallery          # Chrome
dart run melos run d3:gallery:macos    # macOS desktop
dart run melos run d3:gallery:build:web
```

Deep-linking via query parameters is supported on the web:

- `?category=<id>` — filter to a category (`bars`, `lines`, `areas`, `hierarchies`, etc.)
- `?chart=<slug>` — open a specific visualization directly (`?chart=streamgraph`)

## Adding a new visualization

1. Create a self-contained chart file under `lib/src/charts/<slug>_chart.dart`
   containing:
   - A lightweight live thumbnail widget (rendered natively on `Canvas`), and
   - The full interactive page wrapped in `GalleryChartScaffold`.
2. Register a `GalleryChartEntry` in `lib/src/gallery_catalog.dart`.
3. Add a widget test assertion in `test/d3_gallery_test.dart`.
