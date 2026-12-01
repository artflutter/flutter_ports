// Original code, not ported from D3: Owls to the Max (@mbostock/owls-to-the-max).

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:material_ui/material_ui.dart';

const int _maxLevel = 6;
const int _gridSize = 1 << _maxLevel; // 64
const int _maxLeaves = _gridSize * _gridSize; // 4096
const double _splitAnimDuration = 0.28;

/// Precomputed mipmap pyramid of the procedural owl illustration.
final _OwlPyramid _owlPyramid = _OwlPyramid._build();

final class _OwlPyramid._(
  final List<Uint32List> levels,
  final List<Float32List> variance,
) {
  factory _build() {
    final base = Uint32List(_gridSize * _gridSize);
    for (var gy = 0; gy < _gridSize; gy++) {
      final ny = (gy + 0.5) / _gridSize;
      for (var gx = 0; gx < _gridSize; gx++) {
        final nx = (gx + 0.5) / _gridSize;
        base[gy * _gridSize + gx] = _sampleOwlPixel(nx, ny);
      }
    }

    final levels = List<Uint32List>.generate(
      _maxLevel + 1,
      (lvl) => Uint32List((1 << lvl) * (1 << lvl)),
    );
    levels[_maxLevel] = base;

    for (var lvl = _maxLevel - 1; lvl >= 0; lvl--) {
      final dim = 1 << lvl;
      final childDim = dim << 1;
      final dst = levels[lvl];
      final src = levels[lvl + 1];
      for (var y = 0; y < dim; y++) {
        for (var x = 0; x < dim; x++) {
          final c0 = src[(y * 2) * childDim + (x * 2)];
          final c1 = src[(y * 2) * childDim + (x * 2 + 1)];
          final c2 = src[(y * 2 + 1) * childDim + (x * 2)];
          final c3 = src[(y * 2 + 1) * childDim + (x * 2 + 1)];
          final r =
              (((c0 >> 16) & 0xFF) +
                  ((c1 >> 16) & 0xFF) +
                  ((c2 >> 16) & 0xFF) +
                  ((c3 >> 16) & 0xFF) +
                  2) >>
              2;
          final g =
              (((c0 >> 8) & 0xFF) +
                  ((c1 >> 8) & 0xFF) +
                  ((c2 >> 8) & 0xFF) +
                  ((c3 >> 8) & 0xFF) +
                  2) >>
              2;
          final b =
              ((c0 & 0xFF) + (c1 & 0xFF) + (c2 & 0xFF) + (c3 & 0xFF) + 2) >> 2;
          dst[y * dim + x] = 0xFF000000 | (r << 16) | (g << 8) | b;
        }
      }
    }

    final variance = List<Float32List>.generate(
      _maxLevel,
      (lvl) => Float32List((1 << lvl) * (1 << lvl)),
    );
    for (var lvl = _maxLevel - 1; lvl >= 0; lvl--) {
      final dim = 1 << lvl;
      final childDim = dim << 1;
      final parent = levels[lvl];
      final child = levels[lvl + 1];
      final dst = variance[lvl];
      for (var y = 0; y < dim; y++) {
        for (var x = 0; x < dim; x++) {
          final p = parent[y * dim + x];
          final pr = (p >> 16) & 0xFF;
          final pg = (p >> 8) & 0xFF;
          final pb = p & 0xFF;
          var err = 0.0;
          for (var dy = 0; dy < 2; dy++) {
            for (var dx = 0; dx < 2; dx++) {
              final c = child[(y * 2 + dy) * childDim + (x * 2 + dx)];
              final dr = ((c >> 16) & 0xFF) - pr;
              final dg = ((c >> 8) & 0xFF) - pg;
              final db = (c & 0xFF) - pb;
              err += dr * dr + dg * dg + db * db;
            }
          }
          // Weight slightly by node size so larger rough circles split first.
          final sizeBoost = 1.0 + (_maxLevel - 1 - lvl) * 0.45;
          dst[y * dim + x] = err * sizeBoost;
        }
      }
    }

    return _OwlPyramid._(levels, variance);
  }

  Color colorAt(int level, int gx, int gy) {
    final dim = 1 << level;
    return Color(levels[level][gy * dim + gx]);
  }

  double varianceAt(int level, int gx, int gy) {
    if (level >= _maxLevel) return 0;
    final dim = 1 << level;
    return variance[level][gy * dim + gx];
  }
}

int _packRgb(double r, double g, double b) {
  final ri = r.round().clamp(0, 255);
  final gi = g.round().clamp(0, 255);
  final bi = b.round().clamp(0, 255);
  return 0xFF000000 | (ri << 16) | (gi << 8) | bi;
}

