// Original code, not ported from D3: Mobile patent suits (@d3/mobile-patent-suits).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_force_port/flutter_d3_force_port.dart' as d3f;
import 'package:flutter_d3_timer_port/flutter_d3_timer_port.dart' as d3t;
import 'package:material_ui/material_ui.dart';

enum _SuitType(final String label, final Color color) {
  licensing('Licensing', Color(0xFF16A34A)),
  suit('Suit', Color(0xFFDC2626)),
  resolved('Resolved', Color(0xFF2563EB)),
}

final class const _RawSuit(
  final String source,
  final String target,
  final _SuitType type,
);

const List<_RawSuit> _rawSuits = [
  _RawSuit('Microsoft', 'Amazon', _SuitType.licensing),
  _RawSuit('Microsoft', 'HTC', _SuitType.licensing),
  _RawSuit('Samsung', 'Apple', _SuitType.suit),
  _RawSuit('Motorola', 'Apple', _SuitType.suit),
  _RawSuit('Nokia', 'Apple', _SuitType.resolved),
  _RawSuit('HTC', 'Apple', _SuitType.suit),
  _RawSuit('Kodak', 'Apple', _SuitType.suit),
  _RawSuit('Microsoft', 'Barnes & Noble', _SuitType.suit),
  _RawSuit('Microsoft', 'Foxconn', _SuitType.suit),
  _RawSuit('Oracle', 'Google', _SuitType.suit),
  _RawSuit('Apple', 'HTC', _SuitType.suit),
  _RawSuit('Microsoft', 'Inventec', _SuitType.suit),
  _RawSuit('Samsung', 'Kodak', _SuitType.resolved),
  _RawSuit('LG', 'Kodak', _SuitType.resolved),
  _RawSuit('RIM', 'Kodak', _SuitType.suit),
  _RawSuit('Sony', 'LG', _SuitType.suit),
  _RawSuit('Kodak', 'LG', _SuitType.resolved),
  _RawSuit('Apple', 'Nokia', _SuitType.resolved),
  _RawSuit('Qualcomm', 'Nokia', _SuitType.resolved),
  _RawSuit('Apple', 'Motorola', _SuitType.suit),
  _RawSuit('Microsoft', 'Motorola', _SuitType.suit),
  _RawSuit('Motorola', 'Microsoft', _SuitType.suit),
  _RawSuit('Huawei', 'ZTE', _SuitType.suit),
  _RawSuit('Ericsson', 'ZTE', _SuitType.suit),
  _RawSuit('Kodak', 'Samsung', _SuitType.resolved),
  _RawSuit('Apple', 'Samsung', _SuitType.suit),
  _RawSuit('Kodak', 'RIM', _SuitType.suit),
  _RawSuit('Nokia', 'Qualcomm', _SuitType.suit),
];

final class _CompanyNode(final String name) extends d3f.SimulationNode;

final class _SuitLink(super.source, super.target, final _SuitType type)
    extends d3f.SimulationLink<_CompanyNode>;

(List<_CompanyNode>, List<_SuitLink>) _buildPatentGraph() {
  final byName = <String, _CompanyNode>{};
  _CompanyNode nodeFor(String name) =>
      byName.putIfAbsent(name, () => _CompanyNode(name));

  final links = <_SuitLink>[
    for (final s in _rawSuits)
      _SuitLink(nodeFor(s.source), nodeFor(s.target), s.type),
  ];
  return (byName.values.toList(), links);
}

/// Pre-settled snapshot for fast thumbnail rendering without a live timer.
final (List<_CompanyNode>, List<_SuitLink>) _settledThumb = () {
  final (nodes, links) = _buildPatentGraph();
  d3f.forceSimulation<_CompanyNode>(nodes)
    ..stop()
    ..force(
      'link',
      d3f.forceLink<_CompanyNode, _SuitLink>(links)..distanceConst(42),
    )
    ..force('charge', d3f.forceManyBody<_CompanyNode>()..strengthConst(-130))
    ..force('x', d3f.forceX<_CompanyNode>()..strengthConst(0.08))
    ..force('y', d3f.forceY<_CompanyNode>()..strengthConst(0.08))
    ..tick(160);
  return (nodes, links);
}();

