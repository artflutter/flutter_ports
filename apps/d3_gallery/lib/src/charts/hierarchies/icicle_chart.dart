// Original code, not ported from D3: Icicle (@d3/icicle/2).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

final class const _IcicleNode(
  final String name, {
  final double? value,
  final List<_IcicleNode> children = const [],
});

const _IcicleNode _flareIcicleTree = _IcicleNode(
  'flare',
  children: [
    _IcicleNode(
      'vis',
      children: [
        _IcicleNode(
          'operator',
          children: [
            _IcicleNode(
              'layout',
              children: [
                _IcicleNode('CirclePacking', value: 12003),
                _IcicleNode('ForceDirected', value: 10411),
                _IcicleNode('RadialTree', value: 9354),
                _IcicleNode('Treemap', value: 9191),
                _IcicleNode('AxisLayout', value: 6725),
                _IcicleNode('IcicleTree', value: 4864),
              ],
            ),
            _IcicleNode(
              'encoder',
              children: [
                _IcicleNode('PropertyEncoder', value: 4138),
                _IcicleNode('ColorEncoder', value: 3179),
                _IcicleNode('SizeEncoder', value: 1830),
                _IcicleNode('ShapeEncoder', value: 1690),
              ],
            ),
            _IcicleNode(
              'filter',
              children: [
                _IcicleNode('FisheyeTree', value: 5219),
                _IcicleNode('Visibility', value: 3509),
                _IcicleNode('GraphDistance', value: 3165),
              ],
            ),
          ],
        ),
        _IcicleNode(
          'data',
          children: [
            _IcicleNode('DataList', value: 19788),
            _IcicleNode('NodeSprite', value: 19382),
            _IcicleNode('DataSprite', value: 10349),
            _IcicleNode('TreeBuilder', value: 9930),
            _IcicleNode('EdgeSprite', value: 3301),
          ],
        ),
      ],
    ),
    _IcicleNode(
      'analytics',
      children: [
        _IcicleNode(
          'graph',
          children: [
            _IcicleNode('MaxFlowMinCut', value: 7840),
            _IcicleNode('ShortestPaths', value: 5914),
            _IcicleNode('LinkDistance', value: 5731),
            _IcicleNode('Betweenness', value: 3534),
            _IcicleNode('SpanningTree', value: 3416),
          ],
        ),
        _IcicleNode(
          'cluster',
          children: [
            _IcicleNode('Hierarchical', value: 6714),
            _IcicleNode('Agglomerative', value: 3938),
            _IcicleNode('Community', value: 3812),
          ],
        ),
        _IcicleNode('AspectRatioBanker', value: 7074),
      ],
    ),
    _IcicleNode(
      'animate',
      children: [
        _IcicleNode('Easing', value: 17010),
        _IcicleNode('Transition', value: 9201),
        _IcicleNode('Interpolator', value: 8746),
        _IcicleNode('Tween', value: 6006),
        _IcicleNode('Scheduler', value: 5593),
      ],
    ),
    _IcicleNode(
      'physics',
      children: [
        _IcicleNode('NBodyForce', value: 10498),
        _IcicleNode('Simulation', value: 9983),
        _IcicleNode('Particle', value: 2822),
        _IcicleNode('SpringForce', value: 1681),
        _IcicleNode('GravityForce', value: 1336),
      ],
    ),
    _IcicleNode(
      'query',
      children: [
        _IcicleNode('Query', value: 13896),
        _IcicleNode('Expression', value: 5130),
        _IcicleNode('Aggregate', value: 1616),
        _IcicleNode('Range', value: 1594),
      ],
    ),
    _IcicleNode(
      'display',
      children: [
        _IcicleNode('TextSprite', value: 10066),
        _IcicleNode('DirtySprite', value: 8833),
        _IcicleNode('RectSprite', value: 3623),
        _IcicleNode('LineSprite', value: 1732),
      ],
    ),
  ],
);

enum _IcicleOrientation(final String label) {
  horizontal('Horizontal'),
  vertical('Vertical'),
}

