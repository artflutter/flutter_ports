// Original code, not ported from D3: Zoomable circle packing (@d3/zoomable-circle-packing).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_interpolate_port/flutter_d3_interpolate_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

const double _packDiameter = 600;

final class const _ZoomPackNode(
  final String name, {
  final double? value,
  final List<_ZoomPackNode> children = const [],
});

const _ZoomPackNode _packTree = _ZoomPackNode(
  'd3',
  children: [
    _ZoomPackNode(
      'hierarchy',
      children: [
        _ZoomPackNode(
          'layouts',
          children: [
            _ZoomPackNode('treemap', value: 4200),
            _ZoomPackNode('pack', value: 3900),
            _ZoomPackNode('tree', value: 3300),
            _ZoomPackNode('cluster', value: 2400),
            _ZoomPackNode('partition', value: 2600),
          ],
        ),
        _ZoomPackNode(
          'traversal',
          children: [
            _ZoomPackNode('stratify', value: 2900),
            _ZoomPackNode('ancestors', value: 1650),
            _ZoomPackNode('descendants', value: 1950),
          ],
        ),
      ],
    ),
    _ZoomPackNode(
      'shape',
      children: [
        _ZoomPackNode(
          'curves',
          children: [
            _ZoomPackNode('basis', value: 2600),
            _ZoomPackNode('cardinal', value: 2300),
            _ZoomPackNode('catmullRom', value: 3050),
            _ZoomPackNode('monotone', value: 3500),
            _ZoomPackNode('natural', value: 2150),
          ],
        ),
        _ZoomPackNode(
          'generators',
          children: [
            _ZoomPackNode('arc', value: 4200),
            _ZoomPackNode('area', value: 3250),
            _ZoomPackNode('line', value: 3600),
            _ZoomPackNode('link', value: 2500),
            _ZoomPackNode('stack', value: 2850),
          ],
        ),
      ],
    ),
    _ZoomPackNode(
      'geo',
      children: [
        _ZoomPackNode(
          'projections',
          children: [
            _ZoomPackNode('albersUsa', value: 4600),
            _ZoomPackNode('orthographic', value: 3300),
            _ZoomPackNode('mercator', value: 3900),
            _ZoomPackNode('equalEarth', value: 2800),
          ],
        ),
        _ZoomPackNode('stream', value: 3400),
        _ZoomPackNode('clip', value: 3800),
        _ZoomPackNode('graticule', value: 2100),
      ],
    ),
    _ZoomPackNode(
      'scales',
      children: [
        _ZoomPackNode('linear', value: 4100),
        _ZoomPackNode('log', value: 2900),
        _ZoomPackNode('pow', value: 2200),
        _ZoomPackNode('band', value: 3350),
        _ZoomPackNode('time', value: 3650),
        _ZoomPackNode('sequential', value: 3000),
      ],
    ),
    _ZoomPackNode(
      'color',
      children: [
        _ZoomPackNode('rgb', value: 2450),
        _ZoomPackNode('lab', value: 3150),
        _ZoomPackNode('hcl', value: 2850),
        _ZoomPackNode('viridis', value: 3350),
        _ZoomPackNode('interpolate', value: 3800),
      ],
    ),
  ],
);

enum _PackTheme(final String label) {
  gnBu('Ocean'),
  viridis('Viridis'),
  magma('Sunset'),
}

final Color Function(double) _gnBu = interpolateGnBu.toUiColorInterpolator();
final Color Function(double) _viridis = interpolateViridis
    .toUiColorInterpolator();
final Color Function(double) _magma = interpolateMagma.toUiColorInterpolator();

Color _depthFill(int depth, int maxDepth, _PackTheme palette) {
  final t = maxDepth <= 0 ? 0.5 : (depth / maxDepth).clamp(0.0, 1.0);
  return switch (palette) {
    _PackTheme.gnBu => _gnBu(0.18 + t * 0.68),
    _PackTheme.viridis => _viridis(0.86 - t * 0.58),
    _PackTheme.magma => _magma(0.88 - t * 0.58),
  };
}

Color _labelOn(Color bg) =>
    bg.computeLuminance() > 0.44 ? const Color(0xFF0F172A) : Colors.white;

