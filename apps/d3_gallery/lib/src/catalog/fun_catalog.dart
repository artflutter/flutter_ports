// Original code, not ported from D3: Just for fun category catalog entries.

import 'package:d3_gallery/src/charts/fun/collision_detection_chart.dart';
import 'package:d3_gallery/src/charts/fun/color_schemes_chart.dart';
import 'package:d3_gallery/src/charts/fun/epicyclic_gearing_chart.dart';
import 'package:d3_gallery/src/charts/fun/owls_to_the_max_chart.dart';
import 'package:d3_gallery/src/charts/fun/phases_of_the_moon_chart.dart';
import 'package:d3_gallery/src/charts/fun/polar_clock_chart.dart';
import 'package:d3_gallery/src/charts/fun/psr_b1919_21_chart.dart';
import 'package:d3_gallery/src/charts/fun/spilhaus_shoreline_map_chart.dart';
import 'package:d3_gallery/src/charts/fun/stern_brocot_tree_chart.dart';
import 'package:d3_gallery/src/charts/fun/tadpoles_chart.dart';
import 'package:d3_gallery/src/charts/fun/voronoi_stippling_chart.dart';
import 'package:d3_gallery/src/charts/fun/watercolor_chart.dart';
import 'package:d3_gallery/src/charts/fun/word_cloud_chart.dart';
import 'package:d3_gallery/src/charts/voronoi_chart.dart';
import 'package:d3_gallery/src/gallery_model.dart';

