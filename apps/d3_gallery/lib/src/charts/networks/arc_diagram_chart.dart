// Original code, not ported from D3: Arc diagram (@d3/arc-diagram).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart' as d3scale;
import 'package:material_ui/material_ui.dart';

enum _ArcSort(final String label) {
  group('By group'),
  name('By name'),
  degree('By degree'),
}

enum _ArcOrientation(final String label) {
  vertical('Vertical'),
  horizontal('Horizontal'),
}

final class const _Character(final String name, final int group);

final class const _CoOccurrence(
  final String source,
  final String target,
  final int value,
);

const List<String> _groupLabels = [
  'Digne',
  'Valjean & Fantine',
  'Thénardier',
  'Paris Police',
  'Pontmercy',
  'Les Amis de l’ABC',
];

const List<_Character> _characters = [
  _Character('Myriel', 0),
  _Character('Mlle Baptistine', 0),
  _Character('Mme Magloire', 0),
  _Character('Valjean', 1),
  _Character('Fantine', 1),
  _Character('Cosette', 1),
  _Character('Fauchelevent', 1),
  _Character('Simplice', 1),
  _Character('Champmathieu', 1),
  _Character('Bamatabois', 1),
  _Character('Thénardier', 2),
  _Character('Mme Thénardier', 2),
  _Character('Éponine', 2),
  _Character('Babet', 2),
  _Character('Gueulemer', 2),
  _Character('Claquesous', 2),
  _Character('Montparnasse', 2),
  _Character('Javert', 3),
  _Character('Marius', 4),
  _Character('Gillenormand', 4),
  _Character('Mabeuf', 4),
  _Character('Enjolras', 5),
  _Character('Combeferre', 5),
  _Character('Courfeyrac', 5),
  _Character('Bossuet', 5),
  _Character('Gavroche', 5),
  _Character('Grantaire', 5),
  _Character('Bahorel', 5),
];

