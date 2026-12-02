// Original code, not ported from D3: Brushable scatterplot matrix (@d3/brushable-scatterplot-matrix).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_brush_port/flutter_d3_brush_port.dart';
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart';

enum _PenguinSpecies(final String label) {
  adelie('Adelie'),
  chinstrap('Chinstrap'),
  gentoo('Gentoo'),
}

const List<String> _dimLabels = <String>[
  'Culmen length (mm)',
  'Culmen depth (mm)',
  'Flipper length (mm)',
  'Body mass (g)',
];

const List<String> _dimShortLabels = <String>[
  'Culmen len',
  'Culmen dep',
  'Flipper len',
  'Body mass',
];

const List<(double, double)> _dimDomains = <(double, double)>[
  (32, 60),
  (13, 22),
  (170, 232),
  (2700, 6300),
];

final class const _Penguin({
  required final _PenguinSpecies species,
  required final List<double> values,
});

/// Synthetic Palmer Penguins dataset reproducing the correlated 4-dimensional
/// morphology of Adelie, Chinstrap, and Gentoo clusters.
final List<_Penguin> _penguins = () {
  final rng = randomLcg(0.271828);
  final normal = randomNormal.source(rng)();
  final list = <_Penguin>[];

  void addSpecies(
    _PenguinSpecies sp,
    int n,
    double clMean,
    double cdMean,
    double flMean,
    double bmMean,
  ) {
    for (var i = 0; i < n; i++) {
      final sizeFactor = normal();
      final cl = (clMean + sizeFactor * 1.9 + normal() * 1.7).clamp(33.0, 58.5);
      final cd = (cdMean + sizeFactor * 0.7 + normal() * 0.85).clamp(
        13.5,
        21.3,
      );
      final fl = (flMean + sizeFactor * 4.8 + normal() * 3.8).clamp(
        174.0,
        229.0,
      );
      final bm = (bmMean + sizeFactor * 310 + normal() * 220).clamp(
        2850.0,
        6150.0,
      );
      list.add(_Penguin(species: sp, values: <double>[cl, cd, fl, bm]));
    }
  }

  addSpecies(_PenguinSpecies.adelie, 58, 38.8, 18.3, 190, 3700);
  addSpecies(_PenguinSpecies.chinstrap, 42, 48.8, 18.4, 196, 3740);
  addSpecies(_PenguinSpecies.gentoo, 54, 47.5, 15, 217, 5080);
  return list;
}();

const int _dimCount = 4;
const double _cellGap = 10;
const double _innerPad = 7;

