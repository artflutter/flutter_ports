// Original code, not ported from D3: d3.packEnclose example (@d3/d3-packenclose).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

/// Normalized circle coordinates in `[-1, 1]` world space so the scene scales
/// cleanly across thumbnail and responsive detail canvases.
List<PackCircle> _generateCircles(int count, int seed) {
  final rng = math.Random(seed);
  return List<PackCircle>.generate(count, (i) {
    final angle = (i / count) * math.pi * 2 + (rng.nextDouble() - 0.5) * 0.5;
    final dist = 16.0 + rng.nextDouble() * 78.0;
    final r = 10.0 + rng.nextDouble() * 22.0;
    return PackCircle(
      x: math.cos(angle) * dist,
      y: math.sin(angle) * dist,
      r: r,
    );
  });
}

bool _isBoundaryCircle(PackCircle enclosing, PackCircle circle) {
  final dx = circle.x - enclosing.x;
  final dy = circle.y - enclosing.y;
  final gap = (enclosing.r - (math.sqrt(dx * dx + dy * dy) + circle.r)).abs();
  return gap < 0.75;
}

List<Color> _circlePalette(int count) {
  final interp = interpolateSpectral.toUiColorInterpolator();
  return List<Color>.generate(
    count,
    (i) => interp(0.1 + 0.8 * (i / math.max(1, count - 1))),
    growable: false,
  );
}

/// Live miniature thumbnail for the `d3.packEnclose` gallery card.
class const PackEncloseThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [PackEncloseThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _PackEncloseThumbnailPainter(
        enclosingColor: scheme.primary,
        surfaceColor: scheme.surfaceContainerLowest,
      ),
    );
  }
}

class _PackEncloseThumbnailPainter({
  required final Color enclosingColor,
  required final Color surfaceColor,
}) extends CustomPainter {
  static final List<PackCircle> _circles = _generateCircles(10, 42);
  static final PackCircle? _enclosing = packEnclose(_circles);
  static final List<Color> _colors = _circlePalette(_circles.length);

  @override
  void paint(Canvas canvas, Size size) {
    final enc = _enclosing;
    if (enc == null || enc.r <= 0) return;

    final scale = (math.min(size.width, size.height) * 0.42) / enc.r;
    canvas
      ..save()
      ..translate(
        size.width / 2 - enc.x * scale,
        size.height / 2 - enc.y * scale,
      )
      ..drawCircle(
        Offset(enc.x * scale, enc.y * scale),
        enc.r * scale,
        Paint()..color = enclosingColor.withValues(alpha: 0.1),
      )
      ..drawCircle(
        Offset(enc.x * scale, enc.y * scale),
        enc.r * scale,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = enclosingColor
          ..strokeWidth = 1.6,
      );

    for (var i = 0; i < _circles.length; i++) {
      final c = _circles[i];
      final isSupport = _isBoundaryCircle(enc, c);
      final center = Offset(c.x * scale, c.y * scale);
      final r = c.r * scale;
      canvas
        ..drawCircle(
          center,
          r,
          Paint()
            ..color = _colors[i].withValues(alpha: isSupport ? 0.92 : 0.65),
        )
        ..drawCircle(
          center,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = isSupport ? enclosingColor : surfaceColor
            ..strokeWidth = isSupport ? 1.6 : 0.9,
        );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PackEncloseThumbnailPainter oldDelegate) =>
      enclosingColor != oldDelegate.enclosingColor ||
      surfaceColor != oldDelegate.surfaceColor;
}

/// Interactive `d3.packEnclose` minimum enclosing circle explorer
/// (`@d3/d3-packenclose`).
class const PackEnclosePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [PackEnclosePage].
  this;

  @override
  State<PackEnclosePage> createState() => _PackEnclosePageState();
}

class _PackEnclosePageState() extends State<PackEnclosePage> {
  int _circleCount = 12;
  int _seed = 7;
  bool _showTangents = true;
  late List<PackCircle> _circles = _generateCircles(_circleCount, _seed);
  late List<Color> _colors = _circlePalette(_circleCount);
  int? _draggingIndex;
  Offset _dragGrabOffset = Offset.zero;
  final ValueNotifier<int> _revision = ValueNotifier<int>(0);
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier<int?>(null);
  final d3fmt.NumberFormat _numFmt = d3fmt.format('.1f');

