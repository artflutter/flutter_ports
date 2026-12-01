// Original code, not ported from D3: Zoomable bar chart (@d3/zoomable-bar-chart).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart' as d3t;
import 'package:flutter_d3_zoom_port/flutter_d3_zoom_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

final class const _AlphaDatum(final String letter, final double frequency);

const List<_AlphaDatum> _alphabet = <_AlphaDatum>[
  _AlphaDatum('A', 0.08167),
  _AlphaDatum('B', 0.01492),
  _AlphaDatum('C', 0.02782),
  _AlphaDatum('D', 0.04253),
  _AlphaDatum('E', 0.12702),
  _AlphaDatum('F', 0.02288),
  _AlphaDatum('G', 0.02015),
  _AlphaDatum('H', 0.06094),
  _AlphaDatum('I', 0.06966),
  _AlphaDatum('J', 0.00153),
  _AlphaDatum('K', 0.00772),
  _AlphaDatum('L', 0.04025),
  _AlphaDatum('M', 0.02406),
  _AlphaDatum('N', 0.06749),
  _AlphaDatum('O', 0.07507),
  _AlphaDatum('P', 0.01929),
  _AlphaDatum('Q', 0.00095),
  _AlphaDatum('R', 0.05987),
  _AlphaDatum('S', 0.06327),
  _AlphaDatum('T', 0.09056),
  _AlphaDatum('U', 0.02758),
  _AlphaDatum('V', 0.00978),
  _AlphaDatum('W', 0.02360),
  _AlphaDatum('X', 0.00150),
  _AlphaDatum('Y', 0.01974),
  _AlphaDatum('Z', 0.00074),
];

enum _ZoomBarSort(final String label) {
  descending('Descending'),
  alphabetical('A–Z'),
}

List<_AlphaDatum> _sortedAlphabet(_ZoomBarSort order) {
  final list = List<_AlphaDatum>.of(_alphabet);
  switch (order) {
    case _ZoomBarSort.descending:
      list.sort((a, b) => b.frequency.compareTo(a.frequency));
    case _ZoomBarSort.alphabetical:
      list.sort((a, b) => a.letter.compareTo(b.letter));
  }
  return list;
}

const double _marginLeft = 54;
const double _marginRight = 22;
const double _marginTop = 24;
const double _marginBottom = 38;

/// Live miniature thumbnail for the Zoomable bar chart gallery card.
class const ZoomableBarChartThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ZoomableBarChartThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ZoomBarThumbPainter(
        barColor: scheme.brightness == Brightness.dark
            ? const Color(0xFF60A5FA)
            : const Color(0xFF4682B4),
        axisColor: scheme.outlineVariant,
      ),
    );
  }
}

class _ZoomBarThumbPainter({
  required final Color barColor,
  required final Color axisColor,
}) extends CustomPainter {
  final List<_AlphaDatum> _data = _sortedAlphabet(_ZoomBarSort.descending);

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 10.0;
    final w = math.max<double>(1, size.width - pad * 2);
    final h = math.max<double>(1, size.height - pad * 2);

    // Show zoomed-in slice (k = 1.9) to visually signal zoomable bars.
    const t = ZoomTransform(1.9, -12, 0);
    final x = scaleBand<String>(
      domain: [for (final d in _data) d.letter],
      range: [t.applyX(pad), t.applyX(pad + w)],
    )..padding = 0.14;
    final y = scaleLinear(domain: [0, 0.13], range: [pad + h, pad]);

    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(pad, pad, w, h));

    final paint = Paint()..color = barColor;
    final bw = x.bandwidth;
    for (final d in _data) {
      final bx = x(d.letter);
      if (bx == null || bx + bw < pad || bx > pad + w) continue;
      final top = y(d.frequency);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(bx, top, bw, pad + h - top),
          topLeft: const Radius.circular(2),
          topRight: const Radius.circular(2),
        ),
        paint,
      );
    }

    canvas
      ..restore()
      ..drawLine(
        Offset(pad, pad + h),
        Offset(pad + w, pad + h),
        Paint()
          ..color = axisColor
          ..strokeWidth = 1,
      );
  }

  @override
  bool shouldRepaint(covariant _ZoomBarThumbPainter oldDelegate) =>
      barColor != oldDelegate.barColor || axisColor != oldDelegate.axisColor;
}

/// Interactive Zoomable bar chart (`@d3/zoomable-bar-chart`).
class const ZoomableBarChartPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ZoomableBarChartPage].
  this;

  @override
  State<ZoomableBarChartPage> createState() => _ZoomableBarChartPageState();
}

