// Original code, not ported from D3: Tadpoles (@mbostock/tadpoles).

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:material_ui/material_ui.dart';

const int _tailSegments = 12;
const double _wrapMargin = 48;

enum _CursorMode(final String label) {
  none('None'),
  attract('Attract'),
  repel('Repel'),
}

final class _Tadpole({
  required double x,
  required double y,
  required double angle,
  required final double baseSpeed,
  required double phase,
  required final double scale,
}) {
  this {
    final seg = 3.6 * scale;
    final ca = math.cos(angle);
    final sa = math.sin(angle);
    for (var i = 0; i < _tailSegments; i++) {
      px[i] = x - ca * seg * i;
      py[i] = y - sa * seg * i;
    }
  }

  final Float64List px = Float64List(_tailSegments);
  final Float64List py = Float64List(_tailSegments);
  double angle = angle;
  double turnRate = 0;
  double phase = phase;
}

List<_Tadpole> _createSwarm(int count, double width, double height, int seed) {
  final rng = math.Random(seed);
  return List<_Tadpole>.generate(count, (i) {
    final x = rng.nextDouble() * width;
    final y = rng.nextDouble() * height;
    final angle = rng.nextDouble() * math.pi * 2;
    final baseSpeed = 1.85 + rng.nextDouble() * 1.45;
    final phase = rng.nextDouble() * math.pi * 2;
    final scale = 0.85 + rng.nextDouble() * 0.38;
    return _Tadpole(
      x: x,
      y: y,
      angle: angle,
      baseSpeed: baseSpeed,
      phase: phase,
      scale: scale,
    );
  });
}

void _stepSwarm({
  required List<_Tadpole> swarm,
  required double width,
  required double height,
  required double dt,
  required double speedMult,
  required math.Random rng,
  Offset? cursor,
  _CursorMode cursorMode = _CursorMode.none,
}) {
  final step = dt.clamp(0.1, 2.5);
  final wrapW = width + _wrapMargin * 2;
  final wrapH = height + _wrapMargin * 2;

  for (final t in swarm) {
    // Smooth organic wander.
    t
      ..turnRate = (t.turnRate * 0.92) + (rng.nextDouble() - 0.5) * 0.045
      ..angle += t.turnRate * step;

    // Optional cursor attract / repel steering.
    if (cursor != null && cursorMode != _CursorMode.none) {
      final dx = cursor.dx - t.px[0];
      final dy = cursor.dy - t.py[0];
      final distSq = dx * dx + dy * dy;
      if (distSq > 9 && distSq < 260 * 260) {
        final dist = math.sqrt(distSq);
        var desired = math.atan2(dy, dx);
        if (cursorMode == _CursorMode.repel) {
          desired += math.pi;
        }
        var diff = desired - t.angle;
        while (diff > math.pi) {
          diff -= math.pi * 2;
        }
        while (diff < -math.pi) {
          diff += math.pi * 2;
        }
        final strength = (1.0 - dist / 260) * 0.14 * step;
        t.angle += diff * strength;
      }
    }

    final speed = t.baseSpeed * speedMult;
    final move = speed * step;
    final vx = math.cos(t.angle) * move;
    final vy = math.sin(t.angle) * move;

    t.px[0] += vx;
    t.py[0] += vy;

    // Seamless toroidal wraparound (shift entire spine so tails never streak).
    var shiftX = 0.0;
    var shiftY = 0.0;
    if (t.px[0] < -_wrapMargin) {
      shiftX = wrapW;
    } else if (t.px[0] > width + _wrapMargin) {
      shiftX = -wrapW;
    }
    if (t.py[0] < -_wrapMargin) {
      shiftY = wrapH;
    } else if (t.py[0] > height + _wrapMargin) {
      shiftY = -wrapH;
    }
    if (shiftX != 0 || shiftY != 0) {
      for (var j = 0; j < _tailSegments; j++) {
        t.px[j] += shiftX;
        t.py[j] += shiftY;
      }
    }

    // Advance undulation phase proportional to swim speed.
    t.phase += (0.14 + speed * 0.095) * step;

    // Follow-the-leader tail kinematics with lateral sinusoidal wave.
    final segLen = 3.5 * t.scale;
    final perpX = -math.sin(t.angle);
    final perpY = math.cos(t.angle);

    for (var j = 1; j < _tailSegments; j++) {
      var dx = t.px[j] - t.px[j - 1];
      var dy = t.py[j] - t.py[j - 1];
      if (j <= 3) {
        final wave = math.sin(t.phase - j * 0.55) * 0.62 * t.scale * step;
        dx += perpX * wave;
        dy += perpY * wave;
      } else {
        final wave = math.sin(t.phase - j * 0.62) * 0.34 * t.scale * step;
        dx += perpX * wave;
        dy += perpY * wave;
      }
      final d = math.sqrt(dx * dx + dy * dy);
      if (d > 1e-6) {
        final k = segLen / d;
        t.px[j] = t.px[j - 1] + dx * k;
        t.py[j] = t.py[j - 1] + dy * k;
      }
    }
  }
}

