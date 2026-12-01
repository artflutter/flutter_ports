// Original code, not ported from D3: Voronoi labels (@d3/voronoi-labels).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_delaunay_port/flutter_d3_delaunay_port.dart';
import 'package:flutter_d3_polygon_port/flutter_d3_polygon_port.dart';
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _LabeledSite(
  final String label,
  final double ux,
  final double uy,
  final int group,
);

const List<String> _starNames = [
  'Sirius',
  'Canopus',
  'Arcturus',
  'Vega',
  'Capella',
  'Rigel',
  'Procyon',
  'Achernar',
  'Betelgeuse',
  'Hadar',
  'Altair',
  'Aldebaran',
  'Antares',
  'Spica',
  'Pollux',
  'Fomalhaut',
  'Deneb',
  'Mimosa',
  'Regulus',
  'Adhara',
  'Castor',
  'Shaula',
  'Bellatrix',
  'Elnath',
  'Miaplacidus',
  'Alnilam',
  'Alnair',
  'Alioth',
  'Mirfak',
  'Dubhe',
  'Wezen',
  'Sargas',
  'Kaus',
  'Avior',
  'Alkaid',
  'Menkalinan',
];

List<_LabeledSite> _buildSites() {
  final rng = randomLcg(0.7731);
  final normalX = randomNormal.source(rng)(0.5, 0.2);
  final normalY = randomNormal.source(rng)(0.5, 0.2);
  final sites = <_LabeledSite>[];
  for (var i = 0; i < _starNames.length; i++) {
    final ux = normalX().clamp(0.08, 0.92);
    final uy = normalY().clamp(0.10, 0.90);
    sites.add(_LabeledSite(_starNames[i], ux, uy, i % 5));
  }
  return sites;
}

final List<_LabeledSite> _sites = _buildSites();

enum _LabelFilter(final String label) {
  all('All labels'),
  spacious('Large cells only'),
}