void _drawCurvedDirectedLink(
  Canvas canvas,
  Offset start,
  Offset end,
  Paint paint,
  double targetRadius, {
  double arrowSize = 6.5,
}) {
  final dx = end.dx - start.dx;
  final dy = end.dy - start.dy;
  final dist = math.sqrt(dx * dx + dy * dy);
  if (dist < 1) return;

  // Quadratic control point offset perpendicular to the chord to produce
  // clean elliptical-like arcs (separating bidirectional A->B and B->A).
  final midX = (start.dx + end.dx) * 0.5;
  final midY = (start.dy + end.dy) * 0.5;
  final curveOffset = dist * 0.22;
  final cx = midX - (dy / dist) * curveOffset;
  final cy = midY + (dx / dist) * curveOffset;

  // Compute tangent at the end of the quadratic Bézier (from control to end)
  // and back off by targetRadius so the arrowhead kisses the node perimeter.
  final tdx = end.dx - cx;
  final tdy = end.dy - cy;
  final tLen = math.sqrt(tdx * tdx + tdy * tdy);
  if (tLen < 1e-4) return;
  final ux = tdx / tLen;
  final uy = tdy / tLen;
  final tipX = end.dx - ux * (targetRadius + 1.5);
  final tipY = end.dy - uy * (targetRadius + 1.5);

  final path = Path()
    ..moveTo(start.dx, start.dy)
    ..quadraticBezierTo(cx, cy, tipX, tipY);
  canvas.drawPath(path, paint);

  // Filled arrowhead aligned with the arrival tangent.
  final baseX = tipX - ux * arrowSize;
  final baseY = tipY - uy * arrowSize;
  final perpX = -uy * (arrowSize * 0.48);
  final perpY = ux * (arrowSize * 0.48);
  final head = Path()
    ..moveTo(tipX, tipY)
    ..lineTo(baseX + perpX, baseY + perpY)
    ..lineTo(baseX - perpX, baseY - perpY)
    ..close();
  canvas.drawPath(
    head,
    Paint()
      ..style = PaintingStyle.fill
      ..color = paint.color,
  );
}

/// Static miniature thumbnail for the Mobile patent suits gallery card.
class const MobilePatentSuitsThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [MobilePatentSuitsThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _PatentThumbnailPainter(
        nodeColor: scheme.onSurface,
        surfaceColor: scheme.surfaceContainerLowest,
      ),
    );
  }
}

