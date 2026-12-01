// Original code, not ported from D3: Arc Tween (@d3/arc-tween).

import 'dart:async';
import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart';

const double _tau = 2 * math.pi;

enum _ArcEasing(final String label) {
  cubicInOut('Cubic In-Out'),
  elasticOut('Elastic Out'),
  backInOut('Back In-Out'),
  bounceOut('Bounce Out'),
}

double _applyArcEasing(_ArcEasing easing, double t) => switch (easing) {
  _ArcEasing.cubicInOut => easeCubicInOut(t),
  _ArcEasing.elasticOut => easeElasticOut(t),
  _ArcEasing.backInOut => easeBackInOut(t),
  _ArcEasing.bounceOut => easeBounceOut(t),
};

final Color Function(double) _gaugeColorInterp = interpolateCool
    .toUiColorInterpolator();

/// Static miniature thumbnail for the Arc Tween gallery card.
class const ArcTweenThumbnail({super.key}) extends StatelessWidget {
  /// Creates an [ArcTweenThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ArcTweenThumbnailPainter(
        colorScheme: Theme.of(context).colorScheme,
      ),
    );
  }
}

class _ArcTweenThumbnailPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final outerR = math.min(size.width, size.height) * 0.42;
    final innerR = outerR * 0.66;
    const sampleAngle = _tau * 0.68;

    // The ring and the gauge arc are drawn as stroked circle and arc (cheap
    // analytic shapes) instead of filled `arc()` paths. The round caps stand
    // in for the 4 px corner radius, inset so the arc keeps its angles.
    final midR = (innerR + outerR) / 2;
    final band = outerR - innerR;
    final center = Offset(size.width / 2, size.height / 2);
    final capAngle = midR > 0 ? (band / 2) / midR : 0.0;
    canvas
      ..drawCircle(
        center,
        midR,
        Paint()
          ..color = colorScheme.surfaceContainerHighest
          ..style = PaintingStyle.stroke
          ..strokeWidth = band,
      )
      ..drawArc(
        Rect.fromCircle(center: center, radius: midR),
        -math.pi / 2 + capAngle,
        math.max(0, sampleAngle - 2 * capAngle),
        false,
        Paint()
          ..color = _gaugeColorInterp(0.68)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = band,
      );
  }

  @override
  bool shouldRepaint(covariant _ArcTweenThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Interactive Arc Tween gauge visualization (`@d3/arc-tween`).
class const ArcTweenPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates an [ArcTweenPage].
  this;

  @override
  State<ArcTweenPage> createState() => _ArcTweenPageState();
}

