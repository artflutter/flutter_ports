// Original code, not ported from D3: Maps category catalog entries.

import 'package:d3_gallery/src/charts/maps/antimeridian_cutting_chart.dart';
import 'package:d3_gallery/src/charts/maps/bivariate_choropleth_chart.dart';
import 'package:d3_gallery/src/charts/maps/choropleth_chart.dart';
import 'package:d3_gallery/src/charts/maps/clipped_map_tiles_chart.dart';
import 'package:d3_gallery/src/charts/maps/geotiff_contours_chart.dart';
import 'package:d3_gallery/src/charts/maps/non_contiguous_cartogram_chart.dart';
import 'package:d3_gallery/src/charts/maps/projection_comparison_chart.dart';
import 'package:d3_gallery/src/charts/maps/projection_transitions_chart.dart';
import 'package:d3_gallery/src/charts/maps/raster_tiles_chart.dart';
import 'package:d3_gallery/src/charts/maps/raster_vector_chart.dart';
import 'package:d3_gallery/src/charts/maps/solar_path_chart.dart';
import 'package:d3_gallery/src/charts/maps/solar_terminator_chart.dart';
import 'package:d3_gallery/src/charts/maps/star_map_chart.dart';
import 'package:d3_gallery/src/charts/maps/state_choropleth_chart.dart';
import 'package:d3_gallery/src/charts/maps/tissots_indicatrix_chart.dart';
import 'package:d3_gallery/src/charts/maps/us_airports_voronoi_chart.dart';
import 'package:d3_gallery/src/charts/maps/vector_field_chart.dart';
import 'package:d3_gallery/src/charts/maps/vector_tiles_chart.dart';
import 'package:d3_gallery/src/charts/maps/web_mercator_tiles_chart.dart';
import 'package:d3_gallery/src/charts/maps/world_airports_voronoi_chart.dart';
import 'package:d3_gallery/src/charts/maps/world_choropleth_chart.dart';
import 'package:d3_gallery/src/charts/world_map_chart.dart';
import 'package:d3_gallery/src/gallery_model.dart';