/// Live miniature thumbnail for the Voronoi labels gallery card.
class const VoronoiLabelsThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [VoronoiLabelsThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _VoronoiLabelsPainter(
        sites: _sites.sublist(0, 18),
        showMesh: true,
        showVectors: true,
        filter: _LabelFilter.all,
        hoveredIndex: null,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Interactive Voronoi-oriented scatterplot labels (`@d3/voronoi-labels`).
class const VoronoiLabelsPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [VoronoiLabelsPage].
  this;

  @override
  State<VoronoiLabelsPage> createState() => _VoronoiLabelsPageState();
}

class _VoronoiLabelsPageState() extends State<VoronoiLabelsPage> {
  bool _showMesh = true;
  bool _showVectors = true;
  _LabelFilter _filter = _LabelFilter.all;
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);

  @override
  void dispose() {
    _hoveredIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilterChip(
            label: const Text('Voronoi mesh'),
            selected: _showMesh,
            onSelected: (v) => setState(() => _showMesh = v),
          ),
          FilterChip(
            label: const Text('Centroid vectors'),
            selected: _showVectors,
            onSelected: (v) => setState(() => _showVectors = v),
          ),
          const SizedBox(width: 6),
          for (final f in _LabelFilter.values)
            ChoiceChip(
              label: Text(f.label),
              selected: _filter == f,
              onSelected: (_) => setState(() => _filter = f),
            ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredIndex,
        builder: (context, idx, _) {
          if (idx == null) {
            return Text(
              'Each point label automatically orients toward the area-weighted '
              'centroid of its clipped Voronoi cell so it points into open '
              'space. Hover any cell to inspect its vector.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final s = _sites[idx];
          return Text(
            'Cell #$idx · ${s.label} · Oriented along site → polygonCentroid '
            'direction.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          const pad = 28.0;
          final w = math.max<double>(20, size.width - pad * 2);
          final h = math.max<double>(20, size.height - pad * 2);
          final pts = [
            for (final s in _sites) (pad + s.ux * w, pad + s.uy * h),
          ];
          final delaunay = Delaunay.from(pts);

          void locate(Offset pos) {
            final i = delaunay.find(pos.dx, pos.dy);
            _hoveredIndex.value = i >= 0 ? i : null;
          }

          return MouseRegion(
            onHover: (e) => locate(e.localPosition),
            onExit: (_) => _hoveredIndex.value = null,
            child: GestureDetector(
              onTapDown: (d) => locate(d.localPosition),
              onPanUpdate: (d) => locate(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _VoronoiLabelsPainter(
                  sites: _sites,
                  showMesh: _showMesh,
                  showVectors: _showVectors,
                  filter: _filter,
                  hoveredIndex: _hoveredIndex,
                  colorScheme: scheme,
                  compact: false,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_delaunay_port (Delaunay.from, voronoi, '
          'cellPolygon, VoronoiUiPath) and flutter_d3_polygon_port '
          '(polygonCentroid, polygonArea).',
    );
  }
}

class _VoronoiLabelsPainter({
  required final List<_LabeledSite> sites,
  required final bool showMesh,
  required final bool showVectors,
  required final _LabelFilter filter,
  required final ValueNotifier<int?>? hoveredIndex,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final pad = compact ? 8.0 : 28.0;
    final w = math.max<double>(20, size.width - pad * 2);
    final h = math.max<double>(20, size.height - pad * 2);

    final pts = [for (final s in sites) (pad + s.ux * w, pad + s.uy * h)];
    final delaunay = Delaunay.from(pts);
    final voronoi = delaunay.voronoi((pad, pad, pad + w, pad + h));
    final hovered = hoveredIndex?.value;

    // Highlight hovered cell.
    if (hovered != null && hovered >= 0 && hovered < pts.length) {
      canvas.drawPath(
        voronoi.cellToUiPath(hovered),
        Paint()..color = colorScheme.primary.withValues(alpha: 0.14),
      );
    }

    if (showMesh) {
      canvas.drawPath(
        voronoi.toUiPath(),
        Paint()
          ..color = colorScheme.outlineVariant.withValues(
            alpha: compact ? 0.55 : 0.7,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 0.65 : 0.9,
      );
    }

    const minAreaForSpacious = 4200.0;

    for (var i = 0; i < sites.length; i++) {
      final (px, py) = pts[i];
      final cell = voronoi.cellPolygon(i);
      if (cell == null) continue;

      final (cx, cy) = polygonCentroid(cell);
      if (cx.isNaN || cy.isNaN) continue;

      final area = polygonArea(cell).abs();
      final isHovered = hovered == i;
      final angle = math.atan2(cy - py, cx - px);
      final color = _palette[sites[i].group % _palette.length];

      if (showVectors) {
        canvas
          ..drawLine(
            Offset(px, py),
            Offset(cx, cy),
            Paint()
              ..color = isHovered
                  ? colorScheme.primary
                  : colorScheme.tertiary.withValues(alpha: 0.45)
              ..strokeWidth = isHovered ? 1.8 : 1.0,
          )
          ..drawCircle(
            Offset(cx, cy),
            compact ? 1.3 : 2.1,
            Paint()
              ..color = isHovered
                  ? colorScheme.primary
                  : colorScheme.tertiary.withValues(alpha: 0.7),
          );
      }

      canvas.drawCircle(
        Offset(px, py),
        compact ? 2.1 : (isHovered ? 4.8 : 3.2),
        Paint()..color = isHovered ? colorScheme.primary : color,
      );

      if (compact) continue;
      if (filter == _LabelFilter.spacious &&
          area < minAreaForSpacious &&
          !isHovered) {
        continue;
      }

      final tp = TextPainter(
        text: TextSpan(
          text: sites[i].label,
          style: TextStyle(
            color: isHovered ? colorScheme.primary : colorScheme.onSurface,
            fontSize: isHovered ? 12.5 : 11,
            fontWeight: isHovered ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      // Orient the label in the open quadrant pointed to by `angle`
      // (matching @d3/voronoi-labels).
      const offsetDist = 7.0;
      double lx;
      double ly;
      final absAngle = angle.abs();
      if (absAngle < math.pi / 4) {
        // Centroid is to the right -> left-align label to the right of point.
        lx = px + offsetDist;
        ly = py - tp.height / 2;
      } else if (absAngle > 3 * math.pi / 4) {
        // Centroid is to the left -> right-align label to the left of point.
        lx = px - offsetDist - tp.width;
        ly = py - tp.height / 2;
      } else if (angle > 0) {
        // Centroid is below -> center label below point.
        lx = px - tp.width / 2;
        ly = py + offsetDist;
      } else {
        // Centroid is above -> center label above point.
        lx = px - tp.width / 2;
        ly = py - offsetDist - tp.height;
      }

      lx = lx.clamp(pad + 2, pad + w - tp.width - 2);
      ly = ly.clamp(pad + 2, pad + h - tp.height - 2);

      // Subtle halo behind hovered label.
      if (isHovered) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(lx - 4, ly - 2, tp.width + 8, tp.height + 4),
            const Radius.circular(4),
          ),
          Paint()
            ..color = colorScheme.surfaceContainerLowest.withValues(
              alpha: 0.92,
            ),
        );
      }

      tp.paint(canvas, Offset(lx, ly));
    }
  }

  @override
  bool shouldRepaint(covariant _VoronoiLabelsPainter oldDelegate) =>
      sites != oldDelegate.sites ||
      showMesh != oldDelegate.showMesh ||
      showVectors != oldDelegate.showVectors ||
      filter != oldDelegate.filter ||
      colorScheme != oldDelegate.colorScheme;
}