class _ArcTweenPageState()
    extends State<ArcTweenPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..addListener(_onFrame);

  final math.Random _rng = math.Random(7);
  final ValueNotifier<double> _currentAngle = ValueNotifier<double>(
    _tau * 0.127,
  );
  final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');
  final d3fmt.NumberFormat _radFmt = d3fmt.format('.2f');

  _ArcEasing _easing = _ArcEasing.cubicInOut;
  double _fromAngle = _tau * 0.127;
  double _targetAngle = _tau * 0.127;
  bool _playing = true;
  Timer? _autoTimer;

  @override
  void initState() {
    super.initState();
    _scheduleAutoUpdate();
  }

  void _scheduleAutoUpdate() {
    _autoTimer?.cancel();
    _autoTimer = Timer.periodic(const Duration(milliseconds: 1650), (_) {
      if (!mounted || !_playing) return;
      _randomizeTarget();
    });
  }

  void _onFrame() {
    final eased = _applyArcEasing(_easing, _controller.value.clamp(0.0, 1.0));
    final next = (_fromAngle + (_targetAngle - _fromAngle) * eased).clamp(
      0.0,
      _tau,
    );
    _currentAngle.value = next;
  }

  void _tweenTo(double nextAngle) {
    final clamped = nextAngle.clamp(0.02, _tau - 0.02);
    setState(() {
      _fromAngle = _currentAngle.value;
      _targetAngle = clamped;
    });
    _controller
      ..value = 0
      ..forward();
  }

  void _randomizeTarget() {
    // Pick a target at least ~15% away from the current angle so every tween
    // produces a clear, expressive motion.
    var candidate = _rng.nextDouble() * _tau;
    for (var attempt = 0; attempt < 6; attempt++) {
      if ((candidate - _targetAngle).abs() > _tau * 0.15) break;
      candidate = _rng.nextDouble() * _tau;
    }
    _tweenTo(candidate);
  }

  void _togglePlay() {
    setState(() => _playing = !_playing);
    if (_playing) {
      _randomizeTarget();
      _scheduleAutoUpdate();
    } else {
      _autoTimer?.cancel();
      _autoTimer = null;
    }
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _controller
      ..removeListener(_onFrame)
      ..dispose();
    _currentAngle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 460,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.icon(
            onPressed: _togglePlay,
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow, size: 18),
            label: Text(_playing ? 'Pause' : 'Play'),
          ),
          FilledButton.tonalIcon(
            onPressed: _randomizeTarget,
            icon: const Icon(Icons.shuffle, size: 17),
            label: const Text('Randomize target'),
          ),
          const SizedBox(width: 4),
          Text(
            'Easing',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final easing in _ArcEasing.values)
            ChoiceChip(
              label: Text(easing.label),
              selected: _easing == easing,
              onSelected: (_) {
                setState(() => _easing = easing);
                _randomizeTarget();
              },
            ),
        ],
      ),
      readout: ValueListenableBuilder<double>(
        valueListenable: _currentAngle,
        builder: (context, angle, _) {
          final pct = angle / _tau;
          final targetPct = _targetAngle / _tau;
          final deg = (angle * 180 / math.pi).round();
          return Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Angle ${_radFmt(angle)} rad ($deg°)',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Live ${_pctFmt(pct)} → Target ${_pctFmt(targetPct)}',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_easing.label} · click dial to set angle',
                style: theme.textTheme.bodySmall?.copyWith(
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
          final center = Offset(size.width / 2, size.height / 2);

          void setFromPointer(Offset local) {
            final dx = local.dx - center.dx;
            final dy = local.dy - center.dy;
            if (dx * dx + dy * dy < 100) return;
            var angle = math.atan2(dy, dx) + math.pi / 2;
            if (angle < 0) angle += _tau;
            _tweenTo(angle);
          }

          return MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTapDown: (d) => setFromPointer(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _ArcTweenPainter(
                  currentAngle: _currentAngle,
                  targetAngle: _targetAngle,
                  easingLabel: _easing.label,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_shape_port (arc, ArcUiPath.toUiPath), '
          'flutter_d3_ease_port (easeCubicInOut, easeElasticOut, '
          'easeBackInOut, easeBounceOut), flutter_d3_scale_chromatic_port '
          '(interpolateCool), and flutter_d3_format_port.',
    );
  }
}

class _ArcTweenPainter({
  required final ValueNotifier<double> currentAngle,
  required final double targetAngle,
  required final String easingLabel,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: currentAngle);

  static final d3fmt.NumberFormat _pctFmt = d3fmt.format('.1%');
  static final d3fmt.NumberFormat _radFmt = d3fmt.format('.2f');

  @override
  void paint(Canvas canvas, Size size) {
    final outerR = math.min(size.width, size.height) * 0.40;
    final innerR = outerR * 0.68;
    final angle = currentAngle.value.clamp(0.0, _tau);
    final fraction = (angle / _tau).clamp(0.0, 1.0);

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    // Subtle quarter-turn tick marks outside the gauge ring.
    final tickPaint = Paint()
      ..color = colorScheme.outlineVariant
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    const tickLabels = ['0%', '25%', '50%', '75%'];
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 2 - math.pi / 2;
      final p0 = Offset(math.cos(a) * (outerR + 6), math.sin(a) * (outerR + 6));
      final p1 = Offset(
        math.cos(a) * (outerR + 13),
        math.sin(a) * (outerR + 13),
      );
      canvas.drawLine(p0, p1, tickPaint);

      final tp = TextPainter(
        text: TextSpan(
          text: tickLabels[i],
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 10.5,
            fontFamily: 'monospace',
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final lp = Offset(
        math.cos(a) * (outerR + 26) - tp.width / 2,
        math.sin(a) * (outerR + 26) - tp.height / 2,
      );
      tp.paint(canvas, lp);
    }

    // Background track ring.
    final trackArc = arc<double>()
      ..innerRadiusConst(innerR)
      ..outerRadiusConst(outerR)
      ..startAngleConst(0)
      ..endAngleConst(_tau);
    canvas.drawPath(
      trackArc.toUiPath(_tau),
      Paint()..color = colorScheme.surfaceContainerHighest,
    );

    // Foreground animated arc.
    if (angle > 1e-4) {
      final fgArc = arc<double>()
        ..innerRadiusConst(innerR)
        ..outerRadiusConst(outerR)
        ..cornerRadiusConst(math.min<double>(10, (outerR - innerR) * 0.35))
        ..startAngleConst(0)
        ..endAngle = ((a) => a);
      final fgColor = _gaugeColorInterp(0.15 + 0.72 * fraction);
      canvas.drawPath(fgArc.toUiPath(angle), Paint()..color = fgColor);
    }

    // Target indicator dot on the mid-radius track.
    final midR = (innerR + outerR) * 0.5;
    final targetTheta = targetAngle - math.pi / 2;
    final targetCenter = Offset(
      math.cos(targetTheta) * midR,
      math.sin(targetTheta) * midR,
    );
    canvas
      ..drawCircle(
        targetCenter,
        5.5,
        Paint()..color = colorScheme.surfaceContainerLowest,
      )
      ..drawCircle(targetCenter, 3.8, Paint()..color = colorScheme.primary);

    // Center live numeric readout.
    final pctTp = TextPainter(
      text: TextSpan(
        text: _pctFmt(fraction),
        style: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 34,
          fontWeight: FontWeight.w800,
          fontFamily: 'monospace',
          letterSpacing: -1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final radTp = TextPainter(
      text: TextSpan(
        text: '${_radFmt(angle)} rad · ${(angle * 180 / math.pi).round()}°',
        style: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 12.5,
          fontFamily: 'monospace',
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final easeTp = TextPainter(
      text: TextSpan(
        text: easingLabel,
        style: TextStyle(
          color: colorScheme.primary,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    pctTp.paint(canvas, Offset(-pctTp.width / 2, -pctTp.height / 2 - 8));
    radTp.paint(canvas, Offset(-radTp.width / 2, pctTp.height / 2 - 4));
    easeTp.paint(
      canvas,
      Offset(-easeTp.width / 2, pctTp.height / 2 + radTp.height + 2),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ArcTweenPainter oldDelegate) =>
      targetAngle != oldDelegate.targetAngle ||
      easingLabel != oldDelegate.easingLabel ||
      colorScheme != oldDelegate.colorScheme;
}
