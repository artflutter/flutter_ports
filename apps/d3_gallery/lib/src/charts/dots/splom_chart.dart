// Original code, not ported from D3: Scatterplot matrix (SPLOM) (@d3/splom/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

enum _PenguinSpecies(final String label) {
  adelie('Adelie'),
  chinstrap('Chinstrap'),
  gentoo('Gentoo'),
}

final class const _Penguin({
  required final _PenguinSpecies species,
  required final double culmenLength,
  required final double culmenDepth,
  required final double flipperLength,
  required final double bodyMass,
});

extension on _Penguin {
  double metric(int dim) => switch (dim) {
    0 => culmenLength,
    1 => culmenDepth,
    2 => flipperLength,
    _ => bodyMass,
  };
}

final class const _Dimension({
  required final String label,
  required final String shortLabel,
  required final String unit,
  required final double min,
  required final double max,
});

const List<_Dimension> _dimensions = [
  _Dimension(
    label: 'Culmen length',
    shortLabel: 'Culmen len.',
    unit: 'mm',
    min: 32,
    max: 60,
  ),
  _Dimension(
    label: 'Culmen depth',
    shortLabel: 'Culmen dep.',
    unit: 'mm',
    min: 13,
    max: 22,
  ),
  _Dimension(
    label: 'Flipper length',
    shortLabel: 'Flipper len.',
    unit: 'mm',
    min: 170,
    max: 235,
  ),
  _Dimension(
    label: 'Body mass',
    shortLabel: 'Body mass',
    unit: 'g',
    min: 2700,
    max: 6400,
  ),
];

