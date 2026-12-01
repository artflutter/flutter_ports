// Original code, not ported from D3: central catalog of D3 Gallery examples.

import 'package:d3_gallery/src/catalog/analysis_catalog.dart';
import 'package:d3_gallery/src/catalog/animation_catalog.dart';
import 'package:d3_gallery/src/catalog/annotation_catalog.dart';
import 'package:d3_gallery/src/catalog/areas_catalog.dart';
import 'package:d3_gallery/src/catalog/bars_catalog.dart';
import 'package:d3_gallery/src/catalog/dots_catalog.dart';
import 'package:d3_gallery/src/catalog/essays_catalog.dart';
import 'package:d3_gallery/src/catalog/fun_catalog.dart';
import 'package:d3_gallery/src/catalog/hierarchies_catalog.dart';
import 'package:d3_gallery/src/catalog/interaction_catalog.dart';
import 'package:d3_gallery/src/catalog/lines_catalog.dart';
import 'package:d3_gallery/src/catalog/maps_catalog.dart';
import 'package:d3_gallery/src/catalog/networks_catalog.dart';
import 'package:d3_gallery/src/catalog/radial_catalog.dart';
import 'package:d3_gallery/src/gallery_model.dart';

/// Ordered registry of visualizations in the D3 Gallery, covering all 14
/// categories and 174 canonical visualizations of
/// `https://observablehq.com/@d3/gallery` plus 2 bonus interactive demos.
final List<GalleryChartEntry> galleryCatalog =
    List<GalleryChartEntry>.unmodifiable([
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
      ...buildFunCatalog(),
    ]);

/// Looks up a [GalleryChartEntry] by its URL [slug], or returns `null`.
GalleryChartEntry? galleryEntryBySlug(String? slug) {
  if (slug == null) return null;
  final normalized = slug.trim().toLowerCase();
  for (final entry in galleryCatalog) {
    if (entry.slug == normalized) return entry;
  }
  return null;
}