HierarchyRectangularNode<_IcicleNode> _computeIcicle(
  Size size,
  _IcicleOrientation orientation, {
  double padding = 1.5,
}) {
  final root =
      hierarchy<_IcicleNode>(
          _flareIcicleTree,
          (d) => d.children.isEmpty ? null : d.children,
        )
        ..sum((d) => d.value ?? 0)
        ..sort((a, b) {
          final byHeight = b.height.compareTo(a.height);
          return byHeight != 0
              ? byHeight
              : (b.value ?? 0).compareTo(a.value ?? 0);
        });

  final layoutSize = switch (orientation) {
    _IcicleOrientation.horizontal => (
      math.max<double>(1, size.height),
      math.max<double>(1, size.width),
    ),
    _IcicleOrientation.vertical => (
      math.max<double>(1, size.width),
      math.max<double>(1, size.height),
    ),
  };

  return partition<_IcicleNode>(size: layoutSize, padding: padding)(root);
}

Rect _nodeRect(
  HierarchyRectangularNode<_IcicleNode> node,
  _IcicleOrientation orientation,
) => switch (orientation) {
  _IcicleOrientation.horizontal => Rect.fromLTRB(
    node.y0,
    node.x0,
    node.y1,
    node.x1,
  ),
  _IcicleOrientation.vertical => Rect.fromLTRB(
    node.x0,
    node.y0,
    node.x1,
    node.y1,
  ),
};

int _icicleGroupIndex(HierarchyNode<_IcicleNode> node) {
  var current = node;
  while (current.depth > 1 && current.parent != null) {
    current = current.parent!;
  }
  final siblings = current.parent?.children;
  if (siblings == null) return 0;
  final idx = siblings.indexOf(current);
  return idx < 0 ? 0 : idx;
}

String _icicleKey(HierarchyNode<_IcicleNode> node) =>
    node.ancestors().reversed.map((n) => n.data.name).join(' / ');

/// Live miniature thumbnail for the Icicle gallery card.
class const IcicleThumbnail({super.key}) extends StatelessWidget {
  /// Creates an [IcicleThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _IcicleThumbnailPainter(rootColor: scheme.surfaceContainerHigh),
    );
  }
}

class _IcicleThumbnailPainter({required final Color rootColor})
    extends CustomPainter {
  static final List<Color> _palette = schemeTableau10.toUiColors();

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 4.0;
    final inner = Size(
      math.max<double>(10, size.width - pad * 2),
      math.max<double>(10, size.height - pad * 2),
    );
    final root = _computeIcicle(
      inner,
      _IcicleOrientation.horizontal,
      padding: 1,
    );
    final paint = Paint()..style = PaintingStyle.fill;

    canvas
      ..save()
      ..translate(pad, pad);

    for (final node in root.descendants()) {
      final rect = _nodeRect(node, _IcicleOrientation.horizontal);
      if (rect.width <= 0.5 || rect.height <= 0.5) continue;
      if (node.depth == 0) {
        paint.color = rootColor;
      } else {
        final base = _palette[_icicleGroupIndex(node) % _palette.length];
        final alpha = (0.9 - (node.depth - 1) * 0.14).clamp(0.45, 0.9);
        paint.color = base.withValues(alpha: alpha);
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(1.5)),
        paint,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _IcicleThumbnailPainter oldDelegate) =>
      rootColor != oldDelegate.rootColor;
}

/// Interactive Icicle partition diagram (`@d3/icicle/2`).
class const IciclePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates an [IciclePage].
  this;

  @override
  State<IciclePage> createState() => _IciclePageState();
}

class _IciclePageState() extends State<IciclePage> {
  _IcicleOrientation _orientation = _IcicleOrientation.horizontal;
  final ValueNotifier<String?> _hoveredKey = ValueNotifier<String?>(null);
  final ValueNotifier<double?> _hoveredValue = ValueNotifier<double?>(null);
  final ValueNotifier<double?> _hoveredShare = ValueNotifier<double?>(null);
  final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');

