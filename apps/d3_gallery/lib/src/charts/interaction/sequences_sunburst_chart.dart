// Original code, not ported from D3: Sequences sunburst (@kerryrodden/sequences-sunburst).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart'
    as d3h;
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart';

const Map<String, Color> _stepColors = <String, Color>{
  'home': Color(0xFF5D85C6),
  'product': Color(0xFF7B615C),
  'search': Color(0xFFDE783B),
  'account': Color(0xFF6AB975),
  'other': Color(0xFFA173D1),
  'end': Color(0xFFBBBBBB),
};

const List<String> _stepOrder = <String>[
  'home',
  'product',
  'search',
  'account',
  'other',
  'end',
];

final class _SeqDatum(final String name, {var double ownValue = 0})
    implements d3h.HierarchyDatum<_SeqDatum> {
  final List<_SeqDatum> childList = <_SeqDatum>[];

  @override
  Iterable<_SeqDatum>? get children => childList.isEmpty ? null : childList;
}

/// Canonical clickstream visit sequences inspired by Kerry Rodden's
/// `@kerryrodden/sequences-sunburst`.
const List<(String, double)> _rawSequences = <(String, double)>[
  ('home-product-product-end', 1840),
  ('home-product-search-product-end', 1290),
  ('home-product-account-end', 940),
  ('home-product-end', 1520),
  ('home-search-product-product-end', 1110),
  ('home-search-product-account-end', 820),
  ('home-search-product-end', 980),
  ('home-search-search-product-end', 540),
  ('home-search-end', 690),
  ('home-account-product-end', 610),
  ('home-account-account-end', 420),
  ('home-account-end', 760),
  ('home-other-product-end', 390),
  ('home-other-end', 480),
  ('home-end', 1160),
  ('product-product-product-end', 960),
  ('product-product-account-end', 710),
  ('product-product-end', 1080),
  ('product-search-product-end', 640),
  ('product-search-end', 450),
  ('product-account-end', 530),
  ('product-other-end', 310),
  ('product-end', 890),
  ('search-product-product-end', 880),
  ('search-product-account-end', 620),
  ('search-product-end', 1040),
  ('search-search-product-end', 590),
  ('search-other-product-end', 360),
  ('search-end', 720),
  ('account-product-product-end', 460),
  ('account-product-end', 580),
  ('account-account-end', 370),
  ('account-other-end', 290),
  ('account-end', 640),
  ('other-home-product-end', 420),
  ('other-search-product-end', 350),
  ('other-product-end', 410),
  ('other-end', 510),
];

d3h.HierarchyRectangularNode<_SeqDatum> _buildPartition() {
  final root = _SeqDatum('root');
  for (final (pathStr, count) in _rawSequences) {
    final parts = pathStr.split('-');
    var current = root;
    for (var i = 0; i < parts.length; i++) {
      final part = parts[i];
      if (i == parts.length - 1) {
        current.childList.add(_SeqDatum(part, ownValue: count));
      } else {
        _SeqDatum? found;
        for (final c in current.childList) {
          if (c.name == part && c.ownValue == 0) {
            found = c;
            break;
          }
        }
        if (found == null) {
          found = _SeqDatum(part);
          current.childList.add(found);
        }
        current = found;
      }
    }
  }
  final h = d3h.hierarchy<_SeqDatum>(root)
    ..sum((d) => d.ownValue)
    ..sort((a, b) => (b.value ?? 0).compareTo(a.value ?? 0));
  return d3h.partition<_SeqDatum>(size: const (2 * math.pi, 1.0))(h);
}

final d3h.HierarchyRectangularNode<_SeqDatum> _partitionRoot =
    _buildPartition();
final List<d3h.HierarchyRectangularNode<_SeqDatum>> _partitionNodes =
    _partitionRoot
        .descendants()
        .where((n) => n.depth > 0 && (n.x1 - n.x0) > 0.005)
        .toList(growable: false);

/// Live miniature thumbnail for the Sequences sunburst gallery card.
class const SequencesSunburstThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [SequencesSunburstThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _SequencesThumbPainter(
        strokeColor: scheme.surfaceContainerLowest,
      ),
    );
  }
}

