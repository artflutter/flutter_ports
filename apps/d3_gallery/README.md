# D3 Gallery for Flutter

A complete 100% parity gallery of native Dart and Flutter data visualizations
matching the canonical [Observable D3 Gallery](https://observablehq.com/@d3/gallery)
(**14 categories, 174 canonical visualizations** + 2 bonus interactive demos =
**176 live visualizations**).

Every visualization renders directly onto Flutter's `Canvas` using the native
Dart D3 module ports in `packages/flutter_d3_*_port` — with zero WebViews, zero
JavaScript, a collapsible syntax-highlighted Dart source viewer, and live
**Try in DartPad** and **Observable** links on every chart page.

## Categories (14 / 14 — 174 / 174 canonical charts)

See [doc/parity.md](doc/parity.md) for the complete item-by-item checklist:

1. **Animation** — 23 visualizations
2. **Interaction** — 9 canonical + 1 bonus (`Zoomable scatterplot`)
3. **Analysis** — 14 visualizations
4. **Hierarchies** — 14 visualizations
5. **Networks** — 11 visualizations
6. **Bars** — 14 visualizations
7. **Lines** — 15 visualizations
8. **Areas** — 11 visualizations
9. **Dots** — 11 visualizations
10. **Radial** — 5 visualizations
11. **Annotation** — 8 visualizations
12. **Maps** — 22 visualizations
13. **Essays** — 4 visualizations
14. **Just for fun** — 13 canonical + 1 bonus (`Voronoi diagram`)

## Running

From the workspace root:

```bash
flutter pub get
dart run melos run d3:gallery          # Chrome
dart run melos run d3:gallery:macos    # macOS desktop
dart run melos run d3:gallery:build:web
```

Deep-linking via query parameters is supported on the web:

- `?category=<id>` — filter to a category (`bars`, `lines`, `areas`, `hierarchies`, `maps`, etc.)
- `?chart=<slug>` — open a specific visualization directly (`?chart=streamgraph`)

## Packing DartPad archives

```bash
cd apps/d3_gallery
dart tool/dartpad_archives.dart build/dartpad
```
