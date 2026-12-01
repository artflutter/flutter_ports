// Original code, not ported from D3: catalog entries for Networks (11/11).

import 'package:d3_gallery/src/charts/force_graph_chart.dart';
import 'package:d3_gallery/src/charts/networks/arc_diagram_chart.dart';
import 'package:d3_gallery/src/charts/networks/chord_dependency_diagram_chart.dart';
import 'package:d3_gallery/src/charts/networks/chord_diagram_chart.dart';
import 'package:d3_gallery/src/charts/networks/chord_diagram_v2_chart.dart';
import 'package:d3_gallery/src/charts/networks/directed_chord_diagram_chart.dart';
import 'package:d3_gallery/src/charts/networks/disjoint_force_graph_chart.dart';
import 'package:d3_gallery/src/charts/networks/hierarchical_edge_bundling_bichrome_chart.dart';
import 'package:d3_gallery/src/charts/networks/hierarchical_edge_bundling_chart.dart';
import 'package:d3_gallery/src/charts/networks/mobile_patent_suits_chart.dart';
import 'package:d3_gallery/src/charts/networks/sankey_diagram_chart.dart';
import 'package:d3_gallery/src/gallery_model.dart';

/// All 11 canonical Observable D3 Gallery **Networks** visualizations.
List<GalleryChartEntry> buildNetworksCatalog() {
  late final GalleryChartEntry forceGraph;
  late final GalleryChartEntry disjointForceGraph;
  late final GalleryChartEntry mobilePatentSuits;
  late final GalleryChartEntry arcDiagram;
  late final GalleryChartEntry sankeyDiagram;
  late final GalleryChartEntry edgeBundling;
  late final GalleryChartEntry edgeBundlingBichrome;
  late final GalleryChartEntry chordDiagram;
  late final GalleryChartEntry chordDiagramV2;
  late final GalleryChartEntry directedChord;
  late final GalleryChartEntry chordDependency;

  forceGraph = GalleryChartEntry(
    slug: 'force-directed-graph',
    title: 'Force-directed graph',
    subtitle:
        'Interactive physics network with draggable nodes and charge tuning.',
    category: GalleryCategory.networks,
    observablePath: '@d3/force-directed-graph/2',
    sourceFile: 'lib/src/charts/force_graph_chart.dart',
    modules: const ['d3-force', 'd3-timer', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const ForceGraphThumbnail(),
    pageBuilder: (_) => ForceGraphPage(entry: forceGraph),
  );

  disjointForceGraph = GalleryChartEntry(
    slug: 'disjoint-force-directed-graph',
    title: 'Disjoint force-directed graph',
    subtitle: 'Disconnected components stabilized with ForceX and ForceY.',
    category: GalleryCategory.networks,
    observablePath: '@d3/disjoint-force-directed-graph/2',
    sourceFile: 'lib/src/charts/networks/disjoint_force_graph_chart.dart',
    modules: const ['d3-force', 'd3-timer', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const DisjointForceGraphThumbnail(),
    pageBuilder: (_) => DisjointForceGraphPage(entry: disjointForceGraph),
  );

  mobilePatentSuits = GalleryChartEntry(
    slug: 'mobile-patent-suits',
    title: 'Mobile patent suits',
    subtitle: 'Directed curved lawsuit arcs colored by licensing, suit, state.',
    category: GalleryCategory.networks,
    observablePath: '@d3/mobile-patent-suits',
    sourceFile: 'lib/src/charts/networks/mobile_patent_suits_chart.dart',
    modules: const ['d3-force', 'd3-timer', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const MobilePatentSuitsThumbnail(),
    pageBuilder: (_) => MobilePatentSuitsPage(entry: mobilePatentSuits),
  );

  arcDiagram = GalleryChartEntry(
    slug: 'arc-diagram',
    title: 'Arc diagram',
    subtitle:
        'Character co-occurrence arcs sortable by group, name, or degree.',
    category: GalleryCategory.networks,
    observablePath: '@d3/arc-diagram',
    sourceFile: 'lib/src/charts/networks/arc_diagram_chart.dart',
    modules: const ['d3-scale', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const ArcDiagramThumbnail(),
    pageBuilder: (_) => ArcDiagramPage(entry: arcDiagram),
  );

  sankeyDiagram = GalleryChartEntry(
    slug: 'sankey',
    title: 'Sankey diagram',
    subtitle: 'Energy flow diagram with selectable alignment and ribbon color.',
    category: GalleryCategory.networks,
    observablePath: '@d3/sankey/2',
    sourceFile: 'lib/src/charts/networks/sankey_diagram_chart.dart',
    modules: const ['d3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const SankeyDiagramThumbnail(),
    pageBuilder: (_) => SankeyDiagramPage(entry: sankeyDiagram),
  );

  edgeBundling = GalleryChartEntry(
    slug: 'hierarchical-edge-bundling',
    title: 'Hierarchical edge bundling',
    subtitle: 'Radial Flare imports bundled with curveBundle and hover trace.',
    category: GalleryCategory.networks,
    observablePath: '@d3/hierarchical-edge-bundling',
    sourceFile: 'lib/src/charts/networks/hierarchical_edge_bundling_chart.dart',
    modules: const ['d3-hierarchy', 'd3-shape'],
    thumbnailBuilder: (_) => const HierarchicalEdgeBundlingThumbnail(),
    pageBuilder: (_) => HierarchicalEdgeBundlingPage(entry: edgeBundling),
  );

  edgeBundlingBichrome = GalleryChartEntry(
    slug: 'hierarchical-edge-bundling-2',
    title: 'Hierarchical edge bundling (bichrome)',
    subtitle: 'Bichrome blue-to-red directional splines along bundled edges.',
    category: GalleryCategory.networks,
    observablePath: '@d3/hierarchical-edge-bundling/2',
    sourceFile: 'lib/src/charts/networks/hierarchical_edge_bundling_bichrome_chart.dart',
    modules: const ['d3-hierarchy', 'd3-shape', 'd3-interpolate'],
    thumbnailBuilder: (_) => const HierarchicalEdgeBundlingBichromeThumbnail(),
    pageBuilder: (_) =>
        HierarchicalEdgeBundlingBichromePage(entry: edgeBundlingBichrome),
  );

  chordDiagram = GalleryChartEntry(
    slug: 'chord-diagram',
    title: 'Chord diagram',
    subtitle: 'Symmetric brand-switching flows using d3.chord and d3.ribbon.',
    category: GalleryCategory.networks,
    observablePath: '@d3/chord-diagram',
    sourceFile: 'lib/src/charts/networks/chord_diagram_chart.dart',
    modules: const ['d3-chord', 'd3-shape', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const ChordDiagramThumbnail(),
    pageBuilder: (_) => ChordDiagramPage(entry: chordDiagram),
  );

  chordDiagramV2 = GalleryChartEntry(
    slug: 'chord-diagram-2',
    title: 'Chord diagram (radial ticks)',
    subtitle: 'Regional trade flows with formatted perimeter tick marks.',
    category: GalleryCategory.networks,
    observablePath: '@d3/chord-diagram/2',
    sourceFile: 'lib/src/charts/networks/chord_diagram_v2_chart.dart',
    modules: const ['d3-chord', 'd3-shape', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const ChordDiagramV2Thumbnail(),
    pageBuilder: (_) => ChordDiagramV2Page(entry: chordDiagramV2),
  );

  directedChord = GalleryChartEntry(
    slug: 'directed-chord-diagram',
    title: 'Directed chord diagram',
    subtitle: 'Asymmetric creditor→debtor debt flows with d3.ribbonArrow.',
    category: GalleryCategory.networks,
    observablePath: '@d3/directed-chord-diagram/2',
    sourceFile: 'lib/src/charts/networks/directed_chord_diagram_chart.dart',
    modules: const ['d3-chord', 'd3-shape', 'd3-scale-chromatic', 'd3-format'],
    thumbnailBuilder: (_) => const DirectedChordDiagramThumbnail(),
    pageBuilder: (_) => DirectedChordDiagramPage(entry: directedChord),
  );

  chordDependency = GalleryChartEntry(
    slug: 'chord-dependency-diagram',
    title: 'Chord dependency diagram',
    subtitle: 'Directed D3 package dependency matrix with rotated labels.',
    category: GalleryCategory.networks,
    observablePath: '@d3/chord-dependency-diagram/2',
    sourceFile: 'lib/src/charts/networks/chord_dependency_diagram_chart.dart',
    modules: const ['d3-chord', 'd3-shape', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const ChordDependencyDiagramThumbnail(),
    pageBuilder: (_) => ChordDependencyDiagramPage(entry: chordDependency),
  );

  return [
    forceGraph,
    disjointForceGraph,
    mobilePatentSuits,
    arcDiagram,
    sankeyDiagram,
    edgeBundling,
    edgeBundlingBichrome,
    chordDiagram,
    chordDiagramV2,
    directedChord,
    chordDependency,
  ];
}