const List<_CoOccurrence> _coOccurrences = [
  _CoOccurrence('Myriel', 'Mlle Baptistine', 8),
  _CoOccurrence('Myriel', 'Mme Magloire', 10),
  _CoOccurrence('Mlle Baptistine', 'Mme Magloire', 6),
  _CoOccurrence('Valjean', 'Myriel', 5),
  _CoOccurrence('Valjean', 'Mlle Baptistine', 3),
  _CoOccurrence('Valjean', 'Mme Magloire', 3),
  _CoOccurrence('Valjean', 'Fantine', 9),
  _CoOccurrence('Valjean', 'Cosette', 31),
  _CoOccurrence('Valjean', 'Javert', 17),
  _CoOccurrence('Valjean', 'Fauchelevent', 8),
  _CoOccurrence('Valjean', 'Simplice', 3),
  _CoOccurrence('Valjean', 'Champmathieu', 3),
  _CoOccurrence('Valjean', 'Bamatabois', 2),
  _CoOccurrence('Valjean', 'Thénardier', 12),
  _CoOccurrence('Valjean', 'Mme Thénardier', 4),
  _CoOccurrence('Valjean', 'Marius', 19),
  _CoOccurrence('Valjean', 'Enjolras', 4),
  _CoOccurrence('Valjean', 'Gavroche', 1),
  _CoOccurrence('Fantine', 'Javert', 5),
  _CoOccurrence('Fantine', 'Simplice', 2),
  _CoOccurrence('Fantine', 'Bamatabois', 1),
  _CoOccurrence('Fantine', 'Thénardier', 1),
  _CoOccurrence('Fantine', 'Mme Thénardier', 2),
  _CoOccurrence('Cosette', 'Javert', 1),
  _CoOccurrence('Cosette', 'Thénardier', 1),
  _CoOccurrence('Cosette', 'Mme Thénardier', 4),
  _CoOccurrence('Cosette', 'Marius', 21),
  _CoOccurrence('Cosette', 'Gillenormand', 3),
  _CoOccurrence('Javert', 'Simplice', 1),
  _CoOccurrence('Javert', 'Bamatabois', 1),
  _CoOccurrence('Javert', 'Thénardier', 5),
  _CoOccurrence('Javert', 'Enjolras', 6),
  _CoOccurrence('Javert', 'Gavroche', 1),
  _CoOccurrence('Thénardier', 'Mme Thénardier', 13),
  _CoOccurrence('Thénardier', 'Éponine', 5),
  _CoOccurrence('Thénardier', 'Marius', 2),
  _CoOccurrence('Thénardier', 'Babet', 6),
  _CoOccurrence('Thénardier', 'Gueulemer', 5),
  _CoOccurrence('Thénardier', 'Claquesous', 4),
  _CoOccurrence('Thénardier', 'Montparnasse', 1),
  _CoOccurrence('Mme Thénardier', 'Éponine', 4),
  _CoOccurrence('Éponine', 'Marius', 5),
  _CoOccurrence('Éponine', 'Babet', 1),
  _CoOccurrence('Éponine', 'Montparnasse', 1),
  _CoOccurrence('Babet', 'Gueulemer', 6),
  _CoOccurrence('Babet', 'Claquesous', 4),
  _CoOccurrence('Babet', 'Montparnasse', 2),
  _CoOccurrence('Gueulemer', 'Claquesous', 4),
  _CoOccurrence('Gueulemer', 'Montparnasse', 2),
  _CoOccurrence('Claquesous', 'Montparnasse', 2),
  _CoOccurrence('Marius', 'Gillenormand', 12),
  _CoOccurrence('Marius', 'Mabeuf', 2),
  _CoOccurrence('Marius', 'Enjolras', 7),
  _CoOccurrence('Marius', 'Combeferre', 5),
  _CoOccurrence('Marius', 'Courfeyrac', 9),
  _CoOccurrence('Marius', 'Bossuet', 5),
  _CoOccurrence('Marius', 'Gavroche', 4),
  _CoOccurrence('Mabeuf', 'Enjolras', 1),
  _CoOccurrence('Mabeuf', 'Courfeyrac', 2),
  _CoOccurrence('Mabeuf', 'Gavroche', 1),
  _CoOccurrence('Enjolras', 'Combeferre', 15),
  _CoOccurrence('Enjolras', 'Courfeyrac', 17),
  _CoOccurrence('Enjolras', 'Bossuet', 10),
  _CoOccurrence('Enjolras', 'Gavroche', 7),
  _CoOccurrence('Enjolras', 'Grantaire', 3),
  _CoOccurrence('Enjolras', 'Bahorel', 4),
  _CoOccurrence('Combeferre', 'Courfeyrac', 13),
  _CoOccurrence('Combeferre', 'Bossuet', 9),
  _CoOccurrence('Combeferre', 'Gavroche', 6),
  _CoOccurrence('Combeferre', 'Bahorel', 5),
  _CoOccurrence('Courfeyrac', 'Bossuet', 12),
  _CoOccurrence('Courfeyrac', 'Gavroche', 7),
  _CoOccurrence('Courfeyrac', 'Grantaire', 2),
  _CoOccurrence('Courfeyrac', 'Bahorel', 6),
  _CoOccurrence('Bossuet', 'Gavroche', 5),
  _CoOccurrence('Bossuet', 'Grantaire', 3),
  _CoOccurrence('Bossuet', 'Bahorel', 4),
  _CoOccurrence('Gavroche', 'Grantaire', 1),
  _CoOccurrence('Gavroche', 'Bahorel', 5),
];

Map<String, int> _computeDegrees() {
  final deg = <String, int>{for (final c in _characters) c.name: 0};
  for (final l in _coOccurrences) {
    deg[l.source] = (deg[l.source] ?? 0) + 1;
    deg[l.target] = (deg[l.target] ?? 0) + 1;
  }
  return deg;
}

List<_Character> _sortedCharacters(_ArcSort sort, Map<String, int> degrees) {
  final list = List<_Character>.of(_characters);
  switch (sort) {
    case _ArcSort.group:
      list.sort((a, b) {
        final g = a.group.compareTo(b.group);
        return g != 0 ? g : a.name.compareTo(b.name);
      });
    case _ArcSort.name:
      list.sort((a, b) => a.name.compareTo(b.name));
    case _ArcSort.degree:
      list.sort((a, b) {
        final d = (degrees[b.name] ?? 0).compareTo(degrees[a.name] ?? 0);
        return d != 0 ? d : a.name.compareTo(b.name);
      });
  }
  return list;
}

