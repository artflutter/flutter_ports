// Original code, not ported from D3: catalog entries for Hierarchies (14/14).

import 'package:d3_gallery/src/charts/hierarchies/cascaded_treemap_chart.dart';
import 'package:d3_gallery/src/charts/hierarchies/circle_packing_chart.dart';
import 'package:d3_gallery/src/charts/hierarchies/cluster_dendrogram_chart.dart';
import 'package:d3_gallery/src/charts/hierarchies/force_directed_tree_chart.dart';
import 'package:d3_gallery/src/charts/hierarchies/icicle_chart.dart';
import 'package:d3_gallery/src/charts/hierarchies/indented_tree_chart.dart';
import 'package:d3_gallery/src/charts/hierarchies/nested_treemap_chart.dart';
import 'package:d3_gallery/src/charts/hierarchies/radial_dendrogram_chart.dart';
import 'package:d3_gallery/src/charts/hierarchies/radial_tidy_tree_chart.dart';
import 'package:d3_gallery/src/charts/hierarchies/sunburst_chart.dart';
import 'package:d3_gallery/src/charts/hierarchies/tangled_tree_chart.dart';
import 'package:d3_gallery/src/charts/hierarchies/tidy_tree_chart.dart';
import 'package:d3_gallery/src/charts/hierarchies/tree_of_life_chart.dart';
import 'package:d3_gallery/src/charts/treemap_chart.dart';
import 'package:d3_gallery/src/gallery_model.dart';

