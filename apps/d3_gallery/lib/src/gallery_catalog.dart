// Original code, not ported from D3: central catalog of D3 Gallery examples.

import 'package:d3_gallery/src/catalog/analysis_catalog.dart';
import 'package:d3_gallery/src/catalog/animation_catalog.dart';
import 'package:d3_gallery/src/catalog/annotation_catalog.dart';
import 'package:d3_gallery/src/catalog/areas_catalog.dart';
import 'package:d3_gallery/src/catalog/bars_catalog.dart';
import 'package:d3_gallery/src/catalog/dots_catalog.dart';
import 'package:d3_gallery/src/catalog/essays_catalog.dart';
import 'package:d3_gallery/src/catalog/hierarchies_catalog.dart';
import 'package:d3_gallery/src/catalog/interaction_catalog.dart';
import 'package:d3_gallery/src/catalog/lines_catalog.dart';
import 'package:d3_gallery/src/catalog/maps_catalog.dart';
import 'package:d3_gallery/src/catalog/networks_catalog.dart';
import 'package:d3_gallery/src/catalog/radial_catalog.dart';
import 'package:d3_gallery/src/charts/voronoi_chart.dart';
import 'package:d3_gallery/src/gallery_model.dart';

/// Ordered registry of visualizations in the D3 Gallery, covering all 14
/// categories of `https://observablehq.com/@d3/gallery`.
final List<GalleryChartEntry> galleryCatalog = _buildCatalog();

/// Looks up a [GalleryChartEntry] by its URL [slug], or returns `null`.
GalleryChartEntry? galleryEntryBySlug(String? slug) {
  if (slug == null) return null;
  final normalized = slug.trim().toLowerCase();
  for (final entry in galleryCatalog) {
    if (entry.slug == normalized) return entry;
  }
  return null;
}

List<GalleryChartEntry> _buildCatalog() {
  late final GalleryChartEntry voronoi;

  voronoi = GalleryChartEntry(
    slug: 'voronoi-diagram',
    title: 'Voronoi diagram',
    subtitle:
        'Pointer-tracked nearest-site tessellation and Delaunay triangulation.',
    category: GalleryCategory.fun,
    observablePath: '@d3/delaunay-find',
    sourceFile: 'lib/src/charts/voronoi_chart.dart',
    modules: const ['d3-delaunay', 'd3-random', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const VoronoiThumbnail(),
    pageBuilder: (_) => VoronoiPage(entry: voronoi),
  );

  return List<GalleryChartEntry>.unmodifiable([
    ...buildAnimationCatalog(),
    ...buildInteractionCatalog(),
    ...buildAnalysisCatalog(),
    ...buildHierarchiesCatalog(),
    ...buildNetworksCatalog(),
    ...buildBarsCatalog(),
    ...buildLinesCatalog(),
    ...buildAreasCatalog(),
    ...buildDotsCatalog(),
    ...buildRadialCatalog(),
    ...buildAnnotationCatalog(),
    ...buildMapsCatalog(),
    ...buildEssaysCatalog(),
    voronoi,
  ]);
}