  @override
  void dispose() {
    _hoveredKey.dispose();
    _hoveredValue.dispose();
    _hoveredShare.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 490,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Orientation',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final mode in _IcicleOrientation.values)
            ChoiceChip(
              label: Text(mode.label),
              selected: _orientation == mode,
              onSelected: (_) => setState(() => _orientation = mode),
            ),
        ],
      ),
      readout: ValueListenableBuilder<String?>(
        valueListenable: _hoveredKey,
        builder: (context, path, _) {
          if (path == null) {
            return Text(
              'Hover or tap any partition band to inspect its breadcrumb trail '
              'and share of the root hierarchy.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final val = _hoveredValue.value ?? 0;
          final share = _hoveredShare.value ?? 0;
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                path.replaceAll(' / ', ' › '),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_valFmt(val)} B · ${_pctFmt(share)}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          const pad = 12.0;
          final inner = Size(
            math.max<double>(40, size.width - pad * 2),
            math.max<double>(40, size.height - pad * 2),
          );
          final root = _computeIcicle(inner, _orientation, padding: 2);
          final total = root.value ?? 1;
          final nodes = root.descendants();

          void hitTest(Offset local) {
            final p = Offset(local.dx - pad, local.dy - pad);
            for (final node in nodes) {
              final rect = _nodeRect(node, _orientation);
              if (rect.contains(p)) {
                _hoveredKey.value = _icicleKey(node);
                _hoveredValue.value = node.value ?? 0;
                _hoveredShare.value = (node.value ?? 0) / total;
                return;
              }
            }
            _hoveredKey.value = null;
            _hoveredValue.value = null;
            _hoveredShare.value = null;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) {
              _hoveredKey.value = null;
              _hoveredValue.value = null;
              _hoveredShare.value = null;
            },
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _IciclePainter(
                  root: root,
                  orientation: _orientation,
                  padding: pad,
                  hoveredKey: _hoveredKey,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, partition), '
          'flutter_d3_scale_chromatic_port (schemeTableau10), and '
          'flutter_d3_format_port.',
    );
  }
}

class _IciclePainter({
  required final HierarchyRectangularNode<_IcicleNode> root,
  required final _IcicleOrientation orientation,
  required final double padding,
  required final ValueNotifier<String?> hoveredKey,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredKey);

  static final List<Color> _palette = schemeTableau10.toUiColors();
  static final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');

  @override
  void paint(Canvas canvas, Size size) {
    final hovered = hoveredKey.value;
    final trailKeys = <String>{};
    final descendantKeys = <String>{};
    if (hovered != null) {
      for (final node in root.descendants()) {
        if (_icicleKey(node) == hovered) {
          for (final anc in node.ancestors()) {
            trailKeys.add(_icicleKey(anc));
          }
          for (final desc in node.descendants()) {
            descendantKeys.add(_icicleKey(desc));
          }
          break;
        }
      }
    }

    canvas
      ..save()
      ..translate(padding, padding);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = colorScheme.onSurface;

    for (final node in root.descendants()) {
      final rect = _nodeRect(node, orientation);
      if (rect.width <= 1 || rect.height <= 1) continue;

      final key = _icicleKey(node);
      final isHovered = hovered == key;
      final isRelated =
          hovered == null ||
          trailKeys.contains(key) ||
          descendantKeys.contains(key);

      final Color cellColor;
      if (node.depth == 0) {
        cellColor = colorScheme.surfaceContainerHigh;
      } else {
        final base = _palette[_icicleGroupIndex(node) % _palette.length];
        final baseAlpha = (0.90 - (node.depth - 1) * 0.13).clamp(0.48, 0.90);
        cellColor = base.withValues(
          alpha: isHovered
              ? 1.0
              : isRelated
              ? baseAlpha
              : baseAlpha * 0.28,
        );
      }

      fillPaint.color = cellColor;
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(3));
      canvas.drawRRect(rrect, fillPaint);

      if (isHovered) {
        canvas.drawRRect(rrect, borderPaint);
      }

      final textColor = node.depth == 0
          ? colorScheme.onSurface
          : Colors.white.withValues(alpha: isRelated ? 0.96 : 0.4);

      if (rect.width > 34 && rect.height > 15) {
        final label = rect.height > 32
            ? '${node.data.name}\n${_valFmt(node.value ?? 0)}'
            : rect.width > 110
            ? '${node.data.name} · ${_valFmt(node.value ?? 0)}'
            : node.data.name;

        TextPainter(
            text: TextSpan(
              text: label,
              style: TextStyle(
                color: textColor,
                fontSize: rect.height > 20 ? 11 : 9.5,
                fontWeight: isHovered || node.depth <= 1
                    ? FontWeight.w700
                    : FontWeight.w600,
                height: 1.25,
              ),
            ),
            textDirection: TextDirection.ltr,
            maxLines: rect.height > 32 ? 2 : 1,
            ellipsis: '…',
          )
          ..layout(maxWidth: rect.width - 8)
          ..paint(canvas, Offset(rect.left + 5, rect.top + 3));
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _IciclePainter oldDelegate) =>
      root != oldDelegate.root ||
      orientation != oldDelegate.orientation ||
      colorScheme != oldDelegate.colorScheme;
}