HierarchyCircularNode<_ZoomPackNode> _computeRootPack() {
  final root =
      hierarchy<_ZoomPackNode>(
          _packTree,
          (d) => d.children.isEmpty ? null : d.children,
        )
        ..sum((d) => d.value ?? 0)
        ..sort((a, b) => (b.value ?? 0).compareTo(a.value ?? 0));
  return pack<_ZoomPackNode>(
    size: (_packDiameter, _packDiameter),
    paddingConst: 4,
  )(root);
}

ZoomView _viewForNode(HierarchyCircularNode<_ZoomPackNode> node) =>
    (node.x, node.y, node.r * 2);

/// Live miniature thumbnail for the Zoomable circle packing gallery card.
class const ZoomableCirclePackingThumbnail({super.key})
    extends StatelessWidget {
  /// Creates a [ZoomableCirclePackingThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ZoomablePackThumbnailPainter(colorScheme: scheme),
    );
  }
}

class _ZoomablePackThumbnailPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  final HierarchyCircularNode<_ZoomPackNode> _root = _computeRootPack();

  @override
  void paint(Canvas canvas, Size size) {
    final diameter = math.max<double>(
      20,
      math.min(size.width, size.height) - 8,
    );
    final k = diameter / (_root.r * 2);
    final maxDepth = _root.height;

    canvas
      ..save()
      ..translate(size.width * 0.5, size.height * 0.5)
      ..scale(k)
      ..translate(-_root.x, -_root.y);

    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8 / k;

    for (final node in _root.descendants()) {
      final isLeaf = node.children == null;
      final base = _depthFill(node.depth, maxDepth, _PackTheme.gnBu);
      fill.color = isLeaf
          ? colorScheme.surface.withValues(alpha: 0.92)
          : base.withValues(alpha: 0.85);
      stroke.color = _labelOn(base).withValues(alpha: 0.25);
      canvas
        ..drawCircle(Offset(node.x, node.y), node.r, fill)
        ..drawCircle(Offset(node.x, node.y), node.r, stroke);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ZoomablePackThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Interactive Zoomable circle packing (`@d3/zoomable-circle-packing`).
class const ZoomableCirclePackingPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ZoomableCirclePackingPage].
  this;

  @override
  State<ZoomableCirclePackingPage> createState() =>
      _ZoomableCirclePackingPageState();
}