/// Builds a deterministic static snapshot of mid-swim tadpoles for the card
/// thumbnail (zero timers or tickers).
List<_Tadpole> _buildStaticThumbSwarm() {
  const w = 300.0;
  const h = 190.0;
  final rng = math.Random(42);
  final swarm = _createSwarm(24, w, h, 17);
  for (var f = 0; f < 60; f++) {
    _stepSwarm(
      swarm: swarm,
      width: w,
      height: h,
      dt: 1,
      speedMult: 1,
      rng: rng,
    );
  }
  return swarm;
}

final List<_Tadpole> _thumbSwarm = _buildStaticThumbSwarm();

/// Live miniature thumbnail for the Tadpoles gallery card.
class const TadpolesThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [TadpolesThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _TadpolesPainter(
        swarm: _thumbSwarm,
        frameTick: 0,
        cursor: null,
        cursorMode: _CursorMode.none,
        colorScheme: scheme,
        compact: true,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
  }
}

/// Interactive swimming tadpoles simulation (`@mbostock/tadpoles`).
class const TadpolesPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [TadpolesPage].
  this;

  @override
  State<TadpolesPage> createState() => _TadpolesPageState();
}

class _TadpolesPageState()
    extends State<TadpolesPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(days: 1),
  )..addListener(_onTick);

  final ValueNotifier<int> _frameTick = ValueNotifier<int>(0);
  final math.Random _rng = math.Random(2025);

  List<_Tadpole> _swarm = <_Tadpole>[];
  Size _stageSize = const Size(860, 480);
  int _count = 64;
  double _speed = 1;
  bool _playing = true;
  _CursorMode _cursorMode = _CursorMode.attract;
  Offset? _cursor;
  int _lastUs = 0;

  @override
  void initState() {
    super.initState();
    _swarm = _createSwarm(_count, _stageSize.width, _stageSize.height, 91);
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    _frameTick.dispose();
    super.dispose();
  }

  void _syncCount(int nextCount) {
    setState(() {
      _count = nextCount;
      if (_swarm.length < nextCount) {
        final extra = _createSwarm(
          nextCount - _swarm.length,
          _stageSize.width,
          _stageSize.height,
          nextCount * 13 + _frameTick.value,
        );
        _swarm.addAll(extra);
      } else if (_swarm.length > nextCount) {
        _swarm.removeRange(nextCount, _swarm.length);
      }
    });
  }

  void _togglePlay() {
    setState(() {
      _playing = !_playing;
      if (_playing) {
        _lastUs = 0;
        _controller.repeat();
      } else {
        _controller.stop();
      }
    });
  }

  void _onTick() {
    if (!_playing) return;
    final nowUs = _controller.lastElapsedDuration?.inMicroseconds ?? 0;
    final dt = _lastUs == 0
        ? 1.0
        : ((nowUs - _lastUs) / 16666.7).clamp(0.2, 2.2);
    _lastUs = nowUs;

    _stepSwarm(
      swarm: _swarm,
      width: _stageSize.width,
      height: _stageSize.height,
      dt: dt,
      speedMult: _speed,
      rng: _rng,
      cursor: _cursor,
      cursorMode: _cursorMode,
    );
    _frameTick.value++;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelMedium
        ?.copyWith(fontWeight: FontWeight.w600);

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 480,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.tonalIcon(
            onPressed: _togglePlay,
            icon: Icon(
              _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: 18,
            ),
            label: Text(_playing ? 'Pause' : 'Play'),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Count: $_count', style: labelStyle),
              SizedBox(
                width: 120,
                child: Slider(
                  value: _count.toDouble(),
                  min: 20,
                  max: 120,
                  divisions: 20,
                  onChanged: (v) => _syncCount(v.round()),
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Speed: ${_speed.toStringAsFixed(1)}×', style: labelStyle),
              SizedBox(
                width: 110,
                child: Slider(
                  value: _speed,
                  min: 0.4,
                  max: 2.4,
                  divisions: 20,
                  onChanged: (v) => setState(() => _speed = v),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Cursor', style: labelStyle),
              for (final mode in _CursorMode.values)
                ChoiceChip(
                  label: Text(mode.label),
                  selected: _cursorMode == mode,
                  onSelected: (_) => setState(() => _cursorMode = mode),
                ),
            ],
          ),
        ],
      ),
      readout: Text(
        '$_count swimming tadpoles · speed ${_speed.toStringAsFixed(1)}× · '
        'cursor: ${_cursorMode.label.toLowerCase()} '
        '(hover or drag across the pond)',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(fontFamily: 'monospace', color: scheme.onSurfaceVariant),
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          _stageSize = Size(
            math.max<double>(100, constraints.maxWidth),
            math.max<double>(100, constraints.maxHeight),
          );
          return MouseRegion(
            onHover: (e) => _cursor = e.localPosition,
            onExit: (_) => _cursor = null,
            child: GestureDetector(
              onPanStart: (d) => _cursor = d.localPosition,
              onPanUpdate: (d) => _cursor = d.localPosition,
              onPanEnd: (_) => _cursor = null,
              child: ValueListenableBuilder<int>(
                valueListenable: _frameTick,
                builder: (context, tick, _) => CustomPaint(
                  size: _stageSize,
                  painter: _TadpolesPainter(
                    swarm: _swarm,
                    frameTick: tick,
                    cursor: _cursor,
                    cursorMode: _cursorMode,
                    colorScheme: scheme,
                    compact: false,
                    devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Modeled after Mike Bostock’s @mbostock/tadpoles. Each tadpole '
          'combines an oval head with a 12-segment follow-the-leader tail '
          'driven by a velocity-coupled sinusoidal wave, toroidal wraparound '
          'boundaries, and optional cursor attract/repel steering.',
    );
  }
}

class _TadpolesPainter({
  required final List<_Tadpole> swarm,
  required final int frameTick,
  required final Offset? cursor,
  required final _CursorMode cursorMode,
  required final ColorScheme colorScheme,
  required final bool compact,
  required final double devicePixelRatio,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dark = colorScheme.brightness == Brightness.dark;
    final bgColor = dark ? const Color(0xFF0A1220) : const Color(0xFFF3F7FA);
    final bodyColor = dark ? const Color(0xFFE2ECF8) : const Color(0xFF151E29);

    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = bgColor);

    if (compact) {
      canvas.scale(size.width / 300.0, size.height / 190.0);
    }

    // Subtle cursor ripple ring when Attract or Repel is active.
    if (!compact && cursorMode != _CursorMode.none) {
      if (cursor case final pos?) {
        final accent = cursorMode == _CursorMode.attract
            ? colorScheme.primary
            : colorScheme.tertiary;
        canvas
          ..drawCircle(
            pos,
            44,
            Paint()
              ..color = accent.withValues(alpha: 0.14)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4,
          )
          ..drawCircle(
            pos,
            18,
            Paint()..color = accent.withValues(alpha: 0.10),
          );
      }
    }

    final headPaint = Paint()
      ..color = bodyColor
      ..isAntiAlias = true;
    final tailPaint = Paint()
      ..color = bodyColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // A thin tail segment (up to 1 logical px on the thumbnail, 0.6 on the
    // page) is a hairline, the cheapest stroke on the web renderer; its
    // alpha keeps the ink of the old width. The thumbnail draws in a scaled
    // canvas, so its logical width is the tail width times that scale.
    final strokeScale = compact
        ? math.sqrt(size.width / 300.0 * size.height / 190.0)
        : 1.0;
    final hairlineMax = compact ? 1.0 : 0.6;

    for (final t in swarm) {
      // Tapered undulating tail segments from neck to tip.
      for (var j = 1; j < _tailSegments; j++) {
        final frac = 1.0 - (j - 1) / (_tailSegments - 1);
        final w = (0.7 + 3.6 * frac * frac) * t.scale;
        final alpha = 0.38 + 0.62 * frac;
        final logicalW = w * strokeScale;
        if (logicalW <= hairlineMax) {
          tailPaint
            ..strokeWidth = 0
            ..color = bodyColor.withValues(
              alpha: (alpha * logicalW * devicePixelRatio).clamp(0.0, 1.0),
            );
        } else {
          tailPaint
            ..strokeWidth = w
            ..color = bodyColor.withValues(alpha: alpha);
        }
        canvas.drawLine(
          Offset(t.px[j - 1], t.py[j - 1]),
          Offset(t.px[j], t.py[j]),
          tailPaint,
        );
      }

      // Oval head rotated along swim heading.
      final headAngle = math.atan2(t.py[0] - t.py[1], t.px[0] - t.px[1]);
      canvas
        ..save()
        ..translate(t.px[0], t.py[0])
        ..rotate(headAngle)
        ..drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: 12.2 * t.scale,
            height: 7.4 * t.scale,
          ),
          headPaint,
        )
        ..restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TadpolesPainter oldDelegate) =>
      frameTick != oldDelegate.frameTick ||
      cursor != oldDelegate.cursor ||
      cursorMode != oldDelegate.cursorMode ||
      colorScheme != oldDelegate.colorScheme ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