/// Live miniature thumbnail for the Brushable scatterplot matrix card.
class const BrushableScatterplotMatrixThumbnail({super.key})
    extends StatelessWidget {
  /// Creates a [BrushableScatterplotMatrixThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _SplomThumbPainter(
        borderColor: scheme.outlineVariant,
        accent: scheme.primary,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

class _SplomThumbPainter({
  required final Color borderColor,
  required final Color accent,

  /// The device pixel ratio of the view: the frames and the brush outline
  /// are hairlines whose alpha keeps the ink of their logical width.
  required final double devicePixelRatio,
}) extends CustomPainter {
  static final List<Color> _palette = schemeCategory10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height) - 16;
    final startX = (size.width - side) * 0.5;
    final startY = (size.height - side) * 0.5;
    const gap = 4.0;
    final cell = (side - gap * 3) / _dimCount;

    // One stroke Path for the 16 cell frames and one fill Path for the dots
    // of each species: four path draws in place of about 850 draw calls. The
    // data lists the species in order, so the per-species order keeps the
    // original z-order.
    final borders = Path();
    final dots = List<Path>.generate(
      _PenguinSpecies.values.length,
      (_) => Path(),
    );

    for (var row = 0; row < _dimCount; row++) {
      for (var col = 0; col < _dimCount; col++) {
        final left = startX + col * (cell + gap);
        final top = startY + row * (cell + gap);
        borders.addRect(Rect.fromLTWH(left, top, cell, cell));

        final dx = _dimDomains[col];
        final dy = _dimDomains[row];
        final x = scaleLinear(
          domain: [dx.$1, dx.$2],
          range: [left + 3, left + cell - 3],
        );
        final y = scaleLinear(
          domain: [dy.$1, dy.$2],
          range: [top + cell - 3, top + 3],
        );

        for (var i = 0; i < _penguins.length; i += 3) {
          final p = _penguins[i];
          dots[p.species.index].addOval(
            Rect.fromCircle(
              center: Offset(x(p.values[col]), y(p.values[row])),
              radius: 1.3,
            ),
          );
        }
      }
    }

    // A hairline (width 0, one device pixel) is the cheapest stroke on the
    // web renderer; the alpha scaled by width * devicePixelRatio keeps the
    // ink of the old logical width.
    canvas.drawPath(
      borders,
      Paint()
        ..color = borderColor.withValues(
          alpha: (borderColor.a * 0.8 * devicePixelRatio).clamp(0.0, 1.0),
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0,
    );

    // Brush in cell (row 1, col 2), under the dots of that cell.
    final bLeft = startX + 2 * (cell + gap);
    final bTop = startY + (cell + gap);
    final bRect = Rect.fromLTWH(
      bLeft + cell * 0.45,
      bTop + cell * 0.48,
      cell * 0.48,
      cell * 0.42,
    );
    canvas
      ..drawRect(bRect, Paint()..color = accent.withValues(alpha: 0.2))
      ..drawRect(
        bRect,
        Paint()
          ..color = accent.withValues(
            alpha: (accent.a * 0.9 * devicePixelRatio).clamp(0.0, 1.0),
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0,
      );

    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (var s = 0; s < dots.length; s++) {
      dotPaint.color = _palette[s].withValues(alpha: 0.78);
      canvas.drawPath(dots[s], dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SplomThumbPainter oldDelegate) =>
      borderColor != oldDelegate.borderColor ||
      accent != oldDelegate.accent ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// Interactive Brushable scatterplot matrix (`@d3/brushable-scatterplot-matrix`).
class const BrushableScatterplotMatrixPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [BrushableScatterplotMatrixPage].
  this;

  @override
  State<BrushableScatterplotMatrixPage> createState() =>
      _BrushableScatterplotMatrixPageState();
}

class _BrushableScatterplotMatrixPageState()
    extends State<BrushableScatterplotMatrixPage> {
  late final List<D3BrushController> _brushes;
  late final Listenable _anyBrush;
  int? _activeCell;
  double _lastCellSize = 110;
  final Set<_PenguinSpecies> _visibleSpecies = Set<_PenguinSpecies>.of(
    _PenguinSpecies.values,
  );

  static final List<Color> _palette = schemeCategory10.toUiColors();

  @override
  void initState() {
    super.initState();
    _brushes = List<D3BrushController>.generate(_dimCount * _dimCount, (index) {
      final ctrl = D3BrushController();
      ctrl.behavior.on('start.splom', (_) {
        if (_activeCell != null && _activeCell != index) {
          final prev = _activeCell!;
          _activeCell = index;
          _brushes[prev].clear();
        } else {
          _activeCell = index;
        }
      });
      return ctrl;
    });
    _anyBrush = Listenable.merge(_brushes);
  }

  @override
  void dispose() {
    for (final ctrl in _brushes) {
      ctrl.dispose();
    }
    super.dispose();
  }

  void _clearAllBrushes() {
    for (final ctrl in _brushes) {
      if (ctrl.value != null) ctrl.clear();
    }
    _activeCell = null;
  }

  /// Returns the currently active `(col, row, minX, maxX, minY, maxY)` data
  /// bounds from whichever cell owns the live brush, or `null` if unbrushed.
  (int, int, double, double, double, double)? _activeDomainBounds(
    double cellSize,
  ) {
    final activeIdx = _activeCell;
    if (activeIdx == null) return null;
    final sel = _brushes[activeIdx].value;
    if (sel is! BrushSelection2D) return null;
    final col = activeIdx % _dimCount;
    final row = activeIdx ~/ _dimCount;
    final dx = _dimDomains[col];
    final dy = _dimDomains[row];
    final x = scaleLinear(
      domain: [dx.$1, dx.$2],
      range: [_innerPad, cellSize - _innerPad],
    );
    final y = scaleLinear(
      domain: [dy.$1, dy.$2],
      range: [cellSize - _innerPad, _innerPad],
    );
    final x0 = x.invert(sel.x0);
    final x1 = x.invert(sel.x1);
    final y0 = y.invert(sel.y1);
    final y1 = y.invert(sel.y0);
    return (
      col,
      row,
      math.min(x0, x1),
      math.max(x0, x1),
      math.min(y0, y1),
      math.max(y0, y1),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brushStyle = BrushStyle(
      fill: scheme.primary.withValues(alpha: 0.16),
      border: scheme.primary,
      handle: scheme.primary.withValues(alpha: 0.45),
      borderWidth: 1.3,
    );

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 560,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final sp in _PenguinSpecies.values)
            FilterChip(
              avatar: CircleAvatar(
                radius: 5,
                backgroundColor: _palette[sp.index],
              ),
              label: Text(sp.label),
              selected: _visibleSpecies.contains(sp),
              onSelected: (on) {
                setState(() {
                  if (on) {
                    _visibleSpecies.add(sp);
                  } else if (_visibleSpecies.length > 1) {
                    _visibleSpecies.remove(sp);
                  }
                });
              },
            ),
          ListenableBuilder(
            listenable: _anyBrush,
            builder: (context, _) {
              final hasAny = _brushes.any((b) => b.value != null);
              return FilledButton.tonalIcon(
                onPressed: hasAny ? _clearAllBrushes : null,
                icon: const Icon(Icons.clear, size: 16),
                label: const Text('Clear brush'),
              );
            },
          ),
        ],
      ),
      readout: ListenableBuilder(
        listenable: _anyBrush,
        builder: (context, _) {
          final bounds = _activeDomainBounds(_lastCellSize);
          final active = _penguins
              .where((p) => _visibleSpecies.contains(p.species))
              .toList(growable: false);
          if (bounds == null) {
            return Text(
              'Drag inside any of the 16 cells to cross-filter Palmer Penguins '
              'across all dimensions (${active.length} visible).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final (col, row, minX, maxX, minY, maxY) = bounds;
          var a = 0;
          var c = 0;
          var g = 0;
          for (final p in active) {
            final vx = p.values[col];
            final vy = p.values[row];
            if (vx >= minX && vx <= maxX && vy >= minY && vy <= maxY) {
              switch (p.species) {
                case _PenguinSpecies.adelie:
                  a++;
                case _PenguinSpecies.chinstrap:
                  c++;
                case _PenguinSpecies.gentoo:
                  g++;
              }
            }
          }
          final total = a + c + g;
          return Text(
            'Brushed $total / ${active.length} penguins in '
            '${_dimShortLabels[col]} × ${_dimShortLabels[row]} · '
            'Adelie $a · Chinstrap $c · Gentoo $g',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          const padLeft = 42.0;
          const padTop = 18.0;
          const padBottom = 30.0;
          const padRight = 18.0;
          final availW = math.max<double>(
            160,
            constraints.maxWidth - padLeft - padRight,
          );
          final availH = math.max<double>(
            160,
            constraints.maxHeight - padTop - padBottom,
          );
          final gridSide = math.min(availW, availH);
          final cellSize = (gridSide - _cellGap * (_dimCount - 1)) / _dimCount;
          _lastCellSize = cellSize;

          final originX = padLeft + (availW - gridSide) * 0.5;
          final originY = padTop + (availH - gridSide) * 0.5;

          for (final ctrl in _brushes) {
            ctrl.behavior.extent = BrushExtent(0, 0, cellSize, cellSize);
          }

          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _SplomPainter(
                    anyBrush: _anyBrush,
                    getBounds: () => _activeDomainBounds(cellSize),
                    visibleSpecies: _visibleSpecies,
                    originX: originX,
                    originY: originY,
                    cellSize: cellSize,
                    colorScheme: scheme,
                  ),
                ),
              ),
              for (var row = 0; row < _dimCount; row++)
                for (var col = 0; col < _dimCount; col++)
                  Positioned(
                    left: originX + col * (cellSize + _cellGap),
                    top: originY + row * (cellSize + _cellGap),
                    width: cellSize,
                    height: cellSize,
                    child: D3BrushView(
                      controller: _brushes[row * _dimCount + col],
                      style: brushStyle,
                      semanticLabel:
                          'Brush ${_dimShortLabels[col]} by '
                          '${_dimShortLabels[row]}',
                      child: const SizedBox.expand(),
                    ),
                  ),
            ],
          );
        },
      ),
      notes:
          'Built with flutter_d3_brush_port (16 coordinated D3BrushController '
          '& D3BrushView instances), flutter_d3_scale_port (scaleLinear), '
          'flutter_d3_random_port, and flutter_d3_scale_chromatic_port.',
    );
  }
}