class _ZoomableCirclePackingPageState()
    extends State<ZoomableCirclePackingPage>
    with SingleTickerProviderStateMixin {
  static final d3fmt.NumberFormat _valFmt = d3fmt.format(',.0f');

  final HierarchyCircularNode<_ZoomPackNode> _root = _computeRootPack();
  late final List<HierarchyCircularNode<_ZoomPackNode>> _allNodes = _root
      .descendants();

  late final AnimationController _controller = AnimationController(vsync: this)
    ..addListener(_onTick);

  late final ValueNotifier<ZoomView> _view = ValueNotifier<ZoomView>(
    _viewForNode(_root),
  );

  late HierarchyCircularNode<_ZoomPackNode> _focus = _root;
  late HierarchyCircularNode<_ZoomPackNode> _prevFocus = _root;
  HierarchyCircularNode<_ZoomPackNode>? _hovered;
  ZoomInterpolator? _interpolator;
  _PackTheme _palette = _PackTheme.gnBu;

  void _zoomTo(HierarchyCircularNode<_ZoomPackNode> target) {
    if (identical(target, _focus)) return;
    _prevFocus = _focus;
    _focus = target;
    final interp = interpolateZoom(_view.value, _viewForNode(target));
    _interpolator = interp;
    final ms = interp.duration.isFinite
        ? interp.duration.clamp(550.0, 1500.0).round()
        : 800;
    _controller
      ..stop()
      ..duration = Duration(milliseconds: ms)
      ..value = 0
      ..forward();
    setState(() {});
  }

  void _onTick() {
    final interp = _interpolator;
    if (interp == null) return;
    _view.value = interp(easeCubicInOut(_controller.value));
  }

  HierarchyCircularNode<_ZoomPackNode>? _hitTest(Offset local, Size size) {
    final minDim = math.min(size.width, size.height) - 20;
    if (minDim <= 0) return null;
    final (vx, vy, vw) = _view.value;
    final k = minDim / math.max(1e-3, vw);
    final px = (local.dx - size.width * 0.5) / k + vx;
    final py = (local.dy - size.height * 0.5) / k + vy;

    // Deepest circle containing the pointer wins.
    for (var i = _allNodes.length - 1; i >= 0; --i) {
      final n = _allNodes[i];
      final dx = px - n.x;
      final dy = py - n.y;
      if (dx * dx + dy * dy <= n.r * n.r) {
        return n;
      }
    }
    return null;
  }

  String _pathOf(HierarchyCircularNode<_ZoomPackNode> node) =>
      node.ancestors().reversed.map((n) => n.data.name).join(' / ');

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..dispose();
    _view.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final trail = _focus.ancestors().reversed.toList();

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 510,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.tonalIcon(
            onPressed: identical(_focus, _root) ? null : () => _zoomTo(_root),
            icon: const Icon(Icons.zoom_out_map, size: 16),
            label: const Text('Reset Root'),
          ),
          for (final p in _PackTheme.values)
            ChoiceChip(
              label: Text(p.label),
              selected: _palette == p,
              onSelected: (_) => setState(() => _palette = p),
            ),
          const SizedBox(width: 4),
          for (var i = 0; i < trail.length; i++) ...[
            if (i > 0)
              Icon(
                Icons.chevron_right,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
            ActionChip(
              label: Text(trail[i].data.name),
              backgroundColor: i == trail.length - 1
                  ? scheme.primaryContainer
                  : null,
              onPressed: i == trail.length - 1 ? null : () => _zoomTo(trail[i]),
            ),
          ],
        ],
      ),
      readout: ValueListenableBuilder<ZoomView>(
        valueListenable: _view,
        builder: (context, view, _) {
          final zoomFactor = (_root.r * 2) / math.max(1e-3, view.$3);
          final inspected = _hovered ?? _focus;
          return Text(
            '${_pathOf(inspected)} · ${_valFmt(inspected.value ?? 0)} B · '
            'Zoom ${zoomFactor.toStringAsFixed(2)}× · '
            'Click a circle to zoom in, background to reset',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: scheme.onSurfaceVariant,
            ),
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return MouseRegion(
            cursor: SystemMouseCursors.click,
            onHover: (e) {
              final hit = _hitTest(e.localPosition, size);
              if (!identical(hit, _hovered)) {
                setState(() => _hovered = hit);
              }
            },
            onExit: (_) {
              if (_hovered != null) setState(() => _hovered = null);
            },
            child: GestureDetector(
              onTapDown: (d) {
                final hit = _hitTest(d.localPosition, size);
                if (hit == null || identical(hit, _focus)) {
                  _zoomTo(_root);
                } else if (hit.children != null) {
                  _zoomTo(hit);
                } else if (hit.parent != null &&
                    !identical(hit.parent, _focus)) {
                  _zoomTo(hit.parent!);
                } else {
                  _zoomTo(hit);
                }
              },
              child: ClipRect(
                child: ValueListenableBuilder<ZoomView>(
                  valueListenable: _view,
                  builder: (context, view, _) => CustomPaint(
                    size: size,
                    painter: _ZoomablePackPainter(
                      root: _root,
                      nodes: _allNodes,
                      view: view,
                      focus: _focus,
                      prevFocus: _prevFocus,
                      hovered: _hovered,
                      transitionT: _controller.isAnimating
                          ? easeCubicInOut(_controller.value)
                          : 1,
                      palette: _palette,
                      colorScheme: scheme,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, pack), '
          'flutter_d3_interpolate_port (interpolateZoom), '
          'flutter_d3_scale_chromatic_port, and flutter_d3_ease_port. Click '
          'any circle to fly smoothly to it; click background to return.',
    );
  }
}

class _ZoomablePackPainter({
  required final HierarchyCircularNode<_ZoomPackNode> root,
  required final List<HierarchyCircularNode<_ZoomPackNode>> nodes,
  required final ZoomView view,
  required final HierarchyCircularNode<_ZoomPackNode> focus,
  required final HierarchyCircularNode<_ZoomPackNode> prevFocus,
  required final HierarchyCircularNode<_ZoomPackNode>? hovered,
  required final double transitionT,
  required final _PackTheme palette,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final minDim = math.max<double>(20, math.min(size.width, size.height) - 20);
    final (vx, vy, vw) = view;
    final k = minDim / math.max(1e-3, vw);
    final maxDepth = root.height;
    final dark = colorScheme.brightness == Brightness.dark;

    // Background tinted to root depth color (like Observable's pack canvas).
    final bgColor = dark
        ? const Color(0xFF0F172A)
        : _depthFill(0, maxDepth, palette).withValues(alpha: 0.25);
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = bgColor)
      ..save()
      ..translate(size.width * 0.5, size.height * 0.5)
      ..scale(k)
      ..translate(-vx, -vy);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()..style = PaintingStyle.stroke;

    for (final node in nodes) {
      if (node.depth == 0) continue;
      final screenR = node.r * k;
      if (screenR < 0.75) continue;

      final isLeaf = node.children == null;
      final isHovered = identical(node, hovered);
      final isFocus = identical(node, focus);
      final base = _depthFill(node.depth, maxDepth, palette);

      fillPaint.color = isLeaf
          ? (dark
                ? const Color(0xFF1E293B).withValues(alpha: 0.94)
                : Colors.white.withValues(alpha: 0.94))
          : base.withValues(alpha: 0.86);

      strokePaint
        ..color = isHovered
            ? colorScheme.primary
            : isFocus
            ? colorScheme.onSurface.withValues(alpha: 0.65)
            : _labelOn(base).withValues(alpha: isLeaf ? 0.2 : 0.28)
        ..strokeWidth = (isHovered ? 2.4 : (isFocus ? 1.8 : 0.9)) / k;

      final center = Offset(node.x, node.y);
      canvas
        ..drawCircle(center, node.r, fillPaint)
        ..drawCircle(center, node.r, strokePaint);
    }

    canvas.restore();

    // Paint crisp screen-space labels fading smoothly by depth/focus.
    for (final node in nodes) {
      if (node.depth == 0) continue;
      final isDirectChild = identical(node.parent, focus);
      final wasDirectChild = identical(node.parent, prevFocus);
      final isLeafFocus = identical(node, focus) && node.children == null;
      if (!isDirectChild && !wasDirectChild && !isLeafFocus) continue;

      final opacity = isDirectChild || isLeafFocus
          ? transitionT
          : (1 - transitionT);
      if (opacity <= 0.04) continue;

      final sx = (node.x - vx) * k + size.width * 0.5;
      final sy = (node.y - vy) * k + size.height * 0.5;
      final sr = node.r * k;
      if (sr < 14) continue;

      final isLeaf = node.children == null;
      final labelColor = isLeaf
          ? (dark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A))
          : _labelOn(_depthFill(node.depth, maxDepth, palette));

      final tp = TextPainter(
        text: TextSpan(
          text: node.data.name,
          style: TextStyle(
            color: labelColor.withValues(alpha: opacity),
            fontSize: math.min(16, math.max(10, sr * 0.24)),
            fontWeight: isLeaf ? FontWeight.w600 : FontWeight.w700,
            shadows: dark || !isLeaf
                ? [
                    Shadow(
                      color:
                          (labelColor == Colors.white
                                  ? Colors.black
                                  : Colors.white)
                              .withValues(alpha: 0.35 * opacity),
                      blurRadius: 3,
                    ),
                  ]
                : null,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: sr * 1.8);

      tp.paint(canvas, Offset(sx - tp.width * 0.5, sy - tp.height * 0.5));
    }
  }

  @override
  bool shouldRepaint(covariant _ZoomablePackPainter oldDelegate) =>
      view != oldDelegate.view ||
      focus != oldDelegate.focus ||
      prevFocus != oldDelegate.prevFocus ||
      hovered != oldDelegate.hovered ||
      transitionT != oldDelegate.transitionT ||
      palette != oldDelegate.palette ||
      colorScheme != oldDelegate.colorScheme;
}