/// Builds all 13 canonical Just for fun category entries from the Observable D3
/// Gallery plus the bonus Voronoi diagram example.
List<GalleryChartEntry> buildFunCatalog() {
  late final GalleryChartEntry collisionDetection;
  late final GalleryChartEntry polarClock;
  late final GalleryChartEntry sternBrocotTree;
  late final GalleryChartEntry voronoiStippling;
  late final GalleryChartEntry watercolor;
  late final GalleryChartEntry psrB191921;
  late final GalleryChartEntry epicyclicGearing;
  late final GalleryChartEntry owlsToTheMax;
  late final GalleryChartEntry tadpoles;
  late final GalleryChartEntry wordCloud;
  late final GalleryChartEntry spilhausShorelineMap;
  late final GalleryChartEntry phasesOfTheMoon;
  late final GalleryChartEntry colorSchemes;
  late final GalleryChartEntry voronoi;

  collisionDetection = GalleryChartEntry(
    slug: 'collision-detection',
    title: 'Collision detection',
    subtitle: 'Force-simulated circle packing with live pointer repulsion.',
    category: GalleryCategory.fun,
    observablePath: '@d3/collision-detection/2',
    sourceFile: 'lib/src/charts/fun/collision_detection_chart.dart',
    modules: const ['d3-force', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const CollisionDetectionThumbnail(),
    pageBuilder: (_) => CollisionDetectionPage(entry: collisionDetection),
  );

  polarClock = GalleryChartEntry(
    slug: 'polar-clock',
    title: 'Polar clock',
    subtitle: 'Six concentric rainbow arcs ticking from months to seconds.',
    category: GalleryCategory.fun,
    observablePath: '@mbostock/polar-clock',
    sourceFile: 'lib/src/charts/fun/polar_clock_chart.dart',
    modules: const ['d3-shape', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const PolarClockThumbnail(),
    pageBuilder: (_) => PolarClockPage(entry: polarClock),
  );

  sternBrocotTree = GalleryChartEntry(
    slug: 'stern-brocot-tree',
    title: 'Stern–Brocot tree',
    subtitle: 'Binary mediant tree generating every positive rational number.',
    category: GalleryCategory.fun,
    observablePath: '@mbostock/stern-brocot-tree',
    sourceFile: 'lib/src/charts/fun/stern_brocot_tree_chart.dart',
    modules: const ['d3-hierarchy', 'd3-shape'],
    thumbnailBuilder: (_) => const SternBrocotTreeThumbnail(),
    pageBuilder: (_) => SternBrocotTreePage(entry: sternBrocotTree),
  );

  voronoiStippling = GalleryChartEntry(
    slug: 'voronoi-stippling',
    title: 'Voronoi stippling',
    subtitle: 'Weighted Lloyd’s relaxation stippling via Delaunay centroids.',
    category: GalleryCategory.fun,
    observablePath: '@mbostock/voronoi-stippling',
    sourceFile: 'lib/src/charts/fun/voronoi_stippling_chart.dart',
    modules: const ['d3-delaunay'],
    thumbnailBuilder: (_) => const VoronoiStipplingThumbnail(),
    pageBuilder: (_) => VoronoiStipplingPage(entry: voronoiStippling),
  );

  watercolor = GalleryChartEntry(
    slug: 'watercolor',
    title: 'Watercolor',
    subtitle: 'Organic multi-pass pigment washes with deformed polygon edges.',
    category: GalleryCategory.fun,
    observablePath: '@veltman/watercolor',
    sourceFile: 'lib/src/charts/fun/watercolor_chart.dart',
    modules: const ['d3-color', 'd3-random'],
    thumbnailBuilder: (_) => const WatercolorThumbnail(),
    pageBuilder: (_) => WatercolorPage(entry: watercolor),
  );

  psrB191921 = GalleryChartEntry(
    slug: 'psr-b1919-21',
    title: 'PSR B1919+21',
    subtitle: 'Iconic stacked radio-pulse ridgelines of pulsar CP 1919.',
    category: GalleryCategory.fun,
    observablePath: '@d3/psr-b1919-21',
    sourceFile: 'lib/src/charts/fun/psr_b1919_21_chart.dart',
    modules: const ['d3-shape', 'd3-scale'],
    thumbnailBuilder: (_) => const PsrB191921Thumbnail(),
    pageBuilder: (_) => PsrB191921Page(entry: psrB191921),
  );

  epicyclicGearing = GalleryChartEntry(
    slug: 'epicyclic-gearing',
    title: 'Epicyclic gearing',
    subtitle: 'Meshed involute planetary gear train with switchable frame.',
    category: GalleryCategory.fun,
    observablePath: '@d3/epicyclic-gearing',
    sourceFile: 'lib/src/charts/fun/epicyclic_gearing_chart.dart',
    modules: const ['d3-shape'],
    thumbnailBuilder: (_) => const EpicyclicGearingThumbnail(),
    pageBuilder: (_) => EpicyclicGearingPage(entry: epicyclicGearing),
  );

  owlsToTheMax = GalleryChartEntry(
    slug: 'owls-to-the-max',
    title: 'Owls to the max',
    subtitle:
        'Interactive quadtree circle splitting revealing an owl portrait.',
    category: GalleryCategory.fun,
    observablePath: '@mbostock/owls-to-the-max',
    sourceFile: 'lib/src/charts/fun/owls_to_the_max_chart.dart',
    modules: const ['d3-ease', 'd3-color'],
    thumbnailBuilder: (_) => const OwlsToTheMaxThumbnail(),
    pageBuilder: (_) => OwlsToTheMaxPage(entry: owlsToTheMax),
  );

  tadpoles = GalleryChartEntry(
    slug: 'tadpoles',
    title: 'Tadpoles',
    subtitle: 'Sinuous undulating tadpoles swimming across a toroidal canvas.',
    category: GalleryCategory.fun,
    observablePath: '@mbostock/tadpoles',
    sourceFile: 'lib/src/charts/fun/tadpoles_chart.dart',
    modules: const ['d3-shape'],
    thumbnailBuilder: (_) => const TadpolesThumbnail(),
    pageBuilder: (_) => TadpolesPage(entry: tadpoles),
  );

  wordCloud = GalleryChartEntry(
    slug: 'word-cloud',
    title: 'Word cloud',
    subtitle: 'Archimedean spiral collision-free word cloud layout.',
    category: GalleryCategory.fun,
    observablePath: '@d3/word-cloud',
    sourceFile: 'lib/src/charts/fun/word_cloud_chart.dart',
    modules: const ['d3-scale', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const WordCloudThumbnail(),
    pageBuilder: (_) => WordCloudPage(entry: wordCloud),
  );

  spilhausShorelineMap = GalleryChartEntry(
    slug: 'spilhaus-shoreline-map',
    title: 'Spilhaus shoreline map',
    subtitle: 'Ocean-centric projection unifying Earth’s oceans with contours.',
    category: GalleryCategory.fun,
    observablePath: '@d3/spilhaus-shoreline-map',
    sourceFile: 'lib/src/charts/fun/spilhaus_shoreline_map_chart.dart',
    modules: const ['d3-geo', 'd3-contour', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const SpilhausShorelineMapThumbnail(),
    pageBuilder: (_) => SpilhausShorelineMapPage(entry: spilhausShorelineMap),
  );

  phasesOfTheMoon = GalleryChartEntry(
    slug: 'phases-of-the-moon',
    title: 'Phases of the moon',
    subtitle: 'Full-year 12×31 astronomical lunar phase calendar.',
    category: GalleryCategory.fun,
    observablePath: '@mbostock/phases-of-the-moon',
    sourceFile: 'lib/src/charts/fun/phases_of_the_moon_chart.dart',
    modules: const ['d3-time', 'd3-scale'],
    thumbnailBuilder: (_) => const PhasesOfTheMoonThumbnail(),
    pageBuilder: (_) => PhasesOfTheMoonPage(entry: phasesOfTheMoon),
  );

  colorSchemes = GalleryChartEntry(
    slug: 'color-schemes',
    title: 'Color schemes',
    subtitle: 'Interactive showcase of all 49 D3 chromatic palettes and ramps.',
    category: GalleryCategory.fun,
    observablePath: '@d3/color-schemes',
    sourceFile: 'lib/src/charts/fun/color_schemes_chart.dart',
    modules: const ['d3-scale-chromatic', 'd3-color'],
    thumbnailBuilder: (_) => const ColorSchemesThumbnail(),
    pageBuilder: (_) => ColorSchemesPage(entry: colorSchemes),
  );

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

  return [
    collisionDetection,
    polarClock,
    sternBrocotTree,
    voronoiStippling,
    watercolor,
    psrB191921,
    epicyclicGearing,
    owlsToTheMax,
    tadpoles,
    wordCloud,
    spilhausShorelineMap,
    phasesOfTheMoon,
    colorSchemes,
    voronoi,
  ];
}
