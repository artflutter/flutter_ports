// Original code, not ported from D3: catalog entries for Annotation (8/8).

import 'package:d3_gallery/src/charts/annotation/color_legend_chart.dart';
import 'package:d3_gallery/src/charts/annotation/directly_labelling_lines_chart.dart';
import 'package:d3_gallery/src/charts/annotation/graticule_labels_chart.dart';
import 'package:d3_gallery/src/charts/annotation/line_with_tooltip_chart.dart';
import 'package:d3_gallery/src/charts/annotation/occlusion_chart.dart';
import 'package:d3_gallery/src/charts/annotation/styled_axes_chart.dart';
import 'package:d3_gallery/src/charts/annotation/voronoi_labels_chart.dart';
import 'package:d3_gallery/src/charts/inline_labels_chart.dart';
import 'package:d3_gallery/src/gallery_model.dart';

/// All 8 canonical Observable D3 Gallery **Annotation** visualizations.
List<GalleryChartEntry> buildAnnotationCatalog() {
  late final GalleryChartEntry inlineLabels;
  late final GalleryChartEntry directlyLabellingLines;
  late final GalleryChartEntry lineWithTooltip;
  late final GalleryChartEntry voronoiLabels;
  late final GalleryChartEntry occlusion;
  late final GalleryChartEntry graticuleLabels;
  late final GalleryChartEntry styledAxes;
  late final GalleryChartEntry colorLegend;

  inlineLabels = GalleryChartEntry(
    slug: 'inline-labels',
    title: 'Inline labels',
    subtitle:
        'Multi-series line chart with direct inline value pills and tags.',
    category: GalleryCategory.annotation,
    observablePath: '@d3/inline-labels/2',
    sourceFile: 'lib/src/charts/inline_labels_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-format'],
    thumbnailBuilder: (_) => const InlineLabelsThumbnail(),
    pageBuilder: (_) => InlineLabelsPage(entry: inlineLabels),
  );

  directlyLabellingLines = GalleryChartEntry(
    slug: 'directly-labelling-lines',
    title: 'Directly labelling lines',
    subtitle: 'Collision-relaxed end-of-line labels vs naive overlapping tags.',
    category: GalleryCategory.annotation,
    observablePath: '@harrystevens/directly-labelling-lines',
    sourceFile: 'lib/src/charts/annotation/directly_labelling_lines_chart.dart',
    modules: const ['d3-shape', 'd3-scale', 'd3-axis', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const DirectlyLabellingLinesThumbnail(),
    pageBuilder: (_) =>
        DirectlyLabellingLinesPage(entry: directlyLabellingLines),
  );

  lineWithTooltip = GalleryChartEntry(
    slug: 'line-with-tooltip',
    title: 'Line chart with tooltip',
    subtitle: 'Canvas speech-bubble callout anchored at bisected pointer data.',
    category: GalleryCategory.annotation,
    observablePath: '@d3/line-with-tooltip/2',
    sourceFile: 'lib/src/charts/annotation/line_with_tooltip_chart.dart',
    modules: const [
      'd3-shape',
      'd3-scale',
      'd3-axis',
      'd3-array',
      'd3-format',
      'd3-time-format',
    ],
    thumbnailBuilder: (_) => const LineWithTooltipThumbnail(),
    pageBuilder: (_) => LineWithTooltipPage(entry: lineWithTooltip),
  );

  voronoiLabels = GalleryChartEntry(
    slug: 'voronoi-labels',
    title: 'Voronoi labels',
    subtitle: 'Automatic label orientation toward clipped Voronoi centroids.',
    category: GalleryCategory.annotation,
    observablePath: '@d3/voronoi-labels',
    sourceFile: 'lib/src/charts/annotation/voronoi_labels_chart.dart',
    modules: const ['d3-delaunay', 'd3-polygon', 'd3-random'],
    thumbnailBuilder: (_) => const VoronoiLabelsThumbnail(),
    pageBuilder: (_) => VoronoiLabelsPage(entry: voronoiLabels),
  );

  occlusion = GalleryChartEntry(
    slug: 'occlusion',
    title: 'Occlusion',
    subtitle: 'Priority-ordered bounding-box occlusion for dense city labels.',
    category: GalleryCategory.annotation,
    observablePath: '@fil/occlusion',
    sourceFile: 'lib/src/charts/annotation/occlusion_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-format'],
    thumbnailBuilder: (_) => const OcclusionThumbnail(),
    pageBuilder: (_) => OcclusionPage(entry: occlusion),
  );

  graticuleLabels = GalleryChartEntry(
    slug: 'graticule-labels-stereographic',
    title: 'Graticule labels',
    subtitle: 'Stereographic meridian & parallel degree labels with rotation.',
    category: GalleryCategory.annotation,
    observablePath: '@d3/graticule-labels-stereographic',
    sourceFile: 'lib/src/charts/annotation/graticule_labels_chart.dart',
    modules: const ['d3-geo', 'd3-path'],
    thumbnailBuilder: (_) => const GraticuleLabelsThumbnail(),
    pageBuilder: (_) => GraticuleLabelsPage(entry: graticuleLabels),
  );

  styledAxes = GalleryChartEntry(
    slug: 'styled-axes',
    title: 'Styled axes',
    subtitle: 'Editorial NYT, minimal, and technical custom axis presets.',
    category: GalleryCategory.annotation,
    observablePath: '@d3/styled-axes',
    sourceFile: 'lib/src/charts/annotation/styled_axes_chart.dart',
    modules: const ['d3-axis', 'd3-scale', 'd3-shape', 'd3-format'],
    thumbnailBuilder: (_) => const StyledAxesThumbnail(),
    pageBuilder: (_) => StyledAxesPage(entry: styledAxes),
  );

  colorLegend = GalleryChartEntry(
    slug: 'color-legend',
    title: 'Color legend',
    subtitle:
        'Continuous, diverging, quantize, threshold, and ordinal legends.',
    category: GalleryCategory.annotation,
    observablePath: '@d3/color-legend',
    sourceFile: 'lib/src/charts/annotation/color_legend_chart.dart',
    modules: const ['d3-scale', 'd3-axis', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const ColorLegendThumbnail(),
    pageBuilder: (_) => ColorLegendPage(entry: colorLegend),
  );

  return [
    inlineLabels,
    directlyLabellingLines,
    lineWithTooltip,
    voronoiLabels,
    occlusion,
    graticuleLabels,
    styledAxes,
    colorLegend,
  ];
}