class _PatentThumbnailPainter({
  required final Color nodeColor,
  required final Color surfaceColor,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final (nodes, links) = _settledThumb;
    var minX = double.infinity;
    var maxX = double.negativeInfinity;
    var minY = double.infinity;
    var maxY = double.negativeInfinity;
    for (final n in nodes) {
      if (n.x < minX) minX = n.x;
      if (n.x > maxX) maxX = n.x;
      if (n.y < minY) minY = n.y;
      if (n.y > maxY) maxY = n.y;
    }
    final spanX = math.max<double>(1, maxX - minX);
    final spanY = math.max<double>(1, maxY - minY);
    const pad = 14.0;
    final scale = math.min(
      (size.width - pad * 2) / spanX,
      (size.height - pad * 2) / spanY,
    );
    final ox = size.width / 2 - (minX + maxX) * 0.5 * scale;
    final oy = size.height / 2 - (minY + maxY) * 0.5 * scale;

    final linkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    for (final l in links) {
      linkPaint.color = l.type.color.withValues(alpha: 0.78);
      _drawCurvedDirectedLink(
        canvas,
        Offset(ox + l.source.x * scale, oy + l.source.y * scale),
        Offset(ox + l.target.x * scale, oy + l.target.y * scale),
        linkPaint,
        3.2,
        arrowSize: 4.2,
      );
    }

    final fillPaint = Paint()..color = nodeColor;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = surfaceColor;
    for (final n in nodes) {
      final p = Offset(ox + n.x * scale, oy + n.y * scale);
      canvas
        ..drawCircle(p, 3.2, fillPaint)
        ..drawCircle(p, 3.2, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PatentThumbnailPainter oldDelegate) =>
      nodeColor != oldDelegate.nodeColor ||
      surfaceColor != oldDelegate.surfaceColor;
}

/// Interactive Mobile patent suits graph (`@d3/mobile-patent-suits`).
class const MobilePatentSuitsPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [MobilePatentSuitsPage].
  this;

  @override
  State<MobilePatentSuitsPage> createState() => _MobilePatentSuitsPageState();
}

class _MobilePatentSuitsPageState()
    extends State<MobilePatentSuitsPage>
    with SingleTickerProviderStateMixin {
  late final d3t.FlutterTimerClock _clock = d3t.FlutterTimerClock(this);
  d3t.TimerClock? _previousClock;
  bool _tickerActive = false;

  late List<_CompanyNode> _nodes;
  late List<_SuitLink> _links;
  d3f.ForceSimulation<_CompanyNode>? _simulation;

  final Set<_SuitType> _activeTypes = Set<_SuitType>.of(_SuitType.values);
  _CompanyNode? _draggedNode;
  _CompanyNode? _hoveredNode;
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);
  final ValueNotifier<String> _status = ValueNotifier<String>(
    'Hover or drag any company to inspect active patent suits.',
  );

  @override
  void initState() {
    super.initState();
    final (nodes, links) = _buildPatentGraph();
    _nodes = nodes;
    _links = links;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    if (active == _tickerActive) return;
    _tickerActive = active;
    if (active) {
      _previousClock = d3t.setTimerClock(_clock);
      if (_simulation == null) {
        _initSimulation();
      } else {
        _simulation!.restart();
      }
    } else {
      _simulation?.stop();
      if (_previousClock case final prev?) {
        d3t.setTimerClock(prev);
        _previousClock = null;
      }
    }
  }

  void _initSimulation() {
    _simulation = d3f.forceSimulation<_CompanyNode>(_nodes)
      ..force(
        'link',
        d3f.forceLink<_CompanyNode, _SuitLink>(_links)..distanceConst(82),
      )
      ..force('charge', d3f.forceManyBody<_CompanyNode>()..strengthConst(-320))
      ..force('x', d3f.forceX<_CompanyNode>()..strengthConst(0.07))
      ..force('y', d3f.forceY<_CompanyNode>()..strengthConst(0.07))
      ..force('collide', d3f.ForceCollide<_CompanyNode>((_, _, _) => 20))
      ..on('tick.gallery', (_) {
        _frame.value++;
      });
  }

  void _reheat() {
    for (final n in _nodes) {
      n
        ..fx = null
        ..fy = null;
    }
    _simulation
      ?..alpha = 1
      ..restart();
    _status.value = 'Reheated patent lawsuit simulation.';
  }

  String _describeCompany(_CompanyNode node) {
    var outgoing = 0;
    var incoming = 0;
    for (final l in _links) {
      if (!_activeTypes.contains(l.type)) continue;
      if (identical(l.source, node)) outgoing++;
      if (identical(l.target, node)) incoming++;
    }
    return '${node.name}: $outgoing filed against others · '
        '$incoming filed against ${node.name}';
  }

  @override
  void dispose() {
    _simulation?.stop();
    if (_previousClock case final prev?) {
      d3t.setTimerClock(prev);
      _previousClock = null;
    }
    _clock.dispose();
    _frame.dispose();
    _status.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visibleLinks = [
      for (final l in _links)
        if (_activeTypes.contains(l.type)) l,
    ];

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final type in _SuitType.values)
            FilterChip(
              avatar: CircleAvatar(backgroundColor: type.color, radius: 5),
              label: Text(type.label),
              selected: _activeTypes.contains(type),
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _activeTypes.add(type);
                  } else if (_activeTypes.length > 1) {
                    _activeTypes.remove(type);
                  }
                });
                _frame.value++;
              },
            ),
          FilledButton.tonalIcon(
            onPressed: _reheat,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Reheat'),
          ),
        ],
      ),
      readout: ValueListenableBuilder<String>(
        valueListenable: _status,
        builder: (context, text, _) => Text(
          '$text  (${_nodes.length} companies · ${visibleLinks.length} links)',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final cx = size.width / 2;
          final cy = size.height / 2;

          return MouseRegion(
            onHover: (event) {
              if (_draggedNode != null) return;
              final found = _simulation?.find(
                event.localPosition.dx - cx,
                event.localPosition.dy - cy,
                22,
              );
              if (!identical(found, _hoveredNode)) {
                _hoveredNode = found;
                _frame.value++;
                _status.value = found != null
                    ? _describeCompany(found)
                    : 'Hover or drag any company to inspect active patent '
                          'suits.';
              }
            },
            onExit: (_) {
              if (_hoveredNode != null) {
                _hoveredNode = null;
                _frame.value++;
              }
            },
            child: GestureDetector(
              onPanStart: (details) {
                final found = _simulation?.find(
                  details.localPosition.dx - cx,
                  details.localPosition.dy - cy,
                  26,
                );
                if (found != null) {
                  _draggedNode = found
                    ..fx = found.x
                    ..fy = found.y;
                  _simulation
                    ?..alphaTarget = 0.3
                    ..restart();
                  _status.value =
                      'Dragging ${found.name} — '
                      '${_describeCompany(found)}';
                }
              },
              onPanUpdate: (details) {
                final node = _draggedNode;
                if (node == null) return;
                node
                  ..fx = details.localPosition.dx - cx
                  ..fy = details.localPosition.dy - cy;
                _frame.value++;
              },
              onPanEnd: (_) {
                final node = _draggedNode;
                if (node != null) {
                  node
                    ..fx = null
                    ..fy = null;
                  _draggedNode = null;
                  _simulation?.alphaTarget = 0;
                  _status.value =
                      'Hover or drag any company to inspect active patent '
                      'suits.';
                }
              },
              child: CustomPaint(
                size: size,
                painter: _PatentSuitsPainter(
                  nodes: _nodes,
                  links: _links,
                  activeTypes: _activeTypes,
                  frame: _frame,
                  colorScheme: scheme,
                  getFocus: () => _draggedNode ?? _hoveredNode,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Curved directed arcs separate reciprocal disputes (such as '
          'Apple <-> Samsung and Microsoft <-> Motorola) with arrowheads '
          'colored by dispute status. Built with flutter_d3_force_port and '
          'flutter_d3_timer_port.',
    );
  }
}

class _PatentSuitsPainter({
  required final List<_CompanyNode> nodes,
  required final List<_SuitLink> links,
  required final Set<_SuitType> activeTypes,
  required final ValueNotifier<int> frame,
  required final ColorScheme colorScheme,
  required final _CompanyNode? Function() getFocus,
}) extends CustomPainter {
  this : super(repaint: frame);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final focus = getFocus();

    final connected = <_CompanyNode>{};
    if (focus != null) {
      connected.add(focus);
      for (final l in links) {
        if (!activeTypes.contains(l.type)) continue;
        if (identical(l.source, focus) || identical(l.target, focus)) {
          connected
            ..add(l.source)
            ..add(l.target);
        }
      }
    }

    canvas
      ..save()
      ..translate(cx, cy);

    final linkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final link in links) {
      if (!activeTypes.contains(link.type)) continue;
      final isIncident =
          focus == null ||
          identical(link.source, focus) ||
          identical(link.target, focus);
      linkPaint
        ..color = link.type.color.withValues(
          alpha: isIncident ? (focus != null ? 0.95 : 0.78) : 0.14,
        )
        ..strokeWidth = focus != null && isIncident ? 2.2 : 1.5;
      _drawCurvedDirectedLink(
        canvas,
        Offset(link.source.x, link.source.y),
        Offset(link.target.x, link.target.y),
        linkPaint,
        6,
        arrowSize: focus != null && isIncident ? 8.5 : 7,
      );
    }

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = colorScheme.surfaceContainerLowest;

    for (final node in nodes) {
      final isFocused = identical(node, focus);
      final isHighlighted = focus == null || connected.contains(node);
      final r = isFocused ? 7.5 : 5.5;
      final pos = Offset(node.x, node.y);

      fillPaint.color = isFocused
          ? colorScheme.primary
          : colorScheme.onSurface.withValues(
              alpha: isHighlighted ? 0.88 : 0.25,
            );
      canvas
        ..drawCircle(pos, r, fillPaint)
        ..drawCircle(pos, r, strokePaint);

      final tp = TextPainter(
        text: TextSpan(
          text: node.name,
          style: TextStyle(
            color: colorScheme.onSurface.withValues(
              alpha: isHighlighted ? 0.92 : 0.28,
            ),
            fontSize: isFocused ? 12 : 11,
            fontWeight: isFocused ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final labelOffset = Offset(node.x + r + 4, node.y - tp.height / 2);
      // Halo behind label for crisp legibility over curved links.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            labelOffset.dx - 2,
            labelOffset.dy - 1,
            tp.width + 4,
            tp.height + 2,
          ),
          const Radius.circular(3),
        ),
        Paint()
          ..color = colorScheme.surfaceContainerLowest.withValues(
            alpha: isHighlighted ? 0.82 : 0.35,
          ),
      );
      tp.paint(canvas, labelOffset);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PatentSuitsPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}
