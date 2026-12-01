// Original code, not ported from D3: Voronoi diagram (@d3/delaunay-find).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_delaunay_port/flutter_d3_delaunay_port.dart';
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

List<(double, double)> _generateUnitSites(int count) {
  final rng = randomLcg(0.314159);
  final pts = <(double, double)>[];
  // Golden-angle jittered sunflower distribution for balanced Voronoi cells.
  const golden = 2.399963229728653;
  for (var i = 0; i < count; i++) {
    final r = math.sqrt((i + 0.5) / count) * 0.44;
    final theta = i * golden;
    final jx = (rng() - 0.5) * 0.08;
    final jy = (rng() - 0.5) * 0.08;
    pts.add((
      (0.5 + r * math.cos(theta) + jx).clamp(0.05, 0.95),
      (0.5 + r * math.sin(theta) + jy).clamp(0.05, 0.95),
    ));
  }
  return pts;
}

/// Live miniature thumbnail for the Voronoi diagram gallery card.
class const VoronoiThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [VoronoiThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _VoronoiPainter(
        unitSites: _thumbSites,
        hoveredIndex: null,
        showDelaunay: false,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

final List<(double, double)> _thumbSites = _generateUnitSites(32);

/// Interactive Voronoi diagram & Delaunay triangulation (`@d3/delaunay-find`).
class const VoronoiPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [VoronoiPage].
  this;

  @override
  State<VoronoiPage> createState() => _VoronoiPageState();
}

class _VoronoiPageState() extends State<VoronoiPage> {
  int _siteCount = 64;
  bool _showDelaunay = false;
  late List<(double, double)> _sites = _generateUnitSites(_siteCount);
  final ValueNotifier<int?> _hoveredCell = ValueNotifier<int?>(null);

  @override
  void dispose() {
    _hoveredCell.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 14,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Sites',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(
                width: 140,
                child: Slider(
                  value: _siteCount.toDouble(),
                  min: 16,
                  max: 140,
                  divisions: 31,
                  onChanged: (v) {
                    final n = v.round();
                    setState(() {
                      _siteCount = n;
                      _sites = _generateUnitSites(n);
                    });
                    _hoveredCell.value = null;
                  },
                ),
              ),
              Text(
                '$_siteCount',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontFamily: 'monospace'),
              ),
            ],
          ),
          FilterChip(
            label: const Text('Delaunay mesh'),
            selected: _showDelaunay,
            onSelected: (v) => setState(() => _showDelaunay = v),
          ),
        ],
      ),
      readout: ValueListenableBuilder<int?>(
        valueListenable: _hoveredCell,
        builder: (context, cell, _) => Text(
          cell == null
              ? 'Move pointer over the canvas to query nearest site via '
                    'Delaunay.find(x, y).'
              : 'Nearest site #$cell · '
                    '(${(_sites[cell].$1 * 100).toStringAsFixed(1)}%, '
                    '${(_sites[cell].$2 * 100).toStringAsFixed(1)}%)',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontFamily: cell == null ? null : 'monospace',
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final scaled = [
            for (final (ux, uy) in _sites) (ux * size.width, uy * size.height),
          ];
          final delaunay = Delaunay.from(scaled);

          void locate(Offset pos) {
            final idx = delaunay.find(pos.dx, pos.dy);
            _hoveredCell.value = idx >= 0 ? idx : null;
          }

          return MouseRegion(
            onHover: (e) => locate(e.localPosition),
            onExit: (_) => _hoveredCell.value = null,
            child: GestureDetector(
              onTapDown: (d) => locate(d.localPosition),
              onPanUpdate: (d) => locate(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _VoronoiPainter(
                  unitSites: _sites,
                  hoveredIndex: _hoveredCell,
                  showDelaunay: _showDelaunay,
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
          'Delaunay.find, VoronoiUiPath.cellToUiPath, DelaunayUiPath.toUiPath) '
          'and flutter_d3_scale_chromatic_port (interpolateCool).',
    );
  }
}

class _VoronoiPainter({
  required final List<(double, double)> unitSites,
  required final ValueNotifier<int?>? hoveredIndex,
  required final bool showDelaunay,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  this : super(repaint: hoveredIndex);

  static final Color Function(double) _interp = interpolateCool
      .toUiColorInterpolator();

  @override
  void paint(Canvas canvas, Size size) {
    final pts = [
      for (final (ux, uy) in unitSites) (ux * size.width, uy * size.height),
    ];
    final delaunay = Delaunay.from(pts);
    final voronoi = delaunay.voronoi((0, 0, size.width, size.height));
    final hovered = hoveredIndex?.value;

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final n = pts.length;
    for (var i = 0; i < n; i++) {
      final t = i / math.max(1, n - 1);
      final base = _interp(t);
      final isHovered = hovered == i;
      fillPaint.color = isHovered
          ? colorScheme.primary.withValues(alpha: 0.78)
          : base.withValues(alpha: compact ? 0.55 : 0.28);
      canvas.drawPath(voronoi.cellToUiPath(i), fillPaint);
    }

    canvas.drawPath(
      voronoi.toUiPath(),
      Paint()
        ..color = colorScheme.onSurface.withValues(alpha: compact ? 0.45 : 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 0.75 : 1.0,
    );

    if (showDelaunay) {
      canvas.drawPath(
        delaunay.toUiPath(),
        Paint()
          ..color = colorScheme.primary.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      );
    }

    final dotPaint = Paint()
      ..color = colorScheme.onSurface.withValues(alpha: 0.75);
    final r = compact ? 1.5 : 2.6;
    for (var i = 0; i < n; i++) {
      final (px, py) = pts[i];
      canvas.drawCircle(
        Offset(px, py),
        hovered == i ? r * 1.8 : r,
        hovered == i ? (Paint()..color = colorScheme.onPrimary) : dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _VoronoiPainter oldDelegate) =>
      unitSites != oldDelegate.unitSites ||
      showDelaunay != oldDelegate.showDelaunay ||
      colorScheme != oldDelegate.colorScheme;
}