  @override
  void dispose() {
    _revision.dispose();
    _hoveredIndex.dispose();
    super.dispose();
  }

  void _regenerate({int? count}) {
    final nextCount = count ?? _circleCount;
    _seed += 1;
    setState(() {
      _circleCount = nextCount;
      _circles = _generateCircles(_circleCount, _seed);
      _colors = _circlePalette(_circleCount);
      _draggingIndex = null;
      _hoveredIndex.value = null;
    });
    _revision.value++;
  }

  int? _hitCircle(Offset local, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final wx = local.dx - cx;
    final wy = local.dy - cy;
    // Hit test top-most circle first.
    for (var i = _circles.length - 1; i >= 0; i--) {
      final c = _circles[i];
      final dx = wx - c.x;
      final dy = wy - c.y;
      if (dx * dx + dy * dy <= (c.r + 4) * (c.r + 4)) {
        return i;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 480,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.tonalIcon(
            onPressed: _regenerate,
            icon: const Icon(Icons.casino_outlined, size: 18),
            label: const Text('Randomize'),
          ),
          Text(
            'Circles',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final count in const [6, 12, 24])
            ChoiceChip(
              label: Text('$count'),
              selected: _circleCount == count,
              onSelected: (_) => _regenerate(count: count),
            ),
          FilterChip(
            label: const Text('Boundary tangents'),
            selected: _showTangents,
            onSelected: (v) => setState(() => _showTangents = v),
          ),
        ],
      ),
      readout: ListenableBuilder(
        listenable: Listenable.merge([_revision, _hoveredIndex]),
        builder: (context, _) {
          final enc = packEnclose(_circles);
          if (enc == null) {
            return const SizedBox.shrink();
          }
          var supportCount = 0;
          for (final c in _circles) {
            if (_isBoundaryCircle(enc, c)) supportCount++;
          }
          final activeIdx = _draggingIndex ?? _hoveredIndex.value;
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Enclosing circle',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                'r = ${_numFmt(enc.r)} px',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'center (${_numFmt(enc.x)}, ${_numFmt(enc.y)})  ·  '
                '$supportCount boundary support '
                '${supportCount == 1 ? 'circle' : 'circles'}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (activeIdx != null && activeIdx < _circles.length)
                Text(
                  'Circle #${activeIdx + 1} '
                  '(r = ${_numFmt(_circles[activeIdx].r)})',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.tertiary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final halfW = size.width / 2 - 24;
          final halfH = size.height / 2 - 24;

          return ListenableBuilder(
            listenable: _hoveredIndex,
            builder: (context, child) {
              final cursor = _draggingIndex != null
                  ? SystemMouseCursors.grabbing
                  : _hoveredIndex.value != null
                  ? SystemMouseCursors.grab
                  : SystemMouseCursors.basic;
              return MouseRegion(
                cursor: cursor,
                onHover: (e) {
                  if (_draggingIndex == null) {
                    _hoveredIndex.value = _hitCircle(e.localPosition, size);
                  }
                },
                onExit: (_) {
                  if (_draggingIndex == null) {
                    _hoveredIndex.value = null;
                  }
                },
                child: child,
              );
            },
            child: GestureDetector(
              onPanStart: (details) {
                final hit = _hitCircle(details.localPosition, size);
                if (hit == null) return;
                final c = _circles[hit];
                final wx = details.localPosition.dx - size.width / 2;
                final wy = details.localPosition.dy - size.height / 2;
                _draggingIndex = hit;
                _dragGrabOffset = Offset(wx - c.x, wy - c.y);
                _hoveredIndex.value = hit;
                _revision.value++;
              },
              onPanUpdate: (details) {
                final idx = _draggingIndex;
                if (idx == null) return;
                final c = _circles[idx];
                final wx =
                    details.localPosition.dx -
                    size.width / 2 -
                    _dragGrabOffset.dx;
                final wy =
                    details.localPosition.dy -
                    size.height / 2 -
                    _dragGrabOffset.dy;
                c
                  ..x = wx.clamp(-halfW + c.r, halfW - c.r)
                  ..y = wy.clamp(-halfH + c.r, halfH - c.r);
                _revision.value++;
              },
              onPanEnd: (_) {
                _draggingIndex = null;
                _revision.value++;
              },
              child: CustomPaint(
                size: size,
                painter: _PackEnclosePainter(
                  circles: _circles,
                  colors: _colors,
                  showTangents: _showTangents,
                  revision: _revision,
                  hoveredIndex: _hoveredIndex,
                  activeDragIndex: () => _draggingIndex,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Drag any circle to watch packEnclose (Matoušek–Sharir–Welzl) from '
          'flutter_d3_hierarchy_port recompute the exact smallest enclosing '
          'circle in real time. Highlighted rings mark the 1–3 boundary '
          'support circles that determine the minimum enclosure.',
    );
  }
}

class _PackEnclosePainter({
  required final List<PackCircle> circles,
  required final List<Color> colors,
  required final bool showTangents,
  required final ValueNotifier<int> revision,
  required final ValueNotifier<int?> hoveredIndex,
  required final int? Function() activeDragIndex,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: Listenable.merge([revision, hoveredIndex]));

  @override
  void paint(Canvas canvas, Size size) {
    final enc = packEnclose(circles);
    if (enc == null) return;

    final cx = size.width / 2;
    final cy = size.height / 2;

    canvas
      ..save()
      ..translate(cx, cy);

    // Subtle origin crosshair.
    final axisPaint = Paint()
      ..color = colorScheme.outlineVariant.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    canvas
      ..drawLine(Offset(-cx, 0), Offset(cx, 0), axisPaint)
      ..drawLine(Offset(0, -cy), Offset(0, cy), axisPaint);

    // Minimum enclosing circle fill & crisp border.
    final encCenter = Offset(enc.x, enc.y);
    canvas
      ..drawCircle(
        encCenter,
        enc.r,
        Paint()..color = colorScheme.primary.withValues(alpha: 0.08),
      )
      ..drawCircle(
        encCenter,
        enc.r,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = colorScheme.primary
          ..strokeWidth = 2.2,
      );

    // Enclosing center mark.
    final centerPaint = Paint()
      ..color = colorScheme.primary
      ..strokeWidth = 1.6;
    canvas
      ..drawLine(
        Offset(enc.x - 5, enc.y),
        Offset(enc.x + 5, enc.y),
        centerPaint,
      )
      ..drawLine(
        Offset(enc.x, enc.y - 5),
        Offset(enc.x, enc.y + 5),
        centerPaint,
      );

    final hovered = hoveredIndex.value;
    final dragging = activeDragIndex();

    // Draw individual circles and highlight boundary support circles.
    for (var i = 0; i < circles.length; i++) {
      final c = circles[i];
      final center = Offset(c.x, c.y);
      final isSupport = _isBoundaryCircle(enc, c);
      final isActive = dragging == i || hovered == i;
      final fillColor = colors[i % colors.length];

      if (showTangents && isSupport) {
        final dx = c.x - enc.x;
        final dy = c.y - enc.y;
        final d = math.sqrt(dx * dx + dy * dy);
        final tangentPoint = d > 1e-6
            ? Offset(enc.x + (dx / d) * enc.r, enc.y + (dy / d) * enc.r)
            : Offset(enc.x + enc.r, enc.y);
        canvas
          ..drawLine(
            encCenter,
            tangentPoint,
            Paint()
              ..color = colorScheme.primary.withValues(alpha: 0.45)
              ..strokeWidth = 1.3,
          )
          ..drawCircle(tangentPoint, 3.5, Paint()..color = colorScheme.primary);
      }

      canvas
        ..drawCircle(
          center,
          c.r,
          Paint()
            ..color = fillColor.withValues(
              alpha: isActive ? 0.95 : (isSupport ? 0.84 : 0.56),
            ),
        )
        ..drawCircle(
          center,
          c.r,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = isActive
                ? colorScheme.onSurface
                : isSupport
                ? colorScheme.primary
                : colorScheme.surfaceContainerLowest
            ..strokeWidth = isActive ? 2.4 : (isSupport ? 2.0 : 1.2),
        );

      // Subtle index label inside circles large enough to read.
      if (c.r >= 13) {
        final tp = TextPainter(
          text: TextSpan(
            text: '${i + 1}',
            style: const TextStyle(
              color: Color(0xFF111827),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(c.x - tp.width / 2, c.y - tp.height / 2));
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PackEnclosePainter oldDelegate) =>
      circles != oldDelegate.circles ||
      showTangents != oldDelegate.showTangents ||
      colorScheme != oldDelegate.colorScheme;
}