class _SequencesThumbPainter({required final Color strokeColor})
    extends CustomPainter {
  /// One arc path per step color, for the last thumbnail radius.
  static final Map<double, Map<Color, Path>> _pathsByRadius = {};

  static Map<Color, Path> _pathsFor(double radius) {
    final cached = _pathsByRadius[radius];
    if (cached != null) return cached;
    final arcGen = arc<d3h.HierarchyRectangularNode<_SeqDatum>>()
      ..startAngle = ((d) => d.x0)
      ..endAngle = ((d) => d.x1)
      ..padAngleConst(0.008)
      ..padRadiusConst(radius * 0.5)
      ..innerRadius = ((d) => math.sqrt(d.y0) * radius)
      ..outerRadius = ((d) =>
          math.max<double>(0, math.sqrt(d.y1) * radius - 0.8));
    final paths = <Color, Path>{};
    for (final node in _partitionNodes) {
      final color = _stepColors[node.data.name] ?? const Color(0xFF94A3B8);
      (paths[color] ??= Path()).addPath(arcGen.toUiPath(node), Offset.zero);
    }
    _pathsByRadius
      ..clear()
      ..[radius] = paths;
    return paths;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) * 0.45;

    canvas
      ..save()
      ..translate(size.width * 0.5, size.height * 0.5);

    // The thin separator borders between arcs vanish at thumbnail size: the
    // pad angle keeps the arcs apart.
    final fillPaint = Paint()..style = PaintingStyle.fill;
    for (final MapEntry(key: color, value: path) in _pathsFor(radius).entries) {
      fillPaint.color = color;
      canvas.drawPath(path, fillPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SequencesThumbPainter oldDelegate) =>
      strokeColor != oldDelegate.strokeColor;
}

/// Interactive Sequences sunburst (`@kerryrodden/sequences-sunburst`).
class const SequencesSunburstPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [SequencesSunburstPage].
  this;

  @override
  State<SequencesSunburstPage> createState() => _SequencesSunburstPageState();
}

class _SequencesSunburstPageState() extends State<SequencesSunburstPage> {
  final ValueNotifier<d3h.HierarchyRectangularNode<_SeqDatum>?> _activeNode =
      ValueNotifier<d3h.HierarchyRectangularNode<_SeqDatum>?>(null);
  bool _pinned = false;
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');
  final d3fmt.NumberFormat _countFmt = d3fmt.format(',');

  @override
  void dispose() {
    _activeNode.dispose();
    super.dispose();
  }

  d3h.HierarchyRectangularNode<_SeqDatum>? _hitTest(Offset local, Size size) {
    final radius = math.min(size.width, size.height) * 0.44;
    final dx = local.dx - size.width * 0.5;
    final dy = local.dy - size.height * 0.5;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist > radius || dist < radius * 0.16) return null;
    var angle = math.atan2(dx, -dy);
    if (angle < 0) angle += 2 * math.pi;