class _SplomPainter({
  required final Listenable anyBrush,
  required final (int, int, double, double, double, double)? Function()
  getBounds,
  required final Set<_PenguinSpecies> visibleSpecies,
  required final double originX,
  required final double originY,
  required final double cellSize,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: anyBrush);

  static final List<Color> _palette = schemeCategory10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = getBounds();
    final framePaint = Paint()
      ..color = colorScheme.outlineVariant
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final gridPaint = Paint()
      ..color = colorScheme.outlineVariant.withValues(alpha: 0.35)
      ..strokeWidth = 0.7;
    final cellBg = Paint()
      ..color = colorScheme.surfaceContainerLow.withValues(alpha: 0.4);

    final tickStyle = TextStyle(
      color: colorScheme.onSurfaceVariant,
      fontSize: 9.5,
      fontFamily: 'monospace',
    );
    final diagStyle = TextStyle(
      color: colorScheme.onSurface,
      fontSize: 10.5,
      fontWeight: FontWeight.w700,
    );

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final dimColor = colorScheme.onSurfaceVariant.withValues(alpha: 0.22);

    // Precompute scale arrays per dimension.
    final xScales = List<ScaleLinear<double>>.generate(
      _dimCount,
      (i) => scaleLinear(
        domain: [_dimDomains[i].$1, _dimDomains[i].$2],
        range: [_innerPad, cellSize - _innerPad],
      ),
    );
    final yScales = List<ScaleLinear<double>>.generate(
      _dimCount,
      (i) => scaleLinear(
        domain: [_dimDomains[i].$1, _dimDomains[i].$2],
        range: [cellSize - _innerPad, _innerPad],
      ),
    );

    for (var row = 0; row < _dimCount; row++) {
      for (var col = 0; col < _dimCount; col++) {
        final left = originX + col * (cellSize + _cellGap);
        final top = originY + row * (cellSize + _cellGap);
        final cellRect = Rect.fromLTWH(left, top, cellSize, cellSize);

        canvas
          ..drawRect(cellRect, cellBg)
          ..drawRect(cellRect, framePaint);

        final xs = xScales[col];
        final ys = yScales[row];

        // Light internal ticks.
        for (final t in xs.ticks(3)) {
          final tx = left + xs(t);
          canvas.drawLine(
            Offset(tx, top),
            Offset(tx, top + cellSize),
            gridPaint,
          );
          if (row == _dimCount - 1) {
            final tp = TextPainter(
              text: TextSpan(text: t.round().toString(), style: tickStyle),
              textDirection: TextDirection.ltr,
            )..layout();
            tp.paint(canvas, Offset(tx - tp.width * 0.5, top + cellSize + 4));
          }
        }
        for (final t in ys.ticks(3)) {
          final ty = top + ys(t);
          canvas.drawLine(
            Offset(left, ty),
            Offset(left + cellSize, ty),
            gridPaint,
          );
          if (col == 0) {
            final tp = TextPainter(
              text: TextSpan(text: t.round().toString(), style: tickStyle),
              textDirection: TextDirection.ltr,
            )..layout();
            tp.paint(canvas, Offset(left - tp.width - 5, ty - tp.height * 0.5));
          }
        }

        // Draw points.
        for (final p in _penguins) {
          if (!visibleSpecies.contains(p.species)) continue;
          final px = left + xs(p.values[col]);
          final py = top + ys(p.values[row]);
          var highlighted = true;
          if (bounds != null) {
            final (bCol, bRow, minX, maxX, minY, maxY) = bounds;
            final bx = p.values[bCol];
            final by = p.values[bRow];
            highlighted = bx >= minX && bx <= maxX && by >= minY && by <= maxY;
          }
          fillPaint.color = highlighted
              ? _palette[p.species.index].withValues(alpha: 0.85)
              : dimColor;
          canvas.drawCircle(Offset(px, py), highlighted ? 2.6 : 1.9, fillPaint);
        }

        // Diagonal dimension label.
        if (row == col) {
          TextPainter(
              text: TextSpan(text: _dimLabels[row], style: diagStyle),
              textDirection: TextDirection.ltr,
            )
            ..layout(maxWidth: cellSize - 10)
            ..paint(canvas, Offset(left + 6, top + 5));
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SplomPainter oldDelegate) =>
      visibleSpecies != oldDelegate.visibleSpecies ||
      originX != oldDelegate.originX ||
      originY != oldDelegate.originY ||
      cellSize != oldDelegate.cellSize ||
      colorScheme != oldDelegate.colorScheme;
}