/// Static miniature thumbnail for the Arc diagram gallery card.
class const ArcDiagramThumbnail({super.key}) extends StatelessWidget {
  /// Creates an [ArcDiagramThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ArcThumbnailPainter(mutedColor: scheme.outlineVariant),
    );
  }
}

class _ArcThumbnailPainter({required final Color mutedColor})
    extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final degrees = _computeDegrees();
    final ordered = _sortedCharacters(_ArcSort.group, degrees);
    final byName = {for (final c in ordered) c.name: c};
    final baselineY = size.height * 0.82;
    final xScale = d3scale.scalePoint<String>(
      domain: [for (final c in ordered) c.name],
      range: [12, size.width - 12],
    );

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    for (final l in _coOccurrences) {
      final x1 = xScale(l.source);
      final x2 = xScale(l.target);
      if (x1 == null || x2 == null) continue;
      final left = math.min(x1, x2);
      final right = math.max(x1, x2);
      final radius = (right - left) * 0.5;
      final src = byName[l.source]!;
      final dst = byName[l.target]!;
      arcPaint.color = src.group == dst.group
          ? _palette[src.group % _palette.length].withValues(alpha: 0.55)
          : mutedColor.withValues(alpha: 0.55);
      final rect = Rect.fromCircle(
        center: Offset((left + right) * 0.5, baselineY),
        radius: radius,
      );
      canvas.drawArc(rect, math.pi, math.pi, false, arcPaint);
    }

    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (final c in ordered) {
      final x = xScale(c.name)!;
      dotPaint.color = _palette[c.group % _palette.length];
      canvas.drawCircle(Offset(x, baselineY), 2.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ArcThumbnailPainter oldDelegate) =>
      mutedColor != oldDelegate.mutedColor;
}

/// Interactive Arc diagram (`@d3/arc-diagram`).
class const ArcDiagramPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates an [ArcDiagramPage].
  this;

  @override
  State<ArcDiagramPage> createState() => _ArcDiagramPageState();
}

class _ArcDiagramPageState() extends State<ArcDiagramPage> {
  final Map<String, int> _degrees = _computeDegrees();
  _ArcSort _sort = _ArcSort.group;
  _ArcOrientation _orientation = _ArcOrientation.vertical;
  String? _hoveredName;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ordered = _sortedCharacters(_sort, _degrees);
    final byName = {for (final c in ordered) c.name: c};