/// Representative Palmer Archipelago penguins dataset (matching `@d3/splom/2`).
const List<_Penguin> _penguins = [
  // Adelie
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 39.1,
    culmenDepth: 18.7,
    flipperLength: 181,
    bodyMass: 3750,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 39.5,
    culmenDepth: 17.4,
    flipperLength: 186,
    bodyMass: 3800,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 40.3,
    culmenDepth: 18,
    flipperLength: 195,
    bodyMass: 3250,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 36.7,
    culmenDepth: 19.3,
    flipperLength: 193,
    bodyMass: 3450,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 39.3,
    culmenDepth: 20.6,
    flipperLength: 190,
    bodyMass: 3650,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 38.9,
    culmenDepth: 17.8,
    flipperLength: 181,
    bodyMass: 3625,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 39.2,
    culmenDepth: 19.6,
    flipperLength: 195,
    bodyMass: 4675,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 34.1,
    culmenDepth: 18.1,
    flipperLength: 193,
    bodyMass: 3475,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 42,
    culmenDepth: 20.2,
    flipperLength: 190,
    bodyMass: 4250,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 37.8,
    culmenDepth: 17.1,
    flipperLength: 186,
    bodyMass: 3300,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 41.1,
    culmenDepth: 17.6,
    flipperLength: 182,
    bodyMass: 3200,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 38.6,
    culmenDepth: 21.2,
    flipperLength: 191,
    bodyMass: 3800,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 34.6,
    culmenDepth: 21.1,
    flipperLength: 198,
    bodyMass: 4400,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 36.6,
    culmenDepth: 17.8,
    flipperLength: 185,
    bodyMass: 3700,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 38.7,
    culmenDepth: 19,
    flipperLength: 195,
    bodyMass: 3450,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 42.5,
    culmenDepth: 20.7,
    flipperLength: 197,
    bodyMass: 4500,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 34.4,
    culmenDepth: 18.4,
    flipperLength: 184,
    bodyMass: 3325,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 46,
    culmenDepth: 21.5,
    flipperLength: 194,
    bodyMass: 4200,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 35.9,
    culmenDepth: 19.2,
    flipperLength: 189,
    bodyMass: 3800,
  ),
  _Penguin(
    species: _PenguinSpecies.adelie,
    culmenLength: 40.6,
    culmenDepth: 18.6,
    flipperLength: 183,
    bodyMass: 3550,
  ),
  // Chinstrap
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 46.5,
    culmenDepth: 17.9,
    flipperLength: 192,
    bodyMass: 3500,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 50,
    culmenDepth: 19.5,
    flipperLength: 196,
    bodyMass: 3900,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 51.3,
    culmenDepth: 19.2,
    flipperLength: 193,
    bodyMass: 3650,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 45.4,
    culmenDepth: 18.7,
    flipperLength: 188,
    bodyMass: 3525,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 52.7,
    culmenDepth: 19.8,
    flipperLength: 197,
    bodyMass: 3725,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 45.2,
    culmenDepth: 17.8,
    flipperLength: 198,
    bodyMass: 3950,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 46.1,
    culmenDepth: 18.2,
    flipperLength: 178,
    bodyMass: 3250,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 51.3,
    culmenDepth: 18.2,
    flipperLength: 197,
    bodyMass: 3750,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 46,
    culmenDepth: 18.9,
    flipperLength: 195,
    bodyMass: 4150,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 51.3,
    culmenDepth: 19.9,
    flipperLength: 198,
    bodyMass: 3700,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 46.6,
    culmenDepth: 17.8,
    flipperLength: 193,
    bodyMass: 3800,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 51.7,
    culmenDepth: 20.3,
    flipperLength: 194,
    bodyMass: 3775,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 47,
    culmenDepth: 17.3,
    flipperLength: 185,
    bodyMass: 3700,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 52,
    culmenDepth: 18.1,
    flipperLength: 201,
    bodyMass: 4050,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 45.9,
    culmenDepth: 17.1,
    flipperLength: 190,
    bodyMass: 3575,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 50.5,
    culmenDepth: 19.6,
    flipperLength: 201,
    bodyMass: 4050,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 58,
    culmenDepth: 17.8,
    flipperLength: 181,
    bodyMass: 3700,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 49,
    culmenDepth: 19.5,
    flipperLength: 210,
    bodyMass: 3950,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 42.5,
    culmenDepth: 16.7,
    flipperLength: 187,
    bodyMass: 3350,
  ),
  _Penguin(
    species: _PenguinSpecies.chinstrap,
    culmenLength: 53.5,
    culmenDepth: 19.9,
    flipperLength: 205,
    bodyMass: 4500,
  ),
  // Gentoo
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 46.1,
    culmenDepth: 13.2,
    flipperLength: 211,
    bodyMass: 4500,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 50,
    culmenDepth: 16.3,
    flipperLength: 230,
    bodyMass: 5700,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 48.7,
    culmenDepth: 14.1,
    flipperLength: 210,
    bodyMass: 4450,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 50,
    culmenDepth: 15.2,
    flipperLength: 218,
    bodyMass: 5700,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 47.6,
    culmenDepth: 14.5,
    flipperLength: 215,
    bodyMass: 5400,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 46.5,
    culmenDepth: 13.5,
    flipperLength: 210,
    bodyMass: 4550,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 45.4,
    culmenDepth: 14.6,
    flipperLength: 211,
    bodyMass: 4800,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 46.7,
    culmenDepth: 15.3,
    flipperLength: 219,
    bodyMass: 5200,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 43.3,
    culmenDepth: 13.4,
    flipperLength: 209,
    bodyMass: 4400,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 46.8,
    culmenDepth: 15.4,
    flipperLength: 215,
    bodyMass: 5150,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 40.9,
    culmenDepth: 13.7,
    flipperLength: 214,
    bodyMass: 4650,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 49,
    culmenDepth: 16.1,
    flipperLength: 216,
    bodyMass: 5550,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 45.5,
    culmenDepth: 13.7,
    flipperLength: 214,
    bodyMass: 4650,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 48.4,
    culmenDepth: 14.6,
    flipperLength: 213,
    bodyMass: 5850,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 45.8,
    culmenDepth: 14.6,
    flipperLength: 210,
    bodyMass: 4200,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 49.3,
    culmenDepth: 15.7,
    flipperLength: 217,
    bodyMass: 5850,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 42,
    culmenDepth: 13.5,
    flipperLength: 210,
    bodyMass: 4150,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 49.2,
    culmenDepth: 15.2,
    flipperLength: 221,
    bodyMass: 6300,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 55.1,
    culmenDepth: 16,
    flipperLength: 230,
    bodyMass: 5850,
  ),
  _Penguin(
    species: _PenguinSpecies.gentoo,
    culmenLength: 52.1,
    culmenDepth: 17,
    flipperLength: 230,
    bodyMass: 5550,
  ),
];