int _lerpRgb(int a, int b, double t) {
  final k = t.clamp(0.0, 1.0);
  final ar = (a >> 16) & 0xFF;
  final ag = (a >> 8) & 0xFF;
  final ab = a & 0xFF;
  final br = (b >> 16) & 0xFF;
  final bg = (b >> 8) & 0xFF;
  final bb = b & 0xFF;
  return _packRgb(ar + (br - ar) * k, ag + (bg - ag) * k, ab + (bb - ab) * k);
}

/// Procedurally samples an iconic great-horned owl perched at twilight in
/// normalized `[0, 1] x [0, 1]` coordinates.
int _sampleOwlPixel(double x, double y) {
  // Twilight indigo-teal sky with soft moon halo behind the owl.
  final skyT = y.clamp(0.0, 1.0);
  var col = _lerpRgb(0xFF162844, 0xFF284D6E, skyT);

  final moonDx = x - 0.78;
  final moonDy = y - 0.19;
  final moonDist = math.sqrt(moonDx * moonDx + moonDy * moonDy);
  if (moonDist < 0.24) {
    final glow = math.pow(1.0 - moonDist / 0.24, 2.2).toDouble();
    col = _lerpRgb(col, 0xFF7CA6C4, glow * 0.42);
  }
  if (moonDist < 0.085) {
    final cutDx = x - 0.815;
    final cutDy = y - 0.17;
    if (math.sqrt(cutDx * cutDx + cutDy * cutDy) > 0.072) {
      col = 0xFFF8E8B0;
    }
  }

  // Rustic perched branch near bottom.
  final branchY = 0.855 + 0.018 * math.sin(x * 7.5);
  if ((y - branchY).abs() < 0.032) {
    final shade = (y - (branchY - 0.032)) / 0.064;
    col = _lerpRgb(0xFF6B482C, 0xFF332012, shade);
  }

  final dx = x - 0.5;
  final adx = dx.abs();

  // Body ellipse.
  final bodyEq =
      (dx * dx) / (0.285 * 0.285) + ((y - 0.62) * (y - 0.62)) / (0.275 * 0.275);
  final inBody = bodyEq <= 1.0;

  // Head dome.
  final headEq =
      (dx * dx) / (0.245 * 0.245) + ((y - 0.34) * (y - 0.34)) / (0.205 * 0.205);
  final inHead = headEq <= 1.0;

  // Pointed ear tufts (horns) rising from upper corners of head.
  final tuftSlope = (0.31 - y) / 0.20;
  final tuftCenterX = 0.155 + (1.0 - tuftSlope) * 0.055;
  final tuftHalfW = (1.0 - tuftSlope) * 0.075;
  final inTuft =
      y >= 0.11 &&
      y <= 0.31 &&
      tuftHalfW > 0 &&
      (adx - tuftCenterX).abs() <= tuftHalfW;

  if (inBody) {
    // Base warm umber plumage.
    final radial = math.sqrt(bodyEq);
    col = _lerpRgb(0xFF9A6A42, 0xFF4C301B, radial * 0.85);

    // Folded side wings.
    final wingDx = adx - 0.21;
    final wingDy = y - 0.63;
    final wingEq =
        (wingDx * wingDx) / (0.11 * 0.11) + (wingDy * wingDy) / (0.22 * 0.22);
    if (wingEq < 1.0) {
      final featherWave = math.sin(y * 58 + adx * 16);
      col = featherWave > 0.35 ? 0xFF6D4728 : 0xFF3E2616;
    } else if (adx < 0.18 && y > 0.48 && y < 0.84) {
      // Cream chest with dark chevron barring.
      final bar = math.sin(y * 62 - adx * 26);
      final chestFade = (adx / 0.18).clamp(0.0, 1.0);
      final cream = _lerpRgb(0xFFF3E5CC, 0xFFD9BE98, chestFade);
      col = bar > 0.45 ? 0xFF5D3A21 : cream;
    }
  }

  if (inTuft) {
    final tShade = ((y - 0.11) / 0.20).clamp(0.0, 1.0);
    col = _lerpRgb(0xFF2F1B0E, 0xFF6A4326, tShade);
  }

  if (inHead) {
    final hRad = math.sqrt(headEq);
    col = _lerpRgb(0xFF8B5D38, 0xFF472C19, hRad * 0.9);
    // Subtle forehead crown streaks.
    if (y < 0.26 && math.sin(dx * 85).abs() > 0.55) {
      col = _lerpRgb(col, 0xFFE6D2B5, 0.35);
    }
  }

  // Facial disc: twin overlapping bright cream circles with dark chestnut rim.
  final discDx = adx - 0.088;
  final discDy = y - 0.355;
  final discDist = math.sqrt(discDx * discDx + discDy * discDy);
  if (discDist < 0.132) {
    if (discDist > 0.114) {
      col = 0xFF3A2213;
    } else {
      final dT = (discDist / 0.114).clamp(0.0, 1.0);
      col = _lerpRgb(0xFFFAF4E8, 0xFFE2D0B6, dT * dT);
    }
  }

  // Expressive amber-gold owl eyes.
  final eyeDx = adx - 0.095;
  final eyeDy = y - 0.348;
  final eyeDist = math.sqrt(eyeDx * eyeDx + eyeDy * eyeDy);
  if (eyeDist < 0.072) {
    if (eyeDist > 0.060) {
      col = 0xFF23160E;
    } else if (eyeDist > 0.031) {
      final irisT = ((eyeDist - 0.031) / 0.029).clamp(0.0, 1.0);
      col = _lerpRgb(0xFFFFCF40, 0xFFD97706, irisT);
    } else {
      col = 0xFF10131A;
    }
    // Crisp specular catchlight on upper-left of each pupil.
    final glintDx = eyeDx + 0.014;
    final glintDy = eyeDy + 0.016;
    if (math.sqrt(glintDx * glintDx + glintDy * glintDy) < 0.015) {
      col = 0xFFFFFFFF;
    }
  }

  // Golden-ochre beak tucked between the eyes.
  if (y >= 0.382 && y <= 0.455) {
    final beakT = (y - 0.382) / (0.455 - 0.382);
    final beakHalfW = (1.0 - beakT) * 0.038;
    if (adx <= beakHalfW) {
      col = _lerpRgb(0xFFF5B041, 0xFFB86B1A, beakT);
    }
  }

  // Small owl talons clutching the branch.
  if ((y - (branchY - 0.018)).abs() < 0.020 && ((adx - 0.085).abs() < 0.036)) {
    col = 0xFFD8A054;
  }

  return col;
}