    String readoutText;
    if (_hoveredName case final name?) {
      final ch = byName[name]!;
      final neighbors = <String>[];
      var totalWeight = 0;
      for (final l in _coOccurrences) {
        if (l.source == name) {
          neighbors.add(l.target);
          totalWeight += l.value;
        } else if (l.target == name) {
          neighbors.add(l.source);
          totalWeight += l.value;
        }
      }
      final preview = neighbors.take(5).join(', ');
      final suffix = neighbors.length > 5
          ? ' +${neighbors.length - 5} more'
          : '';
      readoutText =
          '$name (${_groupLabels[ch.group]}) · ${neighbors.length} links '
          '(weight $totalWeight): $preview$suffix';
    } else {
      readoutText =
          'Hover any character to highlight co-occurrence arcs across '
          'Les Misérables (${ordered.length} characters · '
          '${_coOccurrences.length} links).';
    }

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: _orientation == _ArcOrientation.vertical ? 560 : 440,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SegmentedButton<_ArcSort>(
            segments: [
              for (final s in _ArcSort.values)
                ButtonSegment<_ArcSort>(value: s, label: Text(s.label)),
            ],
            selected: {_sort},
            onSelectionChanged: (v) => setState(() => _sort = v.first),
          ),
          SegmentedButton<_ArcOrientation>(
            segments: [
              for (final o in _ArcOrientation.values)
                ButtonSegment<_ArcOrientation>(value: o, label: Text(o.label)),
            ],
            selected: {_orientation},
            onSelectionChanged: (v) => setState(() => _orientation = v.first),
          ),
        ],
      ),
      readout: Text(
        readoutText,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: scheme.onSurfaceVariant),
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return MouseRegion(
            onHover: (event) =>
                _updateHover(event.localPosition, size, ordered),
            onExit: (_) {
              if (_hoveredName != null) {
                setState(() => _hoveredName = null);
              }
            },
            child: GestureDetector(
              onTapDown: (details) =>
                  _updateHover(details.localPosition, size, ordered),
              child: CustomPaint(
                size: size,
                painter: _ArcDiagramPainter(
                  ordered: ordered,
                  byName: byName,
                  orientation: _orientation,
                  hoveredName: _hoveredName,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Positions characters along a discrete axis via '
          'flutter_d3_scale_port (scalePoint) and connects co-occurrences '
          'with semicircular arcs whose color reflects shared group '
          'membership.',
    );
  }

  void _updateHover(Offset local, Size size, List<_Character> ordered) {
    final String? hit;
    if (_orientation == _ArcOrientation.vertical) {
      final yScale = d3scale.scalePoint<String>(
        domain: [for (final c in ordered) c.name],
        range: [22, size.height - 22],
      );
      String? nearest;
      var bestDist = 14.0;
      for (final c in ordered) {
        final y = yScale(c.name)!;
        final d = (local.dy - y).abs();
        if (d < bestDist) {
          bestDist = d;
          nearest = c.name;
        }
      }
      hit = nearest;
    } else {
      final xScale = d3scale.scalePoint<String>(
        domain: [for (final c in ordered) c.name],
        range: [34, size.width - 34],
      );
      String? nearest;
      var bestDist = 18.0;
      for (final c in ordered) {
        final x = xScale(c.name)!;
        final d = (local.dx - x).abs();
        if (d < bestDist) {
          bestDist = d;
          nearest = c.name;
        }
      }
      hit = nearest;
    }
    if (hit != _hoveredName) {
      setState(() => _hoveredName = hit);
    }
  }
}

class _ArcDiagramPainter({
  required final List<_Character> ordered,
  required final Map<String, _Character> byName,
  required final _ArcOrientation orientation,
  required final String? hoveredName,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    final neighbors = <String>{};
    if (hoveredName != null) {
      neighbors.add(hoveredName!);
      for (final l in _coOccurrences) {
        if (l.source == hoveredName) neighbors.add(l.target);
        if (l.target == hoveredName) neighbors.add(l.source);
      }
    }

    if (orientation == _ArcOrientation.vertical) {
      _paintVertical(canvas, size, neighbors);
    } else {
      _paintHorizontal(canvas, size, neighbors);
    }
  }

  void _paintVertical(Canvas canvas, Size size, Set<String> neighbors) {
    const axisX = 142.0;
    final yScale = d3scale.scalePoint<String>(
      domain: [for (final c in ordered) c.name],
      range: [22, size.height - 22],
    );
    final maxArcRadius = math.max<double>(40, size.width - axisX - 24);
    final spanY = math.max<double>(1, size.height - 44);

    // Draw background arcs first, then highlighted arcs on top.
    for (final pass in [false, true]) {
      for (final l in _coOccurrences) {
        final isIncident =
            hoveredName != null &&
            (l.source == hoveredName || l.target == hoveredName);
        if (isIncident != pass) continue;
        final y1 = yScale(l.source);
        final y2 = yScale(l.target);
        if (y1 == null || y2 == null) continue;
        final top = math.min(y1, y2);
        final bottom = math.max(y1, y2);
        final halfDy = (bottom - top) * 0.5;
        final rx = math.min(halfDy, maxArcRadius * (halfDy / (spanY * 0.5)));

        final src = byName[l.source]!;
        final dst = byName[l.target]!;
        final Color baseColor;
        if (isIncident) {
          final activeChar = byName[hoveredName!]!;
          baseColor = _palette[activeChar.group % _palette.length];
        } else if (src.group == dst.group) {
          baseColor = _palette[src.group % _palette.length];
        } else {
          baseColor = colorScheme.onSurfaceVariant;
        }

        final alpha = hoveredName == null
            ? (src.group == dst.group ? 0.55 : 0.28)
            : (isIncident ? 0.88 : 0.08);
        final strokeW = isIncident
            ? 1.5 + math.min<double>(3, l.value * 0.14)
            : 0.9 + math.min<double>(1.8, l.value * 0.08);

        final rect = Rect.fromLTRB(axisX - rx, top, axisX + rx, bottom);
        canvas.drawArc(
          rect,
          -math.pi / 2,
          math.pi,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeW
            ..color = baseColor.withValues(alpha: alpha),
        );
      }
    }

    // Nodes and labels along the vertical axis.
    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (final c in ordered) {
      final y = yScale(c.name)!;
      final isFocus = c.name == hoveredName;
      final isLinked = hoveredName == null || neighbors.contains(c.name);
      final color = _palette[c.group % _palette.length];
      dotPaint.color = color.withValues(alpha: isLinked ? 1 : 0.25);
      canvas.drawCircle(Offset(axisX, y), isFocus ? 5.2 : 3.6, dotPaint);

      final tp = TextPainter(
        text: TextSpan(
          text: c.name,
          style: TextStyle(
            color: isFocus
                ? color
                : colorScheme.onSurface.withValues(
                    alpha: isLinked ? 0.9 : 0.28,
                  ),
            fontSize: isFocus ? 12 : 11,
            fontWeight: isFocus
                ? FontWeight.w700
                : (hoveredName != null && isLinked
                      ? FontWeight.w600
                      : FontWeight.w400),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(axisX - 10 - tp.width, y - tp.height / 2));
    }
  }

  void _paintHorizontal(Canvas canvas, Size size, Set<String> neighbors) {
    final baselineY = size.height - 104;
    final xScale = d3scale.scalePoint<String>(
      domain: [for (final c in ordered) c.name],
      range: [34, size.width - 34],
    );
    final maxArcHeight = math.max<double>(40, baselineY - 18);
    final spanX = math.max<double>(1, size.width - 68);

    for (final pass in [false, true]) {
      for (final l in _coOccurrences) {
        final isIncident =
            hoveredName != null &&
            (l.source == hoveredName || l.target == hoveredName);
        if (isIncident != pass) continue;
        final x1 = xScale(l.source);
        final x2 = xScale(l.target);
        if (x1 == null || x2 == null) continue;
        final left = math.min(x1, x2);
        final right = math.max(x1, x2);
        final halfDx = (right - left) * 0.5;
        final ry = math.min(halfDx, maxArcHeight * (halfDx / (spanX * 0.5)));

        final src = byName[l.source]!;
        final dst = byName[l.target]!;
        final Color baseColor;
        if (isIncident) {
          final activeChar = byName[hoveredName!]!;
          baseColor = _palette[activeChar.group % _palette.length];
        } else if (src.group == dst.group) {
          baseColor = _palette[src.group % _palette.length];
        } else {
          baseColor = colorScheme.onSurfaceVariant;
        }

        final alpha = hoveredName == null
            ? (src.group == dst.group ? 0.55 : 0.28)
            : (isIncident ? 0.88 : 0.08);
        final strokeW = isIncident
            ? 1.5 + math.min<double>(3, l.value * 0.14)
            : 0.9 + math.min<double>(1.8, l.value * 0.08);

        final rect = Rect.fromLTRB(left, baselineY - ry, right, baselineY + ry);
        canvas.drawArc(
          rect,
          math.pi,
          math.pi,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeW
            ..color = baseColor.withValues(alpha: alpha),
        );
      }
    }

    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (final c in ordered) {
      final x = xScale(c.name)!;
      final isFocus = c.name == hoveredName;
      final isLinked = hoveredName == null || neighbors.contains(c.name);
      final color = _palette[c.group % _palette.length];
      dotPaint.color = color.withValues(alpha: isLinked ? 1 : 0.25);
      canvas.drawCircle(Offset(x, baselineY), isFocus ? 5.2 : 3.6, dotPaint);

      final tp = TextPainter(
        text: TextSpan(
          text: c.name,
          style: TextStyle(
            color: isFocus
                ? color
                : colorScheme.onSurface.withValues(
                    alpha: isLinked ? 0.9 : 0.28,
                  ),
            fontSize: isFocus ? 11.5 : 10.5,
            fontWeight: isFocus ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas
        ..save()
        ..translate(x, baselineY + 10)
        ..rotate(math.pi / 4);
      tp.paint(canvas, Offset(0, -tp.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ArcDiagramPainter oldDelegate) =>
      ordered != oldDelegate.ordered ||
      orientation != oldDelegate.orientation ||
      hoveredName != oldDelegate.hoveredName ||
      colorScheme != oldDelegate.colorScheme;
}