final List<Color> _palette = schemeCategory10.toUiColors();

Color _speciesColor(_PenguinSpecies species) =>
    _palette[species.index % _palette.length];

final class const _SplomHover({
  required final int col,
  required final int row,
  required final int? penguinIndex,
});

/// Live miniature thumbnail for the Scatterplot matrix gallery card.
class const SplomThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [SplomThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _SplomThumbnailPainter(
        borderColor: scheme.outlineVariant,
        diagFill: scheme.surfaceContainerHigh,
      ),
    );
  }
}

class _SplomThumbnailPainter({
  required final Color borderColor,
  required final Color diagFill,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const n = 4;
    const pad = 6.0;
    const gap = 3.0;
    final side = math.max<double>(
      12,
      math.min(size.width, size.height) - pad * 2,
    );
    final cell = (side - gap * (n - 1)) / n;
    final ox = (size.width - side) / 2;
    final oy = (size.height - side) / 2;

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = borderColor
      ..strokeWidth = 0.8;
    final diagPaint = Paint()..color = diagFill;
    final dotPaint = Paint()..style = PaintingStyle.fill;

    final xScales = [
      for (final dim in _dimensions)
        scaleLinear(domain: [dim.min, dim.max], range: [2, cell - 2]),
    ];
    final yScales = [
      for (final dim in _dimensions)
        scaleLinear(domain: [dim.min, dim.max], range: [cell - 2, 2]),
    ];

    // One path for the diagonal fills, one for the borders, and one path of
    // dots per species.
    final diagPath = Path();
    final borderPath = Path();
    final dotPaths = [for (final _ in _PenguinSpecies.values) Path()];
    for (var row = 0; row < n; row++) {
      for (var col = 0; col < n; col++) {
        final rect = Rect.fromLTWH(
          ox + col * (cell + gap),
          oy + row * (cell + gap),
          cell,
          cell,
        );
        if (row == col) {
          diagPath.addRect(rect);
        }
        borderPath.addRect(rect);
        if (row == col) continue;
        final xs = xScales[col];
        final ys = yScales[row];
        for (var i = 0; i < _penguins.length; i += 2) {
          final p = _penguins[i];
          dotPaths[p.species.index].addOval(
            Rect.fromCircle(
              center: Offset(
                rect.left + xs(p.metric(col)),
                rect.top + ys(p.metric(row)),
              ),
              radius: 1.4,
            ),
          );
        }
      }
    }
    canvas
      ..drawPath(diagPath, diagPaint)
      ..drawPath(borderPath, borderPaint);
    for (final species in _PenguinSpecies.values) {
      dotPaint.color = _speciesColor(species).withValues(alpha: 0.78);
      canvas.drawPath(dotPaths[species.index], dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SplomThumbnailPainter oldDelegate) =>
      borderColor != oldDelegate.borderColor ||
      diagFill != oldDelegate.diagFill;
}

/// Interactive 4×4 Palmer Penguins scatterplot matrix (`@d3/splom/2`).
class const SplomPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [SplomPage].
  this;

  @override
  State<SplomPage> createState() => _SplomPageState();
}

class _SplomPageState() extends State<SplomPage> {
  static const double _marginLeft = 56;
  static const double _marginRight = 24;
  static const double _marginTop = 18;
  static const double _marginBottom = 38;
  static const double _cellGap = 14;

  final Set<_PenguinSpecies> _activeSpecies = Set<_PenguinSpecies>.of(
    _PenguinSpecies.values,
  );
  final ValueNotifier<_SplomHover?> _hovered = ValueNotifier<_SplomHover?>(
    null,
  );
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _decFmt = d3fmt.format('.1f');
  final d3fmt.NumberFormat _intFmt = d3fmt.format(',.0f');

  @override
  void dispose() {
    _hovered.dispose();
    super.dispose();
  }

  void _toggleSpecies(_PenguinSpecies species, bool selected) {
    setState(() {
      if (selected) {
        _activeSpecies.add(species);
      } else if (_activeSpecies.length > 1) {
        _activeSpecies.remove(species);
      }
      _hovered.value = null;
    });
  }

  _SplomGridLayout _gridFor(Size size) {
    final availW = math.max<double>(
      120,
      size.width - _marginLeft - _marginRight,
    );
    final availH = math.max<double>(
      120,
      size.height - _marginTop - _marginBottom,
    );
    final n = _dimensions.length;
    final cellW = (availW - _cellGap * (n - 1)) / n;
    final cellH = (availH - _cellGap * (n - 1)) / n;
    final cell = math.min(cellW, cellH);
    final total = cell * n + _cellGap * (n - 1);
    final ox = _marginLeft + (availW - total) / 2;
    final oy = _marginTop + (availH - total) / 2;
    return _SplomGridLayout(
      originX: ox,
      originY: oy,
      cell: cell,
      gap: _cellGap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 560,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Species',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final species in _PenguinSpecies.values)
            FilterChip(
              avatar: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: _speciesColor(species),
                  shape: BoxShape.circle,
                ),
              ),
              label: Text(species.label),
              selected: _activeSpecies.contains(species),
              onSelected: (v) => _toggleSpecies(species, v),
            ),
        ],
      ),
      readout: ValueListenableBuilder<_SplomHover?>(
        valueListenable: _hovered,
        builder: (context, hover, _) {
          if (hover == null) {
            return Text(
              'Hover any off-diagonal cell to inspect a penguin and '
              'cross-highlight it across all 12 scatterplots.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final xDim = _dimensions[hover.col];
          final yDim = _dimensions[hover.row];
          if (hover.penguinIndex case final idx?) {
            final p = _penguins[idx];
            return Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _speciesColor(p.species),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      p.species.label,
                      style: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                Text(
                  'Culmen ${_decFmt(p.culmenLength)}×'
                  '${_decFmt(p.culmenDepth)} mm',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Flipper ${_intFmt(p.flipperLength)} mm  ·  '
                  'Mass ${_intFmt(p.bodyMass)} g',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            );
          }
          return Text(
            hover.col == hover.row
                ? '${xDim.label} (${xDim.unit})'
                : '${xDim.label} (${xDim.unit}) vs. '
                      '${yDim.label} (${yDim.unit})',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final layout = _gridFor(size);

          void handlePointer(Offset local) {
            final step = layout.cell + layout.gap;
            final relX = local.dx - layout.originX;
            final relY = local.dy - layout.originY;
            if (relX < 0 || relY < 0) {
              _hovered.value = null;
              return;
            }
            final col = relX ~/ step;
            final row = relY ~/ step;
            if (col < 0 ||
                col >= _dimensions.length ||
                row < 0 ||
                row >= _dimensions.length) {
              _hovered.value = null;
              return;
            }
            final cx = relX - col * step;
            final cy = relY - row * step;
            if (cx > layout.cell || cy > layout.cell) {
              _hovered.value = null;
              return;
            }
            if (col == row) {
              _hovered.value = _SplomHover(
                col: col,
                row: row,
                penguinIndex: null,
              );
              return;
            }
            const pad = 6.0;
            final xDim = _dimensions[col];
            final yDim = _dimensions[row];
            final xs = scaleLinear(
              domain: [xDim.min, xDim.max],
              range: [pad, layout.cell - pad],
            )..nice();
            final ys = scaleLinear(
              domain: [yDim.min, yDim.max],
              range: [layout.cell - pad, pad],
            )..nice();

            int? bestIdx;
            var bestDistSq = 24.0 * 24.0;
            for (var i = 0; i < _penguins.length; i++) {
              final p = _penguins[i];
              if (!_activeSpecies.contains(p.species)) continue;
              final dx = xs(p.metric(col)) - cx;
              final dy = ys(p.metric(row)) - cy;
              final dSq = dx * dx + dy * dy;
              if (dSq < bestDistSq) {
                bestDistSq = dSq;
                bestIdx = i;
              }
            }
            _hovered.value = _SplomHover(
              col: col,
              row: row,
              penguinIndex: bestIdx,
            );
          }

          return MouseRegion(
            onHover: (e) => handlePointer(e.localPosition),
            onExit: (_) => _hovered.value = null,
            child: GestureDetector(
              onTapDown: (d) => handlePointer(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _SplomPainter(
                  layout: layout,
                  activeSpecies: Set<_PenguinSpecies>.of(_activeSpecies),
                  hovered: _hovered,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_scale_port (per-dimension scaleLinear), '
          'flutter_d3_axis_port (Axis.bottom, Axis.left, paintAxis), '
          'flutter_d3_scale_chromatic_port (schemeCategory10), and '
          'flutter_d3_format_port.',
    );
  }
}

final class const _SplomGridLayout({
  required final double originX,
  required final double originY,
  required final double cell,
  required final double gap,
});

class _SplomPainter({
  required final _SplomGridLayout layout,
  required final Set<_PenguinSpecies> activeSpecies,
  required final ValueNotifier<_SplomHover?> hovered,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: hovered);

  static final d3fmt.NumberFormat _tickFmt = d3fmt.format('~s');

  @override
  void paint(Canvas canvas, Size size) {
    final n = _dimensions.length;
    final cell = layout.cell;
    final step = cell + layout.gap;
    const innerPad = 6.0;

    final xScales = [
      for (final dim in _dimensions)
        scaleLinear(
          domain: [dim.min, dim.max],
          range: [innerPad, cell - innerPad],
        )..nice(),
    ];
    final yScales = [
      for (final dim in _dimensions)
        scaleLinear(
          domain: [dim.min, dim.max],
          range: [cell - innerPad, innerPad],
        )..nice(),
    ];

    final hover = hovered.value;
    final hoveredPenguin = hover?.penguinIndex;

    final framePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = colorScheme.outlineVariant
      ..strokeWidth = 1;
    final activeFramePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = colorScheme.primary
      ..strokeWidth = 1.6;
    final diagFillPaint = Paint()
      ..color = colorScheme.surfaceContainerLow.withValues(alpha: 0.9);
    final gridPaint = Paint()
      ..color = colorScheme.outlineVariant.withValues(alpha: 0.35)
      ..strokeWidth = 0.7;
    final dotPaint = Paint()..style = PaintingStyle.fill;
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = colorScheme.onSurface
      ..strokeWidth = 1.8;

    final tickLabelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.72),
      fontSize: 9.5,
      fontFamily: 'sans-serif',
    );
    final axisColor = colorScheme.outlineVariant;

    // Outer bottom X axes and left Y axes via flutter_d3_axis_port.
    for (var col = 0; col < n; col++) {
      final bx = Axis.bottom(AxisScale.linear(xScales[col]))
        ..ticksCount(4)
        ..tickSizeOuter = 0
        ..tickFormat = _tickFmt.call;
      paintAxis(
        canvas,
        bx.layout(),
        origin: Offset(
          layout.originX + col * step,
          layout.originY + (n - 1) * step + cell,
        ),
        cache: axisCache,
        style: AxisStyle(
          domainColor: axisColor,
          showDomain: false,
          labelStyle: tickLabelStyle,
        ),
      );
    }
    for (var row = 0; row < n; row++) {
      final ly = Axis.left(AxisScale.linear(yScales[row]))
        ..ticksCount(4)
        ..tickSizeOuter = 0
        ..tickFormat = _tickFmt.call;
      paintAxis(
        canvas,
        ly.layout(),
        origin: Offset(layout.originX, layout.originY + row * step),
        cache: axisCache,
        style: AxisStyle(
          domainColor: axisColor,
          showDomain: false,
          labelStyle: tickLabelStyle,
        ),
      );
    }

    // Cells.
    for (var row = 0; row < n; row++) {
      for (var col = 0; col < n; col++) {
        final left = layout.originX + col * step;
        final top = layout.originY + row * step;
        final rect = Rect.fromLTWH(left, top, cell, cell);
        final isHoveredCell =
            hover != null && hover.col == col && hover.row == row;

        if (row == col) {
          canvas.drawRect(rect, diagFillPaint);
        } else {
          // Subtle inner gridlines from ticks.
          for (final t in xScales[col].ticks(4)) {
            final tx = left + xScales[col](t);
            canvas.drawLine(Offset(tx, top), Offset(tx, top + cell), gridPaint);
          }
          for (final t in yScales[row].ticks(4)) {
            final ty = top + yScales[row](t);
            canvas.drawLine(
              Offset(left, ty),
              Offset(left + cell, ty),
              gridPaint,
            );
          }

          final xs = xScales[col];
          final ys = yScales[row];
          for (var i = 0; i < _penguins.length; i++) {
            final p = _penguins[i];
            if (!activeSpecies.contains(p.species)) continue;
            if (hoveredPenguin == i) continue;
            dotPaint.color = _speciesColor(p.species)
                .withValues(alpha: hoveredPenguin == null ? 0.72 : 0.24);
            canvas.drawCircle(
              Offset(left + xs(p.metric(col)), top + ys(p.metric(row))),
              2.8,
              dotPaint,
            );
          }
          if (hoveredPenguin != null &&
              activeSpecies.contains(_penguins[hoveredPenguin].species)) {
            final p = _penguins[hoveredPenguin];
            final center = Offset(
              left + xs(p.metric(col)),
              top + ys(p.metric(row)),
            );
            dotPaint.color = _speciesColor(p.species);
            canvas
              ..drawCircle(center, 4.8, dotPaint)
              ..drawCircle(center, 4.8, ringPaint);
          }
        }

        canvas.drawRect(rect, isHoveredCell ? activeFramePaint : framePaint);

        if (row == col) {
          final dim = _dimensions[row];
          final title =
              TextPainter(
                  text: TextSpan(
                    text: dim.label,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  textDirection: TextDirection.ltr,
                  maxLines: 2,
                )
                ..layout(maxWidth: cell - 14)
                ..paint(canvas, Offset(left + 8, top + 8));

          TextPainter(
              text: TextSpan(
                text: '(${dim.unit})',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 10,
                  fontFamily: 'monospace',
                ),
              ),
              textDirection: TextDirection.ltr,
            )
            ..layout(maxWidth: cell - 14)
            ..paint(canvas, Offset(left + 8, top + 10 + title.height));
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SplomPainter oldDelegate) =>
      layout.cell != oldDelegate.layout.cell ||
      layout.originX != oldDelegate.layout.originX ||
      layout.originY != oldDelegate.layout.originY ||
      colorScheme != oldDelegate.colorScheme ||
      activeSpecies.length != oldDelegate.activeSpecies.length ||
      !activeSpecies.containsAll(oldDelegate.activeSpecies);
}
