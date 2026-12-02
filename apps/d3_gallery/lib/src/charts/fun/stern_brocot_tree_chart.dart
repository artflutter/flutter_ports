// Original code, not ported from D3: Stern-Brocot Tree (@mbostock/stern-brocot-tree).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_path_port/flutter_d3_path_port.dart' as d3p;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart' as d3s;
import 'package:material_ui/material_ui.dart';

final Color Function(double) _treeColorInterp = interpolatePlasma
    .toUiColorInterpolator();

final class _FractionDatum(
  final int p,
  final int q,
  final int leftP,
  final int leftQ,
  final int rightP,
  final int rightQ,
  final String pathCode,
  final List<_FractionDatum> children,
) {
  String get label => '$p/$q';
  double get decimal => p / q;
}

_FractionDatum _buildSternBrocotData(
  int maxDepth, {
  int leftP = 0,
  int leftQ = 1,
  int rightP = 1,
  int rightQ = 0,
  int depth = 0,
  String pathCode = '',
}) {
  final p = leftP + rightP;
  final q = leftQ + rightQ;
  final children = depth >= maxDepth
      ? const <_FractionDatum>[]
      : [
          _buildSternBrocotData(
            maxDepth,
            leftP: leftP,
            leftQ: leftQ,
            rightP: p,
            rightQ: q,
            depth: depth + 1,
            pathCode: '${pathCode}L',
          ),
          _buildSternBrocotData(
            maxDepth,
            leftP: p,
            leftQ: q,
            rightP: rightP,
            rightQ: rightQ,
            depth: depth + 1,
            pathCode: '${pathCode}R',
          ),
        ];
  return _FractionDatum(p, q, leftP, leftQ, rightP, rightQ, pathCode, children);
}

List<int> _continuedFraction(int p, int q) {
  final coeffs = <int>[];
  var a = p;
  var b = q;
  while (b != 0) {
    coeffs.add(a ~/ b);
    final rem = a % b;
    a = b;
    b = rem;
  }
  return coeffs;
}

String _formatContinuedFraction(int p, int q) {
  final c = _continuedFraction(p, q);
  if (c.length <= 1) return '[${c.join()}]';
  return '[${c.first}; ${c.skip(1).join(', ')}]';
}

HierarchyPointNode<_FractionDatum> _layoutSternBrocot(
  int maxDepth,
  Size innerSize,
) {
  final data = _buildSternBrocotData(maxDepth);
  final root = hierarchy<_FractionDatum>(
    data,
    (d) => d.children.isEmpty ? null : d.children,
  );
  return tree<_FractionDatum>(
    size: (math.max(20, innerSize.width), math.max(20, innerSize.height)),
  )(root);
}