/// All 14 canonical Observable D3 Gallery **Hierarchies** visualizations.
List<GalleryChartEntry> buildHierarchiesCatalog() {
  late final GalleryChartEntry treemap;
  late final GalleryChartEntry cascadedTreemap;
  late final GalleryChartEntry nestedTreemap;
  late final GalleryChartEntry circlePacking;
  late final GalleryChartEntry indentedTree;
  late final GalleryChartEntry tidyTree;
  late final GalleryChartEntry radialTidyTree;
  late final GalleryChartEntry clusterDendrogram;
  late final GalleryChartEntry radialDendrogram;
  late final GalleryChartEntry sunburst;
  late final GalleryChartEntry icicle;
  late final GalleryChartEntry tangledTree;
  late final GalleryChartEntry treeOfLife;
  late final GalleryChartEntry forceDirectedTree;

  treemap = GalleryChartEntry(
    slug: 'treemap',
    title: 'Treemap',
    subtitle:
        'Nested area-proportional rectangles with switchable tiling layouts.',
    category: GalleryCategory.hierarchies,
    observablePath: '@d3/treemap/2',
    sourceFile: 'lib/src/charts/treemap_chart.dart',
    modules: const ['d3-hierarchy', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const TreemapThumbnail(),
    pageBuilder: (_) => TreemapPage(entry: treemap),
  );

  cascadedTreemap = GalleryChartEntry(
    slug: 'cascaded-treemap',
    title: 'Cascaded treemap',
    subtitle:
        'Depth-cascaded nested treemap tiles with soft elevation shadows.',
    category: GalleryCategory.hierarchies,
    observablePath: '@d3/cascaded-treemap',
    sourceFile: 'lib/src/charts/hierarchies/cascaded_treemap_chart.dart',
    modules: const ['d3-hierarchy', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const CascadedTreemapThumbnail(),
    pageBuilder: (_) => CascadedTreemapPage(entry: cascadedTreemap),
  );

  nestedTreemap = GalleryChartEntry(
    slug: 'nested-treemap',
    title: 'Nested treemap',
    subtitle: 'Multi-level nested treemap with titled headers at every depth.',
    category: GalleryCategory.hierarchies,
    observablePath: '@d3/nested-treemap',
    sourceFile: 'lib/src/charts/hierarchies/nested_treemap_chart.dart',
    modules: const ['d3-hierarchy', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const NestedTreemapThumbnail(),
    pageBuilder: (_) => NestedTreemapPage(entry: nestedTreemap),
  );

  circlePacking = GalleryChartEntry(
    slug: 'pack',
    title: 'Circle packing',
    subtitle: 'Nested enclosure circles sized by weight using d3.pack.',
    category: GalleryCategory.hierarchies,
    observablePath: '@d3/pack/2',
    sourceFile: 'lib/src/charts/hierarchies/circle_packing_chart.dart',
    modules: const ['d3-hierarchy', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const CirclePackingThumbnail(),
    pageBuilder: (_) => CirclePackingPage(entry: circlePacking),
  );

  indentedTree = GalleryChartEntry(
    slug: 'indented-tree',
    title: 'Indented tree',
    subtitle:
        'Collapsible indented file tree with size and descendant columns.',
    category: GalleryCategory.hierarchies,
    observablePath: '@d3/indented-tree',
    sourceFile: 'lib/src/charts/hierarchies/indented_tree_chart.dart',
    modules: const ['d3-hierarchy', 'd3-format'],
    thumbnailBuilder: (_) => const IndentedTreeThumbnail(),
    pageBuilder: (_) => IndentedTreePage(entry: indentedTree),
  );

  tidyTree = GalleryChartEntry(
    slug: 'tree',
    title: 'Tidy tree',
    subtitle: 'Reingold–Tilford horizontal tidy tree with curved Bézier links.',
    category: GalleryCategory.hierarchies,
    observablePath: '@d3/tree/2',
    sourceFile: 'lib/src/charts/hierarchies/tidy_tree_chart.dart',
    modules: const ['d3-hierarchy', 'd3-shape', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const TidyTreeThumbnail(),
    pageBuilder: (_) => TidyTreePage(entry: tidyTree),
  );

  radialTidyTree = GalleryChartEntry(
    slug: 'radial-tree',
    title: 'Radial tidy tree',
    subtitle: 'Polar Reingold–Tilford tidy tree using tree and linkRadial.',
    category: GalleryCategory.hierarchies,
    observablePath: '@d3/radial-tree/2',
    sourceFile: 'lib/src/charts/hierarchies/radial_tidy_tree_chart.dart',
    modules: const ['d3-hierarchy', 'd3-shape', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const RadialTidyTreeThumbnail(),
    pageBuilder: (_) => RadialTidyTreePage(entry: radialTidyTree),
  );

  clusterDendrogram = GalleryChartEntry(
    slug: 'cluster',
    title: 'Cluster dendrogram',
    subtitle: 'Leaf-aligned dendrogram with curved Bézier or stepped links.',
    category: GalleryCategory.hierarchies,
    observablePath: '@d3/cluster/2',
    sourceFile: 'lib/src/charts/hierarchies/cluster_dendrogram_chart.dart',
    modules: const ['d3-hierarchy', 'd3-shape'],
    thumbnailBuilder: (_) => const ClusterDendrogramThumbnail(),
    pageBuilder: (_) => ClusterDendrogramPage(entry: clusterDendrogram),
  );

  radialDendrogram = GalleryChartEntry(
    slug: 'radial-cluster',
    title: 'Radial dendrogram',
    subtitle: 'Circular leaf-aligned dendrogram with rotated perimeter labels.',
    category: GalleryCategory.hierarchies,
    observablePath: '@d3/radial-cluster/2',
    sourceFile: 'lib/src/charts/hierarchies/radial_dendrogram_chart.dart',
    modules: const ['d3-hierarchy', 'd3-shape'],
    thumbnailBuilder: (_) => const RadialDendrogramThumbnail(),
    pageBuilder: (_) => RadialDendrogramPage(entry: radialDendrogram),
  );

  sunburst = GalleryChartEntry(
    slug: 'sunburst',
    title: 'Sunburst',
    subtitle: 'Radial partition rings colored by root branch with trail hover.',
    category: GalleryCategory.hierarchies,
    observablePath: '@d3/sunburst/2',
    sourceFile: 'lib/src/charts/hierarchies/sunburst_chart.dart',
    modules: const ['d3-hierarchy', 'd3-shape', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const SunburstThumbnail(),
    pageBuilder: (_) => SunburstPage(entry: sunburst),
  );

  icicle = GalleryChartEntry(
    slug: 'icicle',
    title: 'Icicle',
    subtitle: 'Horizontal or vertical rectangular partition diagram of Flare.',
    category: GalleryCategory.hierarchies,
    observablePath: '@d3/icicle/2',
    sourceFile: 'lib/src/charts/hierarchies/icicle_chart.dart',
    modules: const ['d3-hierarchy', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const IcicleThumbnail(),
    pageBuilder: (_) => IciclePage(entry: icicle),
  );

  tangledTree = GalleryChartEntry(
    slug: 'tangled-tree-visualization-ii',
    title: 'Tangled tree visualization',
    subtitle:
        'Multi-parent layered DAG with routed orthogonal colored bundles.',
    category: GalleryCategory.hierarchies,
    observablePath: '@nitaku/tangled-tree-visualization-ii',
    sourceFile: 'lib/src/charts/hierarchies/tangled_tree_chart.dart',
    modules: const ['d3-scale-chromatic', 'd3-path'],
    thumbnailBuilder: (_) => const TangledTreeThumbnail(),
    pageBuilder: (_) => TangledTreePage(entry: tangledTree),
  );

  treeOfLife = GalleryChartEntry(
    slug: 'tree-of-life',
    title: 'Phylogenetic tree',
    subtitle: 'Circular Tree of Life with evolutionary branch-length toggle.',
    category: GalleryCategory.hierarchies,
    observablePath: '@d3/tree-of-life',
    sourceFile: 'lib/src/charts/hierarchies/tree_of_life_chart.dart',
    modules: const ['d3-hierarchy', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const TreeOfLifeThumbnail(),
    pageBuilder: (_) => TreeOfLifePage(entry: treeOfLife),
  );

  forceDirectedTree = GalleryChartEntry(
    slug: 'force-directed-tree',
    title: 'Force-directed tree',
    subtitle: 'Physics-simulated hierarchy with draggable nodes and charge.',
    category: GalleryCategory.hierarchies,
    observablePath: '@d3/force-directed-tree',
    sourceFile: 'lib/src/charts/hierarchies/force_directed_tree_chart.dart',
    modules: const ['d3-hierarchy', 'd3-force', 'd3-timer'],
    thumbnailBuilder: (_) => const ForceDirectedTreeThumbnail(),
    pageBuilder: (_) => ForceDirectedTreePage(entry: forceDirectedTree),
  );

  return [
    treemap,
    cascadedTreemap,
    nestedTreemap,
    circlePacking,
    indentedTree,
    tidyTree,
    radialTidyTree,
    clusterDendrogram,
    radialDendrogram,
    sunburst,
    icicle,
    tangledTree,
    treeOfLife,
    forceDirectedTree,
  ];
}
