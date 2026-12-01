// Original code, not ported from D3: Occlusion (@fil/occlusion).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _CityPoint(
  final String name,
  final double ux,
  final double uy,
  final double value,
  final int randomRank,
);

const List<String> _cityNames = [
  'Tokyo',
  'Delhi',
  'Shanghai',
  'São Paulo',
  'Mexico City',
  'Cairo',
  'Mumbai',
  'Beijing',
  'Dhaka',
  'Osaka',
  'New York',
  'Karachi',
  'Buenos Aires',
  'Chongqing',
  'Istanbul',
  'Kolkata',
  'Manila',
  'Lagos',
  'Rio',
  'Tianjin',
  'Kinshasa',
  'Guangzhou',
  'Los Angeles',
  'Moscow',
  'Shenzhen',
  'Lahore',
  'Bengaluru',
  'Paris',
  'Bogotá',
  'Jakarta',
  'Chennai',
  'Lima',
  'Bangkok',
  'Seoul',
  'Nagoya',
  'Hyderabad',
  'London',
  'Tehran',
  'Chicago',
  'Chengdu',
  'Nanjing',
  'Wuhan',
  'Ho Chi Minh',
  'Luanda',
  'Ahmedabad',
  'Kuala Lumpur',
  'Xi’an',
  'Hong Kong',
  'Dongguan',
  'Hangzhou',
  'Foshan',
  'Shenyang',
  'Riyadh',
  'Baghdad',
  'Santiago',
  'Surat',
  'Madrid',
  'Suzhou',
  'Pune',
  'Harbin',
  'Houston',
  'Dallas',
  'Toronto',
  'Dar es Salaam',
  'Miami',
  'Belo Horizonte',
  'Singapore',
  'Philadelphia',
  'Atlanta',
  'Fukuoka',
  'Khartoum',
  'Barcelona',
  'Johannesburg',
  'St. Petersburg',
  'Qingdao',
  'Dalian',
  'Washington',
  'Yangon',
  'Alexandria',
  'Jinan',
  'Guadalajara',
  'Zurich',
  'Vienna',
  'Lisbon',
  'Prague',
];

List<_CityPoint> _generateCities() {
  final rng = randomLcg(0.918273);
  final gx = randomNormal.source(rng)(0.5, 0.21);
  final gy = randomNormal.source(rng)(0.5, 0.21);
  final ranks = List<int>.generate(_cityNames.length, (i) => i);
  // Deterministic Fisher-Yates shuffle for Random priority mode.
  for (var i = ranks.length - 1; i > 0; i--) {
    final j = (rng() * (i + 1)).floor();
    final tmp = ranks[i];
    ranks[i] = ranks[j];
    ranks[j] = tmp;
  }

  return [
    for (var i = 0; i < _cityNames.length; i++)
      _CityPoint(
        _cityNames[i],
        gx().clamp(0.06, 0.94),
        gy().clamp(0.08, 0.92),
        1.0 - (i / _cityNames.length),
        ranks[i],
      ),
  ];
}

final List<_CityPoint> _cities = _generateCities();

enum _OcclusionPriority(final String label) {
  byValue('By value'),
  random('Random'),
  hoverProximity('Hover proximity'),
}

/// Live miniature thumbnail for the Occlusion gallery card.
class const OcclusionThumbnail({super.key}) extends StatelessWidget {
  /// Creates an [OcclusionThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _OcclusionPainter(
        priority: _OcclusionPriority.byValue,
        revealOccluded: true,
        padding: 3,
        pointer: null,
        visibleCount: null,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Interactive priority-ordered label occlusion (`@fil/occlusion`).
class const OcclusionPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates an [OcclusionPage].
  this;

  @override
  State<OcclusionPage> createState() => _OcclusionPageState();
}

class _OcclusionPageState() extends State<OcclusionPage> {
  _OcclusionPriority _priority = _OcclusionPriority.byValue;
  bool _revealOccluded = true;
  double _padding = 4;
  final ValueNotifier<Offset?> _pointer = ValueNotifier<Offset?>(null);
  final ValueNotifier<int> _visibleCount = ValueNotifier<int>(0);

