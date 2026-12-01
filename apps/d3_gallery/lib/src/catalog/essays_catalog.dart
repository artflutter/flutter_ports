// Original code, not ported from D3: catalog entries for Essays (4/4).

import 'package:d3_gallery/src/charts/essays/centerline_labeling_chart.dart';
import 'package:d3_gallery/src/charts/essays/d3_pack_enclose_chart.dart';
import 'package:d3_gallery/src/charts/essays/methods_of_comparison_chart.dart';
import 'package:d3_gallery/src/charts/essays/predator_and_prey_chart.dart';
import 'package:d3_gallery/src/gallery_model.dart';

/// All 4 canonical Observable D3 Gallery **Essays** visualizations.
List<GalleryChartEntry> buildEssaysCatalog() {
  late final GalleryChartEntry packEnclose;
  late final GalleryChartEntry centerlineLabeling;
  late final GalleryChartEntry methodsOfComparison;
  late final GalleryChartEntry predatorAndPrey;

  packEnclose = GalleryChartEntry(
    slug: 'd3-packenclose',
    title: 'd3.packEnclose',
    subtitle: 'Interactive smallest enclosing circle via Welzl algorithm.',
    category: GalleryCategory.essays,
    observablePath: '@d3/d3-packenclose',
    sourceFile: 'lib/src/charts/essays/d3_pack_enclose_chart.dart',
    modules: const ['d3-hierarchy', 'd3-random'],
    thumbnailBuilder: (_) => const PackEncloseThumbnail(),
    pageBuilder: (_) => PackEnclosePage(entry: packEnclose),
  );

  centerlineLabeling = GalleryChartEntry(
    slug: 'centerline-labeling',
    title: 'Centerline labeling',
    subtitle:
        'Voronoi medial-axis skeleton extraction and curved polygon text.',
    category: GalleryCategory.essays,
    observablePath: '@veltman/centerline-labeling',
    sourceFile: 'lib/src/charts/essays/centerline_labeling_chart.dart',
    modules: const ['d3-delaunay', 'd3-polygon'],
    thumbnailBuilder: (_) => const CenterlineLabelingThumbnail(),
    pageBuilder: (_) => CenterlineLabelingPage(entry: centerlineLabeling),
  );

  methodsOfComparison = GalleryChartEntry(
    slug: 'methods-of-comparison-compared',
    title: 'Methods of comparison, compared',
    subtitle: 'Two lines vs difference, log ratio, and indexed % side-by-side.',
    category: GalleryCategory.essays,
    observablePath: '@mbostock/methods-of-comparison-compared',
    sourceFile: 'lib/src/charts/essays/methods_of_comparison_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-shape', 'd3-format'],
    thumbnailBuilder: (_) => const MethodsOfComparisonThumbnail(),
    pageBuilder: (_) => MethodsOfComparisonPage(entry: methodsOfComparison),
  );

  predatorAndPrey = GalleryChartEntry(
    slug: 'predator-and-prey',
    title: 'Predator and prey',
    subtitle: 'Lotka–Volterra lynx/hare oscillations and phase-space orbit.',
    category: GalleryCategory.essays,
    observablePath: '@mbostock/predator-and-prey',
    sourceFile: 'lib/src/charts/essays/predator_and_prey_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-shape'],
    thumbnailBuilder: (_) => const PredatorAndPreyThumbnail(),
    pageBuilder: (_) => PredatorAndPreyPage(entry: predatorAndPrey),
  );

  return [
    packEnclose,
    centerlineLabeling,
    methodsOfComparison,
    predatorAndPrey,
  ];
}