class _ZoomableBarChartPageState()
    extends State<ZoomableBarChartPage>
    with SingleTickerProviderStateMixin {
  late final D3ZoomController _zoom = D3ZoomController()
    ..scaleExtent = const (1, 8)
    ..duration = 380;
  late final d3t.FlutterTimerClock _clock = d3t.FlutterTimerClock(this);
  final ValueNotifier<String?> _hoveredLetter = ValueNotifier<String?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.2%');

  _ZoomBarSort _sort = _ZoomBarSort.descending;
  d3t.TimerClock? _previousClock;
  bool _tickerActive = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    if (active == _tickerActive) return;
    _tickerActive = active;
    if (active) {
      _previousClock = d3t.setTimerClock(_clock);
    } else {
      _zoom.interrupt();
      if (_previousClock case final prev?) {
        d3t.setTimerClock(prev);
        _previousClock = null;
      }
    }
  }

  @override
  void dispose() {
    _zoom.dispose();
    _hoveredLetter.dispose();
    if (_previousClock case final prev?) {
      d3t.setTimerClock(prev);
      _previousClock = null;
    }
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final data = _sortedAlphabet(_sort);
    final byLetter = <String, double>{
      for (final d in data) d.letter: d.frequency,
    };
    final readoutListen = Listenable.merge([_zoom, _hoveredLetter]);

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.tonalIcon(
            onPressed: () => _zoom.transform(zoomIdentity, animate: true),
            icon: const Icon(Icons.center_focus_strong, size: 16),
            label: const Text('Reset zoom'),
          ),
          OutlinedButton.icon(
            onPressed: () => _zoom.scaleBy(1.6, animate: true),
            icon: const Icon(Icons.zoom_in, size: 16),
            label: const Text('Zoom in'),
          ),
          OutlinedButton.icon(
            onPressed: () => _zoom.scaleBy(1 / 1.6, animate: true),
            icon: const Icon(Icons.zoom_out, size: 16),
            label: const Text('Zoom out'),
          ),
          for (final order in _ZoomBarSort.values)
            ChoiceChip(
              label: Text(order.label),
              selected: _sort == order,
              onSelected: (_) => setState(() => _sort = order),
            ),
        ],
      ),
      readout: ListenableBuilder(
        listenable: readoutListen,
        builder: (context, _) {
          final t = _zoom.value;
          final letter = _hoveredLetter.value;
          if (letter != null) {
            final freq = byLetter[letter] ?? 0;
            return Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Letter "$letter"',
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  _pctFmt(freq),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
                Text(
                  'k = ${t.k.toStringAsFixed(2)}×',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            );
          }
          return Text(
            'Scroll, pinch, or drag horizontally to zoom bars · '
            'k = ${t.k.toStringAsFixed(2)}× · 26 English letters',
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
          final plotW = math.max<double>(
            40,
            size.width - _marginLeft - _marginRight,
          );
          final plotH = math.max<double>(
            40,
            size.height - _marginTop - _marginBottom,
          );
          final extent = (
            (_marginLeft, _marginTop),
            (_marginLeft + plotW, _marginTop + plotH),
          );
          _zoom
            ..extent = extent
            ..translateExtent = extent;

          void updateHover(Offset local) {
            if (local.dx < _marginLeft || local.dx > _marginLeft + plotW) {
              _hoveredLetter.value = null;
              return;
            }
            final t = _zoom.value;
            final r0 = t.applyX(_marginLeft);
            final r1 = t.applyX(_marginLeft + plotW);
            final x = scaleBand<String>(
              domain: [for (final d in data) d.letter],
              range: [r0, r1],
            )..padding = 0.14;
            final bw = x.bandwidth;
            String? found;
            for (final d in data) {
              final bx = x(d.letter);
              if (bx != null && local.dx >= bx && local.dx <= bx + bw) {
                found = d.letter;
                break;
              }
            }
            _hoveredLetter.value = found;
          }

          return MouseRegion(
            onHover: (e) => updateHover(e.localPosition),
            onExit: (_) => _hoveredLetter.value = null,
            child: D3ZoomView(
              controller: _zoom,
              autoUpdateExtent: false,
              child: CustomPaint(
                size: size,
                painter: _ZoomableBarPainter(
                  data: data,
                  controller: _zoom,
                  hoveredLetter: _hoveredLetter,
                  colorScheme: scheme,
                  axisCache: _axisCache,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_zoom_port (D3ZoomController, D3ZoomView, '
          'ZoomTransform.applyX rescaling the band range), '
          'flutter_d3_scale_port (scaleBand, scaleLinear), '
          'flutter_d3_axis_port, and flutter_d3_format_port.',
    );
  }
}

class _ZoomableBarPainter({
  required final List<_AlphaDatum> data,
  required final D3ZoomController controller,
  required final ValueNotifier<String?> hoveredLetter,
  required final ColorScheme colorScheme,
  required final AxisPaintCache axisCache,
}) extends CustomPainter {
  this : super(repaint: Listenable.merge([controller, hoveredLetter]));

  static final d3fmt.NumberFormat _yFmt = d3fmt.format('.0%');
  static final d3fmt.NumberFormat _barFmt = d3fmt.format('.1%');

  @override
  void paint(Canvas canvas, Size size) {
    final plotW = math.max<double>(40, size.width - _marginLeft - _marginRight);
    final plotH = math.max<double>(
      40,
      size.height - _marginTop - _marginBottom,
    );

    final t = controller.value;
    final x = scaleBand<String>(
      domain: [for (final d in data) d.letter],
      range: [t.applyX(_marginLeft), t.applyX(_marginLeft + plotW)],
    )..padding = 0.14;

    final y = scaleLinear(
      domain: [0, 0.13],
      range: [_marginTop + plotH, _marginTop],
    )..nice();

    final domainColor = colorScheme.onSurface.withValues(alpha: 0.65);
    final gridColor = colorScheme.outlineVariant.withValues(alpha: 0.55);
    final labelStyle = TextStyle(
      color: colorScheme.onSurface.withValues(alpha: 0.8),
      fontSize: 11,
      fontFamily: 'sans-serif',
    );

    final leftAxis = Axis.linear(AxisOrientation.left, y)
      ..ticksCount(6)
      ..tickSizeOuter = 0
      ..tickFormat = _yFmt.call;

    paintAxis(
      canvas,
      leftAxis.layout(),
      origin: const Offset(_marginLeft, 0),
      cache: axisCache,
      style: AxisStyle(
        domainColor: domainColor,
        showDomain: false,
        showTicks: false,
        labelStyle: labelStyle,
        gridColor: gridColor,
        gridLength: plotW,
      ),
    );

    final hovered = hoveredLetter.value;
    final bw = x.bandwidth;
    final baseColor = colorScheme.brightness == Brightness.dark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF4682B4);
    final barPaint = Paint()..style = PaintingStyle.fill;

    // Clipped bars and value labels inside the plot frame.
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(_marginLeft, _marginTop, plotW, plotH));

    for (final d in data) {
      final bx = x(d.letter);
      if (bx == null || bx + bw < _marginLeft || bx > _marginLeft + plotW) {
        continue;
      }
      final top = y(d.frequency);
      final isHovered = hovered == d.letter;
      barPaint.color = isHovered
          ? colorScheme.primary
          : hovered == null
          ? baseColor
          : baseColor.withValues(alpha: 0.52);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(bx, top, bw, _marginTop + plotH - top),
          topLeft: const Radius.circular(3),
          topRight: const Radius.circular(3),
        ),
        barPaint,
      );

      // Show inline percentage labels on wide zoomed-in bars.
      if (bw >= 34 && (_marginTop + plotH - top) >= 20) {
        final tp = TextPainter(
          text: TextSpan(
            text: _barFmt(d.frequency),
            style: TextStyle(
              color: colorScheme.onPrimary,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              fontFamily: 'monospace',
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        if (tp.width <= bw - 6) {
          tp.paint(canvas, Offset(bx + (bw - tp.width) * 0.5, top + 5));
        }
      }
    }

    canvas.restore();

    // Clipped dynamic X-axis ticks that expand smoothly with zoom.
    final bottomAxis = Axis.band<String>(AxisOrientation.bottom, x)
      ..tickSizeOuter = 0;

    canvas
      ..save()
      ..clipRect(
        Rect.fromLTWH(
          _marginLeft - 6,
          _marginTop + plotH - 2,
          plotW + 12,
          _marginBottom + 2,
        ),
      );

    paintAxis(
      canvas,
      bottomAxis.layout(),
      origin: Offset(0, _marginTop + plotH),
      cache: axisCache,
      style: AxisStyle(domainColor: domainColor, labelStyle: labelStyle),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ZoomableBarPainter oldDelegate) =>
      data != oldDelegate.data || colorScheme != oldDelegate.colorScheme;
}