  @override
  void dispose() {
    _pointer.dispose();
    _visibleCount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Priority',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final p in _OcclusionPriority.values)
            ChoiceChip(
              label: Text(p.label),
              selected: _priority == p,
              onSelected: (_) => setState(() => _priority = p),
            ),
          FilterChip(
            label: const Text('Reveal occluded'),
            selected: _revealOccluded,
            onSelected: (v) => setState(() => _revealOccluded = v),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Pad',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(
                width: 100,
                child: Slider(
                  value: _padding,
                  max: 12,
                  divisions: 12,
                  onChanged: (v) => setState(() => _padding = v),
                ),
              ),
              Text(
                '${_padding.round()}px',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(fontFamily: 'monospace'),
              ),
            ],
          ),
        ],
      ),
      readout: ValueListenableBuilder<int>(
        valueListenable: _visibleCount,
        builder: (context, visible, _) {
          final occluded = _cities.length - visible;
          final hint = _priority == _OcclusionPriority.hoverProximity
              ? 'Move pointer to dynamically promote nearby labels.'
              : 'Switch to Hover proximity to elevate labels near cursor.';
          return Text(
            'Visible: $visible / ${_cities.length} · '
            'Occluded: $occluded · $hint',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: MouseRegion(
        onHover: (e) => _pointer.value = e.localPosition,
        onExit: (_) => _pointer.value = null,
        child: GestureDetector(
          onTapDown: (d) => _pointer.value = d.localPosition,
          onPanUpdate: (d) => _pointer.value = d.localPosition,
          child: CustomPaint(
            painter: _OcclusionPainter(
              priority: _priority,
              revealOccluded: _revealOccluded,
              padding: _padding,
              pointer: _pointer,
              visibleCount: _visibleCount,
              colorScheme: scheme,
              compact: false,
            ),
          ),
        ),
      ),
      notes:
          'Built with greedy priority-ordered bounding-box occlusion, '
          'flutter_d3_random_port, and flutter_d3_scale_chromatic_port '
          '(interpolateViridis).',
    );
  }
}