    for (final node in _partitionNodes) {
      final r0 = math.sqrt(node.y0) * radius;
      final r1 = math.sqrt(node.y1) * radius;
      if (angle >= node.x0 && angle <= node.x1 && dist >= r0 && dist <= r1) {
        return node;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = _partitionRoot.value ?? 1;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 490,
      controls: Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final step in _stepOrder)
            _LegendChip(
              label: step,
              color: _stepColors[step]!,
              onTap: () {
                // Focus the largest top-level arc for this category.
                final match = _partitionNodes
                    .where((n) => n.depth == 1 && n.data.name == step)
                    .firstOrNull;
                if (match != null) {
                  setState(() => _pinned = true);
                  _activeNode.value = match;
                }
              },
            ),
          if (_pinned)
            FilledButton.tonalIcon(
              onPressed: () {
                setState(() => _pinned = false);
                _activeNode.value = null;
              },
              icon: const Icon(Icons.close, size: 15),
              label: const Text('Clear pin'),
            ),
        ],
      ),
      readout: ValueListenableBuilder<d3h.HierarchyRectangularNode<_SeqDatum>?>(
        valueListenable: _activeNode,
        builder: (context, node, _) {
          if (node == null) {
            return Text(
              'Hover or tap any ring segment to trace the visitor clickstream '
              'sequence (${_countFmt(total)} total visits).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final trail = node
              .ancestors()
              .reversed
              .where((n) => n.depth > 0)
              .toList(growable: false);
          final share = (node.value ?? 0) / total;
          return Wrap(
            spacing: 4,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (var i = 0; i < trail.length; i++)
                _BreadcrumbChevron(
                  label: trail[i].data.name,
                  color: _stepColors[trail[i].data.name] ?? scheme.primary,
                  isFirst: i == 0,
                ),
              const SizedBox(width: 8),
              Text(
                '${_pctFmt(share)} (${_countFmt(node.value ?? 0)})',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return MouseRegion(
            onHover: (e) {
              if (!_pinned) {
                _activeNode.value = _hitTest(e.localPosition, size);
              }
            },
            onExit: (_) {
              if (!_pinned) _activeNode.value = null;
            },
            child: GestureDetector(
              onTapDown: (d) {
                final hit = _hitTest(d.localPosition, size);
                if (hit == null) {
                  setState(() => _pinned = false);
                  _activeNode.value = null;
                } else {
                  setState(() => _pinned = true);
                  _activeNode.value = hit;
                }
              },
              child: CustomPaint(
                size: size,
                painter: _SequencesSunburstPainter(
                  activeNode: _activeNode,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, sum, sort, '
          'partition), flutter_d3_shape_port (arc), and '
          'flutter_d3_format_port. Click any arc to pin its sequence or hover '
          'freely to inspect shares.',
    );
  }
}

class const _LegendChip({
  required final String label,
  required final Color color,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _BreadcrumbChevron({
  required final String label,
  required final Color color,
  required final bool isFirst,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _ChevronClipper(isFirst: isFirst),
      child: Container(
        color: color,
        padding: EdgeInsets.fromLTRB(isFirst ? 10 : 16, 4, 15, 4),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ChevronClipper({required final bool isFirst})
    extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const tip = 8.0;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width - tip, 0)
      ..lineTo(size.width, size.height * 0.5)
      ..lineTo(size.width - tip, size.height)
      ..lineTo(0, size.height);
    if (!isFirst) {
      path.lineTo(tip, size.height * 0.5);
    }
    return path..close();
  }

  @override
  bool shouldReclip(covariant _ChevronClipper oldClipper) =>
      isFirst != oldClipper.isFirst;
}

class _SequencesSunburstPainter({
  required final ValueNotifier<d3h.HierarchyRectangularNode<_SeqDatum>?>
  activeNode,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: activeNode);

  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) * 0.44;
    final arcGen = arc<d3h.HierarchyRectangularNode<_SeqDatum>>()
      ..startAngle = ((d) => d.x0)
      ..endAngle = ((d) => d.x1)
      ..padAngleConst(0.006)
      ..padRadiusConst(radius * 0.5)
      ..innerRadius = ((d) => math.sqrt(d.y0) * radius)
      ..outerRadius = ((d) =>
          math.max<double>(0, math.sqrt(d.y1) * radius - 1.2));

    final selected = activeNode.value;
    final activeChain = selected?.ancestors().toSet();

    canvas
      ..save()
      ..translate(size.width * 0.5, size.height * 0.5);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = colorScheme.surfaceContainerLowest;

    for (final node in _partitionNodes) {
      final base = _stepColors[node.data.name] ?? const Color(0xFF94A3B8);
      final inChain = activeChain == null || activeChain.contains(node);
      fillPaint.color = base.withValues(alpha: inChain ? 0.94 : 0.22);
      final path = arcGen.toUiPath(node);
      canvas
        ..drawPath(path, fillPaint)
        ..drawPath(path, strokePaint);
    }

    // Center percentage readout.
    final total = _partitionRoot.value ?? 1;
    if (selected != null) {
      final pct = _pctFmt((selected.value ?? 0) / total);
      final pctPainter = TextPainter(
        text: TextSpan(
          text: pct,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: math.max<double>(18, radius * 0.14),
            fontWeight: FontWeight.w800,
            fontFamily: 'monospace',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final subPainter = TextPainter(
        text: TextSpan(
          text: 'of visits begin\nwith this sequence',
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 11,
            height: 1.3,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: radius * 0.72);
      pctPainter.paint(
        canvas,
        Offset(-pctPainter.width * 0.5, -pctPainter.height * 0.85),
      );
      subPainter.paint(
        canvas,
        Offset(-subPainter.width * 0.5, pctPainter.height * 0.22),
      );
    } else {
      final hintPainter = TextPainter(
        text: TextSpan(
          text: 'Hover\na sequence',
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();
      hintPainter.paint(
        canvas,
        Offset(-hintPainter.width * 0.5, -hintPainter.height * 0.5),
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SequencesSunburstPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}