final class _CircleNode({
  required final int level,
  required final int gx,
  required final int gy,
  required final double bornAt,
}) {
  Color get color => _owlPyramid.colorAt(level, gx, gy);

  double get parentNormX => ((gx >> 1) + 0.5) / (1 << (level - 1));
  double get parentNormY => ((gy >> 1) + 0.5) / (1 << (level - 1));
  double get normX => (gx + 0.5) / (1 << level);
  double get normY => (gy + 0.5) / (1 << level);
  double get normRadius => 0.5 / (1 << level);
}

/// Builds a curated static mid-split quadtree snapshot for the thumbnail.
List<_CircleNode> _buildThumbnailNodes() {
  final nodes = <_CircleNode>[_CircleNode(level: 0, gx: 0, gy: 0, bornAt: -10)];

  // Iteratively split the highest-variance circle ~220 times so the owl's eyes
  // and facial disc emerge in crisp detail while outer sky circles stay large.
  for (var step = 0; step < 220; step++) {
    var bestIdx = -1;
    var bestScore = -1.0;
    for (var i = 0; i < nodes.length; i++) {
      final n = nodes[i];
      if (n.level >= 5) continue;
      final v = _owlPyramid.varianceAt(n.level, n.gx, n.gy);
      final centerDx = n.normX - 0.5;
      final centerDy = n.normY - 0.42;
      final focus =
          1.6 -
          math.min<double>(
            1.2,
            centerDx * centerDx * 4 + centerDy * centerDy * 3,
          );
      final score = v * focus;
      if (score > bestScore) {
        bestScore = score;
        bestIdx = i;
      }
    }
    if (bestIdx < 0) break;
    final target = nodes.removeAt(bestIdx);
    final nl = target.level + 1;
    final bx = target.gx << 1;
    final by = target.gy << 1;
    nodes
      ..add(_CircleNode(level: nl, gx: bx, gy: by, bornAt: -10))
      ..add(_CircleNode(level: nl, gx: bx + 1, gy: by, bornAt: -10))
      ..add(_CircleNode(level: nl, gx: bx, gy: by + 1, bornAt: -10))
      ..add(_CircleNode(level: nl, gx: bx + 1, gy: by + 1, bornAt: -10));
  }
  return nodes;
}

final List<_CircleNode> _staticThumbNodes = _buildThumbnailNodes();