class _OcclusionPainter({
  required final _OcclusionPriority priority,
  required final bool revealOccluded,
  required final double padding,
  required final ValueNotifier<Offset?>? pointer,
  required final ValueNotifier<int>? visibleCount,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  this : super(repaint: pointer);

  static final Color Function(double) _colorScale = interpolateViridis
      .toUiColorInterpolator();

  /// Laid-out labels and ghost labels by city index, kept across repaints and
  /// page visits: the text of a city never changes, only its placement.
  static final Map<int, TextPainter> _labels = {};
  static final Map<int, TextPainter> _ghosts = {};
  static Color? _labelColor;

  static void _syncLabelColor(Color color) {
    if (_labelColor == color) return;
    _labelColor = color;
    // Not disposed: a recorded picture may still draw an old paragraph.
    _labels.clear();
    _ghosts.clear();
  }

  static double _fontSize(_CityPoint c) => 10.5 + c.value * 2.5;

  static TextPainter _label(int idx, Color color) =>
      _labels[idx] ??= TextPainter(
        text: TextSpan(
          text: _cities[idx].name,
          style: TextStyle(
            color: color,
            fontSize: _fontSize(_cities[idx]),
            fontWeight: _cities[idx].value > 0.7
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  static TextPainter _ghost(int idx, Color color) =>
      _ghosts[idx] ??= TextPainter(
        text: TextSpan(
          text: _cities[idx].name,
          style: TextStyle(
            color: color.withValues(alpha: 0.16),
            fontSize: _fontSize(_cities[idx]),
            fontWeight: FontWeight.w400,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final padX = compact ? 10.0 : 28.0;
    final padY = compact ? 10.0 : 24.0;
    final w = math.max<double>(20, size.width - padX * 2);
    final h = math.max<double>(20, size.height - padY * 2);
    final cursor = pointer?.value;

    final indices = List<int>.generate(_cities.length, (i) => i);
    switch (priority) {
      case _OcclusionPriority.byValue:
        indices.sort((a, b) => _cities[b].value.compareTo(_cities[a].value));
      case _OcclusionPriority.random:
        indices.sort(
          (a, b) => _cities[a].randomRank.compareTo(_cities[b].randomRank),
        );
      case _OcclusionPriority.hoverProximity:
        final cx = cursor?.dx ?? (size.width * 0.5);
        final cy = cursor?.dy ?? (size.height * 0.5);
        indices.sort((a, b) {
          final ax = padX + _cities[a].ux * w - cx;
          final ay = padY + _cities[a].uy * h - cy;
          final bx = padX + _cities[b].ux * w - cx;
          final by = padY + _cities[b].uy * h - cy;
          return (ax * ax + ay * ay).compareTo(bx * bx + by * by);
        });
    }

    if (priority == _OcclusionPriority.hoverProximity &&
        cursor != null &&
        !compact) {
      canvas
        ..drawCircle(
          cursor,
          56,
          Paint()
            ..color = colorScheme.primary.withValues(alpha: 0.07)
            ..style = PaintingStyle.fill,
        )
        ..drawCircle(
          cursor,
          56,
          Paint()
            ..color = colorScheme.primary.withValues(alpha: 0.25)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0,
        );
    }

    if (!compact) _syncLabelColor(colorScheme.onSurface);
    final acceptedRects = <Rect>[];
    final acceptedDraws = <(TextPainter, Offset, Rect, Color)>[];
    final occludedDraws = <(TextPainter, Offset, Rect)>[];

    final limit = compact ? 36 : _cities.length;
    for (var rank = 0; rank < limit; rank++) {
      final idx = indices[rank];
      final c = _cities[idx];
      final px = padX + c.ux * w;
      final py = padY + c.uy * h;
      final dotColor = _colorScale(0.15 + c.value * 0.78);

      // Draw anchor dot for every point.
      canvas.drawCircle(
        Offset(px, py),
        compact ? 1.8 : (2.2 + c.value * 2.2),
        Paint()..color = dotColor.withValues(alpha: 0.75),
      );

      if (compact) {
        final box = Rect.fromLTWH(px + 3, py - 4, 24, 8);
        final padded = box.inflate(padding * 0.5);
        var collides = false;
        for (final r in acceptedRects) {
          if (r.overlaps(padded)) {
            collides = true;
            break;
          }
        }
        if (!collides) {
          acceptedRects.add(padded);
          canvas.drawRRect(
            RRect.fromRectAndRadius(box, const Radius.circular(2)),
            Paint()..color = colorScheme.onSurface.withValues(alpha: 0.65),
          );
        } else if (revealOccluded) {
          canvas.drawRect(
            box,
            Paint()
              ..color = colorScheme.outlineVariant.withValues(alpha: 0.4)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.6,
          );
        }
        continue;
      }

      final tp = _label(idx, colorScheme.onSurface);

      final lx = (px + 6).clamp(padX, size.width - padX - tp.width);
      final ly = (py - tp.height / 2).clamp(
        padY,
        size.height - padY - tp.height,
      );
      final box = Rect.fromLTWH(lx, ly, tp.width, tp.height);
      final padded = box.inflate(padding);

      var collides = false;
      for (final other in acceptedRects) {
        if (other.overlaps(padded)) {
          collides = true;
          break;
        }
      }

      if (!collides) {
        acceptedRects.add(padded);
        acceptedDraws.add((tp, Offset(lx, ly), box, dotColor));
      } else if (revealOccluded) {
        occludedDraws.add((
          _ghost(idx, colorScheme.onSurface),
          Offset(lx, ly),
          box,
        ));
      }
    }

    // Paint ghosted occluded labels underneath accepted labels.
    if (revealOccluded && !compact) {
      final ghostStroke = Paint()
        ..color = colorScheme.outlineVariant.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7;
      for (final (tp, offset, box) in occludedDraws) {
        canvas.drawRect(box.inflate(1), ghostStroke);
        tp.paint(canvas, offset);
      }
    }

    // Paint accepted labels cleanly on top.
    for (final (tp, offset, box, _) in acceptedDraws) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(box.inflate(2), const Radius.circular(3)),
        Paint()
          ..color = colorScheme.surfaceContainerLowest.withValues(alpha: 0.85),
      );
      tp.paint(canvas, offset);
    }

    if (visibleCount != null && !compact) {
      final count = acceptedDraws.length;
      if (visibleCount!.value != count) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          visibleCount!.value = count;
        });
      }
    }
  }

  @override
  bool shouldRepaint(covariant _OcclusionPainter oldDelegate) =>
      priority != oldDelegate.priority ||
      revealOccluded != oldDelegate.revealOccluded ||
      padding != oldDelegate.padding ||
      colorScheme != oldDelegate.colorScheme;
}