/// Builds all 22 Maps category entries from the canonical Observable D3
/// Gallery (`https://observablehq.com/@d3/gallery`).
List<GalleryChartEntry> buildMapsCatalog() {
  late final GalleryChartEntry choropleth;
  late final GalleryChartEntry bivariateChoropleth;
  late final GalleryChartEntry stateChoropleth;
  late final GalleryChartEntry worldChoropleth;
  late final GalleryChartEntry worldMap;
  late final GalleryChartEntry projectionTransitions;
  late final GalleryChartEntry projectionComparison;
  late final GalleryChartEntry antimeridianCutting;
  late final GalleryChartEntry tissotsIndicatrix;
  late final GalleryChartEntry webMercatorTiles;
  late final GalleryChartEntry rasterTiles;
  late final GalleryChartEntry vectorTiles;
  late final GalleryChartEntry clippedMapTiles;
  late final GalleryChartEntry rasterVector;
  late final GalleryChartEntry vectorField;
  late final GalleryChartEntry geoTiffContours;
  late final GalleryChartEntry usAirportsVoronoi;
  late final GalleryChartEntry worldAirportsVoronoi;
  late final GalleryChartEntry solarTerminator;
  late final GalleryChartEntry solarPath;
  late final GalleryChartEntry starMap;
  late final GalleryChartEntry nonContiguousCartogram;

  choropleth = GalleryChartEntry(
    slug: 'choropleth',
    title: 'Choropleth',
    subtitle: 'US county unemployment rates projected with Albers USA.',
    category: GalleryCategory.maps,
    observablePath: '@d3/choropleth/2',
    sourceFile: 'lib/src/charts/maps/choropleth_chart.dart',
    modules: const ['d3-geo', 'd3-scale', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const ChoroplethThumbnail(),
    pageBuilder: (_) => ChoroplethPage(entry: choropleth),
  );

  bivariateChoropleth = GalleryChartEntry(
    slug: 'bivariate-choropleth',
    title: 'Bivariate choropleth',
    subtitle: '3×3 dual-metric choropleth with rotated diamond matrix legend.',
    category: GalleryCategory.maps,
    observablePath: '@d3/bivariate-choropleth',
    sourceFile: 'lib/src/charts/maps/bivariate_choropleth_chart.dart',
    modules: const ['d3-geo', 'd3-scale'],
    thumbnailBuilder: (_) => const BivariateChoroplethThumbnail(),
    pageBuilder: (_) => BivariateChoroplethPage(entry: bivariateChoropleth),
  );

  stateChoropleth = GalleryChartEntry(
    slug: 'state-choropleth',
    title: 'State choropleth',
    subtitle: 'US state indicators with quantized and continuous color scales.',
    category: GalleryCategory.maps,
    observablePath: '@d3/us-state-choropleth/2',
    sourceFile: 'lib/src/charts/maps/state_choropleth_chart.dart',
    modules: const ['d3-geo', 'd3-scale', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const StateChoroplethThumbnail(),
    pageBuilder: (_) => StateChoroplethPage(entry: stateChoropleth),
  );

  worldChoropleth = GalleryChartEntry(
    slug: 'world-choropleth',
    title: 'World choropleth',
    subtitle: 'Global healthy life expectancy mapped on Equal Earth.',
    category: GalleryCategory.maps,
    observablePath: '@d3/world-choropleth/2',
    sourceFile: 'lib/src/charts/maps/world_choropleth_chart.dart',
    modules: const ['d3-geo', 'd3-scale', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const WorldChoroplethThumbnail(),
    pageBuilder: (_) => WorldChoroplethPage(entry: worldChoropleth),
  );

  worldMap = GalleryChartEntry(
    slug: 'world-map',
    title: 'World map',
    subtitle:
        'Interactive spherical projections with rotatable orthographic globe.',
    category: GalleryCategory.maps,
    observablePath: '@d3/world-map',
    sourceFile: 'lib/src/charts/world_map_chart.dart',
    modules: const ['d3-geo', 'd3-path'],
    thumbnailBuilder: (_) => const WorldMapThumbnail(),
    pageBuilder: (_) => WorldMapPage(entry: worldMap),
  );

  projectionTransitions = GalleryChartEntry(
    slug: 'projection-transitions',
    title: 'Projection transitions',
    subtitle: 'Smooth animated morphing between classic spherical projections.',
    category: GalleryCategory.maps,
    observablePath: '@d3/projection-transitions',
    sourceFile: 'lib/src/charts/maps/projection_transitions_chart.dart',
    modules: const ['d3-geo', 'd3-ease'],
    thumbnailBuilder: (_) => const ProjectionTransitionsThumbnail(),
    pageBuilder: (_) => ProjectionTransitionsPage(entry: projectionTransitions),
  );

  projectionComparison = GalleryChartEntry(
    slug: 'projection-comparison',
    title: 'Projection comparison',
    subtitle: 'Visual overlay and split comparison of two map projections.',
    category: GalleryCategory.maps,
    observablePath: '@d3/projection-comparison',
    sourceFile: 'lib/src/charts/maps/projection_comparison_chart.dart',
    modules: const ['d3-geo'],
    thumbnailBuilder: (_) => const ProjectionComparisonThumbnail(),
    pageBuilder: (_) => ProjectionComparisonPage(entry: projectionComparison),
  );

  antimeridianCutting = GalleryChartEntry(
    slug: 'antimeridian-cutting',
    title: 'Antimeridian cutting',
    subtitle: 'Adaptive spherical cutting across the ±180° meridian seam.',
    category: GalleryCategory.maps,
    observablePath: '@d3/antimeridian-cutting',
    sourceFile: 'lib/src/charts/maps/antimeridian_cutting_chart.dart',
    modules: const ['d3-geo'],
    thumbnailBuilder: (_) => const AntimeridianCuttingThumbnail(),
    pageBuilder: (_) => AntimeridianCuttingPage(entry: antimeridianCutting),
  );

  tissotsIndicatrix = GalleryChartEntry(
    slug: 'tissots-indicatrix',
    title: 'Tissot’s indicatrix',
    subtitle: 'Geodesic circles exposing area and angular map distortion.',
    category: GalleryCategory.maps,
    observablePath: '@d3/tissots-indicatrix',
    sourceFile: 'lib/src/charts/maps/tissots_indicatrix_chart.dart',
    modules: const ['d3-geo'],
    thumbnailBuilder: (_) => const TissotsIndicatrixThumbnail(),
    pageBuilder: (_) => TissotsIndicatrixPage(entry: tissotsIndicatrix),
  );

  webMercatorTiles = GalleryChartEntry(
    slug: 'web-mercator-tiles',
    title: 'Web Mercator tiles',
    subtitle: 'Slippy-map (z, x, y) tile coordinates over projected geography.',
    category: GalleryCategory.maps,
    observablePath: '@d3/web-mercator-tiles',
    sourceFile: 'lib/src/charts/maps/web_mercator_tiles_chart.dart',
    modules: const ['d3-geo'],
    thumbnailBuilder: (_) => const WebMercatorTilesThumbnail(),
    pageBuilder: (_) => WebMercatorTilesPage(entry: webMercatorTiles),
  );

  rasterTiles = GalleryChartEntry(
    slug: 'raster-tiles',
    title: 'Raster tiles',
    subtitle: 'Shaded-relief and bathymetric Web Mercator terrain tiles.',
    category: GalleryCategory.maps,
    observablePath: '@d3/raster-tiles',
    sourceFile: 'lib/src/charts/maps/raster_tiles_chart.dart',
    modules: const ['d3-geo', 'd3-zoom', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const RasterTilesThumbnail(),
    pageBuilder: (_) => RasterTilesPage(entry: rasterTiles),
  );

  vectorTiles = GalleryChartEntry(
    slug: 'vector-tiles',
    title: 'Vector tiles',
    subtitle: 'Layered vector map tiles with toggleable roads and cities.',
    category: GalleryCategory.maps,
    observablePath: '@d3/vector-tiles',
    sourceFile: 'lib/src/charts/maps/vector_tiles_chart.dart',
    modules: const ['d3-geo', 'd3-zoom'],
    thumbnailBuilder: (_) => const VectorTilesThumbnail(),
    pageBuilder: (_) => VectorTilesPage(entry: vectorTiles),
  );

  clippedMapTiles = GalleryChartEntry(
    slug: 'clipped-map-tiles',
    title: 'Clipped map tiles',
    subtitle: 'Topographic tiles masked cleanly to continental land polygons.',
    category: GalleryCategory.maps,
    observablePath: '@d3/clipped-map-tiles',
    sourceFile: 'lib/src/charts/maps/clipped_map_tiles_chart.dart',
    modules: const ['d3-geo', 'd3-zoom'],
    thumbnailBuilder: (_) => const ClippedMapTilesThumbnail(),
    pageBuilder: (_) => ClippedMapTilesPage(entry: clippedMapTiles),
  );

  rasterVector = GalleryChartEntry(
    slug: 'raster-vector',
    title: 'Raster & vector',
    subtitle: 'Shaded-relief raster terrain paired with crisp vector overlays.',
    category: GalleryCategory.maps,
    observablePath: '@d3/raster-vector',
    sourceFile: 'lib/src/charts/maps/raster_vector_chart.dart',
    modules: const ['d3-geo', 'd3-zoom'],
    thumbnailBuilder: (_) => const RasterVectorThumbnail(),
    pageBuilder: (_) => RasterVectorPage(entry: rasterVector),
  );

  vectorField = GalleryChartEntry(
    slug: 'vector-field',
    title: 'Vector field',
    subtitle: 'Global atmospheric wind arrows colored by velocity.',
    category: GalleryCategory.maps,
    observablePath: '@d3/vector-field',
    sourceFile: 'lib/src/charts/maps/vector_field_chart.dart',
    modules: const ['d3-geo', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const VectorFieldThumbnail(),
    pageBuilder: (_) => VectorFieldPage(entry: vectorField),
  );

  geoTiffContours = GalleryChartEntry(
    slug: 'geotiff-contours',
    title: 'GeoTIFF contours',
    subtitle:
        'Marching-squares global temperature isolines projected on earth.',
    category: GalleryCategory.maps,
    observablePath: '@d3/geotiff-contours-ii',
    sourceFile: 'lib/src/charts/maps/geotiff_contours_chart.dart',
    modules: const ['d3-contour', 'd3-geo', 'd3-scale-chromatic'],
    thumbnailBuilder: (_) => const GeoTiffContoursThumbnail(),
    pageBuilder: (_) => GeoTiffContoursPage(entry: geoTiffContours),
  );

  usAirportsVoronoi = GalleryChartEntry(
    slug: 'us-airports-voronoi',
    title: 'U.S. airports voronoi',
    subtitle: 'Voronoi service regions of major US airports on Albers USA.',
    category: GalleryCategory.maps,
    observablePath: '@d3/us-airports-voronoi',
    sourceFile: 'lib/src/charts/maps/us_airports_voronoi_chart.dart',
    modules: const ['d3-geo', 'd3-delaunay', 'd3-polygon'],
    thumbnailBuilder: (_) => const UsAirportsVoronoiThumbnail(),
    pageBuilder: (_) => UsAirportsVoronoiPage(entry: usAirportsVoronoi),
  );

  worldAirportsVoronoi = GalleryChartEntry(
    slug: 'world-airports-voronoi',
    title: 'World airports voronoi',
    subtitle: 'Global hub Voronoi cells with great-circle flight arcs.',
    category: GalleryCategory.maps,
    observablePath: '@d3/world-airports-voronoi',
    sourceFile: 'lib/src/charts/maps/world_airports_voronoi_chart.dart',
    modules: const ['d3-geo', 'd3-delaunay'],
    thumbnailBuilder: (_) => const WorldAirportsVoronoiThumbnail(),
    pageBuilder: (_) => WorldAirportsVoronoiPage(entry: worldAirportsVoronoi),
  );

  solarTerminator = GalleryChartEntry(
    slug: 'solar-terminator',
    title: 'Solar terminator',
    subtitle: 'Day and night hemisphere with twilight bands for any UTC time.',
    category: GalleryCategory.maps,
    observablePath: '@d3/solar-terminator',
    sourceFile: 'lib/src/charts/maps/solar_terminator_chart.dart',
    modules: const ['d3-geo'],
    thumbnailBuilder: (_) => const SolarTerminatorThumbnail(),
    pageBuilder: (_) => SolarTerminatorPage(entry: solarTerminator),
  );

  solarPath = GalleryChartEntry(
    slug: 'solar-path',
    title: 'Solar path',
    subtitle:
        'Polar stereographic sky dome with solstices and solar analemmas.',
    category: GalleryCategory.maps,
    observablePath: '@d3/solar-path',
    sourceFile: 'lib/src/charts/maps/solar_path_chart.dart',
    modules: const ['d3-geo'],
    thumbnailBuilder: (_) => const SolarPathThumbnail(),
    pageBuilder: (_) => SolarPathPage(entry: solarPath),
  );

  starMap = GalleryChartEntry(
    slug: 'star-map',
    title: 'Star map',
    subtitle:
        'Stereographic celestial hemisphere with spectral star magnitudes.',
    category: GalleryCategory.maps,
    observablePath: '@d3/star-map',
    sourceFile: 'lib/src/charts/maps/star_map_chart.dart',
    modules: const ['d3-geo', 'd3-scale'],
    thumbnailBuilder: (_) => const StarMapThumbnail(),
    pageBuilder: (_) => StarMapPage(entry: starMap),
  );

  nonContiguousCartogram = GalleryChartEntry(
    slug: 'non-contiguous-cartogram',
    title: 'Non-contiguous cartogram',
    subtitle: 'US states scaled around centroids by population or GDP.',
    category: GalleryCategory.maps,
    observablePath: '@d3/non-contiguous-cartogram',
    sourceFile: 'lib/src/charts/maps/non_contiguous_cartogram_chart.dart',
    modules: const ['d3-geo', 'd3-ease', 'd3-scale'],
    thumbnailBuilder: (_) => const NonContiguousCartogramThumbnail(),
    pageBuilder: (_) =>
        NonContiguousCartogramPage(entry: nonContiguousCartogram),
  );

  return [
    choropleth,
    bivariateChoropleth,
    stateChoropleth,
    worldChoropleth,
    worldMap,
    projectionTransitions,
    projectionComparison,
    antimeridianCutting,
    tissotsIndicatrix,
    webMercatorTiles,
    rasterTiles,
    vectorTiles,
    clippedMapTiles,
    rasterVector,
    vectorField,
    geoTiffContours,
    usAirportsVoronoi,
    worldAirportsVoronoi,
    solarTerminator,
    solarPath,
    starMap,
    nonContiguousCartogram,
  ];
}