/// Live miniature thumbnail for the Owls to the Max gallery card.
class const OwlsToTheMaxThumbnail({super.key}) extends StatelessWidget {
  /// Creates an [OwlsToTheMaxThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _OwlsPainter(
        nodes: _staticThumbNodes,
        clock: 10,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Interactive quadtree circle-splitting owl art toy
/// (`@mbostock/owls-to-the-max`).
class const OwlsToTheMaxPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates an [OwlsToTheMaxPage].
  this;

  @override
  State<OwlsToTheMaxPage> createState() => _OwlsToTheMaxPageState();
}

class _OwlsToTheMaxPageState()
    extends State<OwlsToTheMaxPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ticker = AnimationController(
    vsync: this,
    duration: const Duration(days: 1),
  )..addListener(_onTick);

  final ValueNotifier<double> _clock = ValueNotifier<double>(0);
  final List<_CircleNode> _nodes = <_CircleNode>[];

  int _splitCount = 0;
  bool _autoSplit = false;
  double _lastAutoSplitAt = 0;
  double _latestAnimEnd = 0;

  @override
  void initState() {
    super.initState();
    _reset(initialReveal: true);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  double get _nowSec =>
      (_ticker.lastElapsedDuration?.inMicroseconds ?? 0) / 1e6;

  void _ensureTicking() {
    if (!_ticker.isAnimating) {
      _ticker.forward(from: _ticker.value);
    }
  }

  void _reset({bool initialReveal = false}) {
    _nodes
      ..clear()
      ..add(_CircleNode(level: 0, gx: 0, gy: 0, bornAt: -10));
    _splitCount = 0;
    _autoSplit = false;
    _lastAutoSplitAt = 0;
    _latestAnimEnd = 0;
    if (initialReveal) {
      // Start with 1 split (4 big circles) so the user immediately sees the
      // interactive circle grid inviting hover/tap splits.
      _splitIndex(0, animate: false);
    }
    _clock.value = _nowSec;
  }

  void _splitIndex(int index, {bool animate = true}) {
    final node = _nodes[index];
    if (node.level >= _maxLevel) return;
    final now = animate ? _nowSec : -10.0;
    final nl = node.level + 1;
    final bx = node.gx << 1;
    final by = node.gy << 1;
    _nodes[index] = _CircleNode(level: nl, gx: bx, gy: by, bornAt: now);
    _nodes
      ..add(_CircleNode(level: nl, gx: bx + 1, gy: by, bornAt: now))
      ..add(_CircleNode(level: nl, gx: bx, gy: by + 1, bornAt: now))
      ..add(_CircleNode(level: nl, gx: bx + 1, gy: by + 1, bornAt: now));
    _splitCount++;
    if (animate) {
      _latestAnimEnd = math.max(_latestAnimEnd, now + _splitAnimDuration);
      _ensureTicking();
    }
  }

  void _splitAll() {
    final now = _nowSec;
    _nodes.clear();
    for (var gy = 0; gy < _gridSize; gy++) {
      for (var gx = 0; gx < _gridSize; gx++) {
        _nodes.add(_CircleNode(level: _maxLevel, gx: gx, gy: gy, bornAt: now));
      }
    }
    _splitCount = (_maxLeaves - 1) ~/ 3;
    _autoSplit = false;
    _latestAnimEnd = now + _splitAnimDuration;
    _ensureTicking();
    setState(() {});
  }

  void _toggleAutoSplit() {
    setState(() {
      _autoSplit = !_autoSplit;
      if (_autoSplit) {
        _lastAutoSplitAt = _nowSec;
        _ensureTicking();
      }
    });
  }

  void _onTick() {
    final now = _nowSec;
    if (_autoSplit && now - _lastAutoSplitAt >= 0.025) {
      _lastAutoSplitAt = now;
      var splitAny = false;
      for (var batch = 0; batch < 3; batch++) {
        var bestIdx = -1;
        var bestVar = -1.0;
        for (var i = 0; i < _nodes.length; i++) {
          final n = _nodes[i];
          if (n.level >= _maxLevel) continue;
          final v = _owlPyramid.varianceAt(n.level, n.gx, n.gy);
          if (v > bestVar) {
            bestVar = v;
            bestIdx = i;
          }
        }
        if (bestIdx < 0) break;
        _splitIndex(bestIdx);
        splitAny = true;
      }
      if (!splitAny) {
        setState(() => _autoSplit = false);
      } else {
        setState(() {});
      }
    }

    _clock.value = now;

    if (!_autoSplit && now > _latestAnimEnd + 0.05) {
      _ticker.stop();
    }
  }

  void _hitSplit(Offset localPos, Size stageSize) {
    const pad = 20.0;
    final side = math.max<double>(
      40,
      math.min(stageSize.width - pad * 2, stageSize.height - pad * 2),
    );
    final ox = (stageSize.width - side) / 2;
    final oy = (stageSize.height - side) / 2;
    final nx = (localPos.dx - ox) / side;
    final ny = (localPos.dy - oy) / side;
    if (nx < 0 || nx > 1 || ny < 0 || ny > 1) return;

    final now = _nowSec;
    for (var i = 0; i < _nodes.length; i++) {
      final n = _nodes[i];
      if (n.level >= _maxLevel) continue;
      // Avoid immediately splitting brand-new children mid-flight.
      if (now - n.bornAt < 0.14) continue;
      final dx = nx - n.normX;
      final dy = ny - n.normY;
      final r = n.normRadius;
      if (dx * dx + dy * dy <= r * r) {
        _splitIndex(i);
        setState(() {});
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pct = (_nodes.length / _maxLeaves * 100).clamp(0.0, 100.0);

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilterChip(
            avatar: Icon(
              _autoSplit ? Icons.pause_rounded : Icons.auto_awesome_rounded,
              size: 16,
            ),
            label: Text(_autoSplit ? 'Pause Auto-Split' : 'Auto-Split'),
            selected: _autoSplit,
            onSelected: (_) => _toggleAutoSplit(),
          ),
          OutlinedButton.icon(
            onPressed: _nodes.length >= _maxLeaves ? null : _splitAll,
            icon: const Icon(Icons.grid_on_rounded, size: 16),
            label: const Text('Split All'),
          ),
          OutlinedButton.icon(
            onPressed: () => setState(() => _reset(initialReveal: true)),
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Reset'),
          ),
        ],
      ),
      readout: Text(
        'Hover or drag across circles to split · '
        'Splits: $_splitCount · '
        'Circles: ${_nodes.length} / $_maxLeaves '
        '(${pct.toStringAsFixed(1)}%)',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(fontFamily: 'monospace', color: scheme.onSurfaceVariant),
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return MouseRegion(
            cursor: SystemMouseCursors.precise,
            onHover: (e) => _hitSplit(e.localPosition, size),
            child: GestureDetector(
              onTapDown: (d) => _hitSplit(d.localPosition, size),
              onPanUpdate: (d) => _hitSplit(d.localPosition, size),
              child: ValueListenableBuilder<double>(
                valueListenable: _clock,
                builder: (context, clock, _) => CustomPaint(
                  size: size,
                  painter: _OwlsPainter(
                    nodes: _nodes,
                    clock: clock,
                    colorScheme: scheme,
                    compact: false,
                  ),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Interactive quadtree circle-splitting art toy modeled after '
          '@mbostock/owls-to-the-max. Each circle stores the mean color of its '
          'subtree in a 6-level 64×64 procedural owl pyramid and splits into '
          'four quadrants with easeCubicOut pop-in animation from '
          'flutter_d3_ease_port.',
    );
  }
}

class _OwlsPainter({
  required final List<_CircleNode> nodes,
  required final double clock,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pad = compact ? 6.0 : 20.0;
    final side = math.max<double>(
      20,
      math.min(size.width - pad * 2, size.height - pad * 2),
    );
    final ox = (size.width - side) / 2;
    final oy = (size.height - side) / 2;

    if (!compact) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(ox - 6, oy - 6, side + 12, side + 12),
          const Radius.circular(14),
        ),
        Paint()..color = colorScheme.surfaceContainerLow.withValues(alpha: 0.7),
      );
    }

    final fillPaint = Paint()..isAntiAlias = true;

    for (final node in nodes) {
      final elapsed = clock - node.bornAt;
      double cx;
      double cy;
      double r;
      if (node.level == 0 || elapsed >= _splitAnimDuration || elapsed < 0) {
        cx = ox + node.normX * side;
        cy = oy + node.normY * side;
        r = node.normRadius * side;
      } else {
        final t = easeCubicOut((elapsed / _splitAnimDuration).clamp(0.0, 1.0));
        final nx = node.parentNormX + (node.normX - node.parentNormX) * t;
        final ny = node.parentNormY + (node.normY - node.parentNormY) * t;
        final startR = node.normRadius * 1.45;
        final nr = startR + (node.normRadius - startR) * t;
        cx = ox + nx * side;
        cy = oy + ny * side;
        r = nr * side;
      }

      // Slight gap between larger circles for the iconic mosaic bead look.
      final gap = compact ? 0.25 : (r > 6 ? 0.65 : 0.2);
      final drawR = math.max<double>(0.6, r - gap);
      fillPaint.color = node.color;
      canvas.drawCircle(Offset(cx, cy), drawR, fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _OwlsPainter oldDelegate) => true;
}