/// Static miniature thumbnail for the Stern-Brocot Tree gallery card.
class const SternBrocotTreeThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [SternBrocotTreeThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SternBrocotPainter(
        maxDepth: 4,
        selectedPath: null,
        colorScheme: Theme.of(context).colorScheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive Stern-Brocot rational fraction tree
/// (`@mbostock/stern-brocot-tree`).
class const SternBrocotTreePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [SternBrocotTreePage].
  this;

  @override
  State<SternBrocotTreePage> createState() => _SternBrocotTreePageState();
}

class _SternBrocotTreePageState() extends State<SternBrocotTreePage> {
  int _maxDepth = 4;
  final ValueNotifier<_FractionDatum?> _selected =
      ValueNotifier<_FractionDatum?>(null);

  @override
  void dispose() {
    _selected.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Depth',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 148,
                child: Slider(
                  value: _maxDepth.toDouble(),
                  min: 3,
                  max: 6,
                  divisions: 3,
                  onChanged: (v) {
                    final next = v.round();
                    if (next != _maxDepth) {
                      setState(() => _maxDepth = next);
                      _selected.value = null;
                    }
                  },
                ),
              ),
              Text(
                '$_maxDepth (${(1 << (_maxDepth + 1)) - 1} fractions)',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          if (_selected.value != null)
            FilledButton.tonal(
              onPressed: () => _selected.value = null,
              child: const Text('Clear Selection'),
            ),
        ],
      ),
      readout: ValueListenableBuilder<_FractionDatum?>(
        valueListenable: _selected,
        builder: (context, sel, _) {
          if (sel == null) {
            return Text(
              'Hover or tap any fraction to trace its mediant path from 1/1, '
              'decimal expansion, and continued fraction.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            );
          }
          final pathDisplay = sel.pathCode.isEmpty
              ? 'root'
              : sel.pathCode.split('').join(' → ');
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${sel.label} = ${sel.decimal.toStringAsFixed(6)}',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                  color: scheme.primary,
                ),
              ),
              Text(
                'Mediant (${sel.leftP} + ${sel.rightP}) / '
                '(${sel.leftQ} + ${sel.rightQ})',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurface,
                ),
              ),
              Text(
                'CF ${_formatContinuedFraction(sel.p, sel.q)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                'Path: $pathDisplay',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          const padX = 24.0;
          const padTop = 34.0;
          const padBottom = 34.0;
          final inner = Size(
            math.max(40, size.width - padX * 2),
            math.max(40, size.height - padTop - padBottom),
          );
          final root = _layoutSternBrocot(_maxDepth, inner);
          final nodes = root.descendants();

          void hitTest(Offset local) {
            _FractionDatum? best;
            var bestDist2 = 34.0 * 34.0;
            for (final n in nodes) {
              final dx = (padX + n.x) - local.dx;
              final dy = (padTop + n.y) - local.dy;
              final d2 = dx * dx + dy * dy;
              if (d2 < bestDist2) {
                bestDist2 = d2;
                best = n.data;
              }
            }
            if (_selected.value?.pathCode != best?.pathCode) {
              _selected.value = best;
            }
          }

          return MouseRegion(
            cursor: SystemMouseCursors.click,
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _selected.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _SternBrocotPainter(
                  maxDepth: _maxDepth,
                  selectedPath: _selected,
                  colorScheme: scheme,
                  compact: false,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Every positive rational p/q appears exactly once in lowest terms '
          'as the mediant (a+c)/(b+d) of its left and right ancestors. Built '
          'with flutter_d3_hierarchy_port (hierarchy, tree), '
          'flutter_d3_shape_port (linkVertical), and '
          'flutter_d3_scale_chromatic_port (interpolatePlasma).',
    );
  }
}

class _SternBrocotPainter({
  required final int maxDepth,
  required final ValueNotifier<_FractionDatum?>? selectedPath,
  required final ColorScheme colorScheme,
  required final bool compact,

  /// The device pixel ratio of the view: the thumbnail links are hairlines
  /// whose alpha keeps the ink of their logical width.
  final double devicePixelRatio = 1,
}) extends CustomPainter {
  this : super(repaint: selectedPath);

  @override
  void paint(Canvas canvas, Size size) {
    final padX = compact ? 10.0 : 24.0;
    final padTop = compact ? 12.0 : 34.0;
    final padBottom = compact ? 12.0 : 34.0;
    final inner = Size(
      math.max(20, size.width - padX * 2),
      math.max(20, size.height - padTop - padBottom),
    );
    final root = _layoutSternBrocot(maxDepth, inner);
    final selected = selectedPath?.value;
    final selectedCode = selected?.pathCode;

    bool isAncestor(String code) =>
        selectedCode != null && selectedCode.startsWith(code);

    final linkGen =
        d3s
            .linkVertical<
              HierarchyPointLink<_FractionDatum>,
              HierarchyPointNode<_FractionDatum>
            >()
          ..source = ((l) => l.source)
          ..target = ((l) => l.target)
          ..x = ((n) => padX + n.x)
          ..y = ((n) => padTop + n.y);

    final baseLinkAlpha = selectedCode == null ? 0.75 : 0.35;
    // In the thumbnail, a hairline (width 0, one device pixel) is the
    // cheapest stroke on the web renderer; the alpha scaled by
    // width * devicePixelRatio keeps the ink of the old 1 logical px stroke.
    final baseLinkPaint = Paint()
      ..color = colorScheme.outlineVariant.withValues(
        alpha: compact
            ? (baseLinkAlpha * devicePixelRatio).clamp(0.0, 1.0)
            : baseLinkAlpha,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 0 : 1.35;

    final hiLinkPaint = Paint()
      ..color = colorScheme.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;

    for (final link in root.links()) {
      final onPath =
          isAncestor(link.source.data.pathCode) &&
          isAncestor(link.target.data.pathCode);
      final ctx = d3p.uiPathContext();
      linkGen
        ..context = ctx
        ..call(link);
      canvas.drawPath(ctx.path, onPath ? hiLinkPaint : baseLinkPaint);
    }

    final nodes = root.descendants();
    final isDense = maxDepth >= 6;
    final isMedium = maxDepth == 5;

    for (final node in nodes) {
      final pos = Offset(padX + node.x, padTop + node.y);
      final code = node.data.pathCode;
      final onPath = isAncestor(code);
      final isSelected = selectedCode == code;
      final depthT = maxDepth <= 0 ? 0.0 : node.depth / maxDepth;
      final accent = _treeColorInterp(0.12 + depthT * 0.72);

      if (compact) {
        canvas.drawCircle(
          pos,
          node.depth == 0 ? 3.5 : 2.2,
          Paint()..color = accent,
        );
        continue;
      }

      final showLabel = !isDense || node.depth <= 4 || onPath || isSelected;
      if (!showLabel) {
        canvas.drawCircle(
          pos,
          onPath ? 4.5 : 3.2,
          Paint()
            ..color = onPath
                ? colorScheme.primary
                : accent.withValues(alpha: selectedCode == null ? 0.9 : 0.45),
        );
        continue;
      }

      final fontSize = isSelected
          ? 12.5
          : isDense
          ? (node.depth <= 2 ? 11.0 : 8.5)
          : isMedium
          ? (node.depth <= 3 ? 11.0 : 9.0)
          : 11.5;

      final tp = TextPainter(
        text: TextSpan(
          text: node.data.label,
          style: TextStyle(
            color: isSelected
                ? colorScheme.onPrimary
                : onPath
                ? colorScheme.onPrimaryContainer
                : colorScheme.onSurface,
            fontSize: fontSize,
            fontFamily: 'monospace',
            fontWeight: isSelected || onPath
                ? FontWeight.w800
                : FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final pillW = tp.width + (isMedium || isDense ? 8 : 12);
      final pillH = tp.height + 5;
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: pos, width: pillW, height: pillH),
        const Radius.circular(999),
      );

      final bgColor = isSelected
          ? colorScheme.primary
          : onPath
          ? colorScheme.primaryContainer
          : colorScheme.surfaceContainerLowest;
      final borderColor = isSelected || onPath
          ? colorScheme.primary
          : accent.withValues(alpha: selectedCode == null ? 0.75 : 0.3);

      canvas
        ..drawRRect(rect, Paint()..color = bgColor)
        ..drawRRect(
          rect,
          Paint()
            ..color = borderColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = isSelected || onPath ? 1.8 : 1.1,
        );
      tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _SternBrocotPainter oldDelegate) =>
      maxDepth != oldDelegate.maxDepth ||
      colorScheme != oldDelegate.colorScheme ||
      compact != oldDelegate.compact ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
