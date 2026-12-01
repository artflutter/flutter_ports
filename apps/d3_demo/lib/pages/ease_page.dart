// Original code, not ported from D3: the d3-ease curve and motion laboratory.

import 'dart:typed_data';

import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:material_ui/material_ui.dart';

/// The ten easing families of d3-ease.
enum EaseFamily(
  /// The label of the family selector.
  final String label,
) {
  /// `easeLinear`.
  linear('Linear'),

  /// `easeQuad*`.
  quad('Quad'),

  /// `easeCubic*`.
  cubic('Cubic'),

  /// `easePoly*`, with an exponent.
  poly('Poly'),

  /// `easeSin*`.
  sin('Sin'),

  /// `easeExp*`.
  exp('Exp'),

  /// `easeCircle*`.
  circle('Circle'),

  /// `easeBounce*`.
  bounce('Bounce'),

  /// `easeBack*`, with an overshoot.
  back('Back'),

  /// `easeElastic*`, with an amplitude and a period.
  elastic('Elastic'),
}

/// The three forms of an easing family.
enum EaseMode(
  /// The label of the mode chip.
  final String label,
) {
  /// The `In` form: slow start.
  easeIn('In'),

  /// The `Out` form: slow end.
  easeOut('Out'),

  /// The `InOut` form: slow start and slow end.
  easeInOut('InOut'),
}

/// The state of the lab: the selected easing, its parameters and the
/// sampled curve. Each change bumps [configuration]; nothing here changes
/// per animation frame.
final class EaseDemoController() extends ChangeNotifier {
  /// Builds the first easing and its samples.
  this {
    _rebuild();
  }

  /// The number of intervals of the sampled curve.
  static const samples = 240;

  /// The selected family.
  EaseFamily family = EaseFamily.cubic;

  /// The selected form.
  EaseMode mode = EaseMode.easeInOut;

  /// The exponent of the poly easings.
  double exponent = 3;

  /// The overshoot of the back easings.
  double overshoot = 1.70158;

  /// The amplitude of the elastic easings.
  double amplitude = 1;

  /// The period of the elastic easings.
  double period = 0.3;

  /// The revision of the configuration: the static painters listen to it.
  final configuration = ValueNotifier<int>(0);

  /// The easing of each form of [family], in the order of [EaseMode].
  List<EaseFunction> get eases => _eases;
  List<EaseFunction> _eases = const [];

  /// The selected easing.
  EaseFunction get ease => _eases[mode.index];

  /// `ease(t)` at `samples + 1` values of t from 0 to 1.
  final Float64List values = Float64List(samples + 1);

  /// The central difference `dy/dt` at the same values of t.
  final Float64List velocities = Float64List(samples + 1);

  /// The range of [values], with 0 and 1 included.
  (double, double) valueRange = (0, 1);

  /// The range of [velocities], with 0 included.
  (double, double) velocityRange = (0, 1);

  /// The easing of [family] in the form [form], with the parameters of the
  /// lab. Each result is a typed [EaseFunction].
  EaseFunction easeFor(EaseMode form) => switch (family) {
    EaseFamily.linear => easeLinear,
    EaseFamily.quad => switch (form) {
      EaseMode.easeIn => easeQuadIn,
      EaseMode.easeOut => easeQuadOut,
      EaseMode.easeInOut => easeQuadInOut,
    },
    EaseFamily.cubic => switch (form) {
      EaseMode.easeIn => easeCubicIn,
      EaseMode.easeOut => easeCubicOut,
      EaseMode.easeInOut => easeCubicInOut,
    },
    EaseFamily.poly => switch (form) {
      EaseMode.easeIn => easePolyIn.exponent(exponent).call,
      EaseMode.easeOut => easePolyOut.exponent(exponent).call,
      EaseMode.easeInOut => easePolyInOut.exponent(exponent).call,
    },
    EaseFamily.sin => switch (form) {
      EaseMode.easeIn => easeSinIn,
      EaseMode.easeOut => easeSinOut,
      EaseMode.easeInOut => easeSinInOut,
    },
    EaseFamily.exp => switch (form) {
      EaseMode.easeIn => easeExpIn,
      EaseMode.easeOut => easeExpOut,
      EaseMode.easeInOut => easeExpInOut,
    },
    EaseFamily.circle => switch (form) {
      EaseMode.easeIn => easeCircleIn,
      EaseMode.easeOut => easeCircleOut,
      EaseMode.easeInOut => easeCircleInOut,
    },
    EaseFamily.bounce => switch (form) {
      EaseMode.easeIn => easeBounceIn,
      EaseMode.easeOut => easeBounceOut,
      EaseMode.easeInOut => easeBounceInOut,
    },
    EaseFamily.back => switch (form) {
      EaseMode.easeIn => easeBackIn.overshoot(overshoot).call,
      EaseMode.easeOut => easeBackOut.overshoot(overshoot).call,
      EaseMode.easeInOut => easeBackInOut.overshoot(overshoot).call,
    },
    EaseFamily.elastic => switch (form) {
      EaseMode.easeIn => easeElasticIn.amplitude(amplitude).period(period).call,
      EaseMode.easeOut =>
        easeElasticOut.amplitude(amplitude).period(period).call,
      EaseMode.easeInOut =>
        easeElasticInOut.amplitude(amplitude).period(period).call,
    },
  };

  /// The Dart expression of the selected easing, for the label.
  String get expression {
    final name = family == EaseFamily.linear
        ? 'easeLinear'
        : 'ease${family.label}${mode.label}';
    return switch (family) {
      EaseFamily.poly => '$name.exponent(${_short(exponent)})',
      EaseFamily.back => '$name.overshoot(${_short(overshoot)})',
      EaseFamily.elastic =>
        '$name.amplitude(${_short(amplitude)}).period(${_short(period)})',
      _ => name,
    };
  }

  static String _short(double v) => v.toStringAsFixed(2);

  /// `dy/dt` of the selected easing at [t], by a central difference.
  double velocity(double t) => _derivative(ease, t);

  static double _derivative(EaseFunction f, double t) {
    const h = 1e-3;
    final a = t - h < 0 ? 0.0 : t - h;
    final b = t + h > 1 ? 1.0 : t + h;
    return (f(b) - f(a)) / (b - a);
  }

  void _rebuild() {
    _eases = [for (final form in EaseMode.values) easeFor(form)];
    final f = ease;
    var yMin = 0.0;
    var yMax = 1.0;
    var vMin = 0.0;
    var vMax = 0.0;
    for (var i = 0; i <= samples; i++) {
      final t = i / samples;
      final y = f(t);
      final v = _derivative(f, t);
      values[i] = y;
      velocities[i] = v;
      if (y < yMin) yMin = y;
      if (y > yMax) yMax = y;
      if (v < vMin) vMin = v;
      if (v > vMax) vMax = v;
    }
    valueRange = (yMin, yMax);
    velocityRange = (vMin, vMax <= vMin ? vMin + 1 : vMax);
    configuration.value++;
    notifyListeners();
  }

  /// Selects [value] as the family.
  void selectFamily(EaseFamily value) {
    if (value == family) return;
    family = value;
    _rebuild();
  }

  /// Selects [value] as the form.
  void selectMode(EaseMode value) {
    if (value == mode) return;
    mode = value;
    _rebuild();
  }

  /// Sets the exponent of the poly easings.
  void setExponent(double value) {
    exponent = value;
    _rebuild();
  }

  /// Sets the overshoot of the back easings.
  void setOvershoot(double value) {
    overshoot = value;
    _rebuild();
  }

  /// Sets the amplitude of the elastic easings.
  void setAmplitude(double value) {
    amplitude = value;
    _rebuild();
  }

  /// Sets the period of the elastic easings.
  void setPeriod(double value) {
    period = value;
    _rebuild();
  }

  @override
  void dispose() {
    configuration.dispose();
    super.dispose();
  }
}

/// The number of times that the static curve painter built its paths. The
/// tests read it: an animation frame must not build a path.
@visibleForTesting
int debugEaseCurvePathBuilds = 0;

/// The d3-ease page of the demo: the curve `y(t)`, its velocity `dy/dt`
/// and four motion lanes, driven by one [AnimationController].
class const EaseDemoPage({
  /// The model of the page, for the tests; the page makes one when null.
  final EaseDemoController? controller,
  super.key,
}) extends StatefulWidget {
  /// Creates the page.
  this;

  @override
  State<EaseDemoPage> createState() => _EaseDemoPageState();
}

class _EaseDemoPageState()
    extends State<EaseDemoPage>
    with SingleTickerProviderStateMixin {
  late final EaseDemoController model =
      widget.controller ?? EaseDemoController();
  late final AnimationController clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  final _colors = ValueNotifier<_EaseColors?>(null);
  late final _curve = _CurvePainter(model, _colors);
  late final _cursor = _CursorPainter(model, clock, _colors);
  late final _lanes = _LanesPainter(model, _colors);
  late final _motion = _MotionPainter(model, clock, _colors);
  final _playing = ValueNotifier<bool>(true);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scheme = Theme.of(context).colorScheme;
    final colors = _colorsOf(scheme);
    if (_colors.value != colors) _colors.value = colors;
    // A hidden tab gets TickerMode(enabled: false): stop the clock there and
    // start it again when the tab shows and the lab plays.
    final visible = TickerMode.valuesOf(context).enabled;
    if (!visible) {
      clock.stop(canceled: false);
    } else if (_playing.value && !clock.isAnimating) {
      clock.repeat();
    }
  }

  void _toggle() {
    _playing.value = !_playing.value;
    if (_playing.value) {
      clock.repeat();
    } else {
      clock.stop();
    }
  }

  void _replay() {
    clock.value = 0;
    if (_playing.value) clock.repeat();
  }

  @override
  void dispose() {
    clock.dispose();
    _curve.dispose();
    _lanes.dispose();
    _playing.dispose();
    _colors.dispose();
    if (widget.controller == null) model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ease · a typed easing lab',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        const Text(
          'Pick a family and a form, tune its parameter, and compare the '
          'motion of linear time with In, Out and InOut. The top plot is '
          'y(t), the bottom plot is the velocity dy/dt.',
        ),
        const SizedBox(height: 16),
        _EaseControls(
          key: const ValueKey('ease.controls'),
          model: model,
          playing: _playing,
          onToggle: _toggle,
          onReplay: _replay,
        ),
        const SizedBox(height: 16),
        RepaintBoundary(
          child: SizedBox(
            height: 300,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: CustomPaint(
                    key: const ValueKey('ease.curve'),
                    painter: _curve,
                  ),
                ),
                RepaintBoundary(
                  child: CustomPaint(
                    key: const ValueKey('ease.cursor'),
                    painter: _cursor,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        RepaintBoundary(
          child: SizedBox(
            height: 40,
            width: double.infinity,
            child: ValueListenableBuilder<double>(
              valueListenable: clock,
              builder: (context, t, _) {
                final y = model.ease(t);
                return Text(
                  't = ${t.toStringAsFixed(3)} · '
                  'ease(t) = ${y.toStringAsFixed(3)} · '
                  'dy/dt = ${model.velocity(t).toStringAsFixed(2)}',
                  key: const ValueKey('ease.readout'),
                  style: const TextStyle(
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        RepaintBoundary(
          child: SizedBox(
            height: 4 * _laneHeight,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: CustomPaint(
                    key: const ValueKey('ease.lanes'),
                    painter: _lanes,
                  ),
                ),
                RepaintBoundary(
                  child: CustomPaint(
                    key: const ValueKey('ease.motion'),
                    painter: _motion,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Each lane moves a dot, grows a bar and scales a square by the '
          'eased value. Back and elastic easings leave [0, 1]: the dot '
          'overshoots the track.',
        ),
      ],
    ),
  );
}

const double _laneHeight = 56;

class const _EaseControls({
  required final EaseDemoController model,
  required final ValueNotifier<bool> playing,
  required final VoidCallback onToggle,
  required final VoidCallback onReplay,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final family in EaseFamily.values)
              ChoiceChip(
                key: ValueKey('ease.family.${family.name}'),
                label: Text(family.label),
                selected: model.family == family,
                onSelected: (_) => model.selectFamily(family),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final mode in EaseMode.values)
              ChoiceChip(
                key: ValueKey('ease.mode.${mode.name}'),
                label: Text(mode.label),
                selected: model.mode == mode,
                onSelected: model.family == EaseFamily.linear
                    ? null
                    : (_) => model.selectMode(mode),
              ),
            const SizedBox(width: 8),
            ValueListenableBuilder<bool>(
              valueListenable: playing,
              builder: (context, value, _) => IconButton.filledTonal(
                key: const ValueKey('ease.play'),
                tooltip: value ? 'Pause' : 'Play',
                icon: Icon(value ? Icons.pause : Icons.play_arrow),
                onPressed: onToggle,
              ),
            ),
            IconButton(
              key: const ValueKey('ease.replay'),
              tooltip: 'Replay from t = 0',
              icon: const Icon(Icons.replay),
              onPressed: onReplay,
            ),
          ],
        ),
        if (model.family == EaseFamily.poly)
          _ParameterSlider(
            id: 'exponent',
            label: 'exponent',
            value: model.exponent,
            min: 0.5,
            max: 8,
            onChanged: model.setExponent,
          ),
        if (model.family == EaseFamily.back)
          _ParameterSlider(
            id: 'overshoot',
            label: 'overshoot',
            value: model.overshoot,
            min: 0,
            max: 4,
            onChanged: model.setOvershoot,
          ),
        if (model.family == EaseFamily.elastic) ...[
          _ParameterSlider(
            id: 'amplitude',
            label: 'amplitude',
            value: model.amplitude,
            min: 1,
            max: 3,
            onChanged: model.setAmplitude,
          ),
          _ParameterSlider(
            id: 'period',
            label: 'period',
            value: model.period,
            min: 0.1,
            max: 1,
            onChanged: model.setPeriod,
          ),
        ],
        const SizedBox(height: 4),
        SelectableText(
          model.expression,
          key: const ValueKey('ease.expression'),
          style: const TextStyle(fontFamily: 'monospace'),
        ),
      ],
    ),
  );
}

class const _ParameterSlider({
  required final String id,
  required final String label,
  required final double value,
  required final double min,
  required final double max,
  required final ValueChanged<double> onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(width: 96, child: Text(label)),
      Expanded(
        child: Slider(
          key: ValueKey('ease.slider.$id'),
          value: value.clamp(min, max),
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ),
      SizedBox(width: 48, child: Text(value.toStringAsFixed(2))),
    ],
  );
}

/// The colors of the painters. A record compares by value, so a rebuild
/// with the same theme repaints nothing.
typedef _EaseColors = ({
  Color grid,
  Color axis,
  Color text,
  Color curve,
  Color velocity,
  Color lane,
  Color accent,
});

_EaseColors _colorsOf(ColorScheme scheme) => (
  grid: scheme.outlineVariant,
  axis: scheme.outline,
  text: scheme.onSurfaceVariant,
  curve: scheme.primary,
  velocity: scheme.tertiary,
  lane: scheme.surfaceContainerHighest,
  accent: scheme.secondary,
);

/// The rectangles of the two plots in a canvas of [size].
(Rect, Rect) _plots(Size size) {
  const left = 44.0;
  const right = 12.0;
  final top = Rect.fromLTRB(left, 10, size.width - right, size.height * 0.6);
  final bottom = Rect.fromLTRB(
    left,
    size.height * 0.6 + 22,
    size.width - right,
    size.height - 10,
  );
  return (top, bottom);
}

double _scale(double v, (double, double) range, Rect rect) {
  final (lo, hi) = range;
  return rect.bottom - (v - lo) / (hi - lo) * rect.height;
}

/// The static layer: the grid, the axis labels and the two curves. It
/// repaints when the configuration or the colors change, and builds its
/// paths only then or at a new size.
final class _CurvePainter(
  final EaseDemoController model,
  final ValueNotifier<_EaseColors?> colors,
) extends CustomPainter {
  this : super(repaint: Listenable.merge([model.configuration, colors]));

  final _gridPaint = Paint()..strokeWidth = 1;
  final _curvePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.5
    ..strokeJoin = StrokeJoin.round;
  final _velocityPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..strokeJoin = StrokeJoin.round;
  final _grid = Path();
  final _curve = Path();
  final _velocity = Path();
  final List<TextPainter> _labels = List.generate(
    6,
    (_) => TextPainter(textDirection: TextDirection.ltr),
  );
  final List<Offset> _labelAt = List.filled(6, Offset.zero);
  int _revision = -1;
  Size _size = Size.zero;
  _EaseColors? _builtColors;

  void _build(Size size, _EaseColors c) {
    debugEaseCurvePathBuilds++;
    final (top, bottom) = _plots(size);
    _grid.reset();
    for (var i = 0; i <= 4; i++) {
      final x = top.left + top.width * i / 4;
      _grid
        ..moveTo(x, top.top)
        ..lineTo(x, top.bottom)
        ..moveTo(x, bottom.top)
        ..lineTo(x, bottom.bottom);
    }
    for (final y in [0.0, 1.0]) {
      final py = _scale(y, model.valueRange, top);
      _grid
        ..moveTo(top.left, py)
        ..lineTo(top.right, py);
    }
    final v0 = _scale(0, model.velocityRange, bottom);
    _grid
      ..moveTo(bottom.left, v0)
      ..lineTo(bottom.right, v0);
    _curve.reset();
    _velocity.reset();
    const n = EaseDemoController.samples;
    for (var i = 0; i <= n; i++) {
      final x = top.left + top.width * i / n;
      final y = _scale(model.values[i], model.valueRange, top);
      final v = _scale(model.velocities[i], model.velocityRange, bottom);
      if (i == 0) {
        _curve.moveTo(x, y);
        _velocity.moveTo(x, v);
      } else {
        _curve.lineTo(x, y);
        _velocity.lineTo(x, v);
      }
    }
    final style = TextStyle(color: c.text, fontSize: 11);
    void label(int i, String text, Offset at) {
      _labels[i]
        ..text = TextSpan(text: text, style: style)
        ..layout();
      _labelAt[i] = at;
    }

    final (vLo, vHi) = model.velocityRange;
    label(0, '1', Offset(top.left - 18, _scale(1, model.valueRange, top) - 7));
    label(1, '0', Offset(top.left - 18, _scale(0, model.valueRange, top) - 7));
    label(2, 'y(t)', Offset(top.left + 6, top.top));
    label(3, vHi.toStringAsFixed(1), Offset(4, bottom.top - 7));
    label(4, vLo.toStringAsFixed(1), Offset(4, bottom.bottom - 7));
    label(5, 'dy/dt', Offset(bottom.left + 6, bottom.top - 18));
    _curvePaint.color = c.curve;
    _velocityPaint.color = c.velocity;
    _gridPaint
      ..color = c.grid
      ..style = PaintingStyle.stroke;
    _revision = model.configuration.value;
    _size = size;
    _builtColors = c;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors.value;
    if (c == null) return;
    if (_revision != model.configuration.value ||
        _size != size ||
        _builtColors != c) {
      _build(size, c);
    }
    canvas
      ..drawPath(_grid, _gridPaint)
      ..drawPath(_velocity, _velocityPaint)
      ..drawPath(_curve, _curvePaint);
    for (var i = 0; i < _labels.length; i++) {
      _labels[i].paint(canvas, _labelAt[i]);
    }
  }

  @override
  bool shouldRepaint(covariant _CurvePainter oldDelegate) =>
      oldDelegate.model != model;

  void dispose() {
    for (final label in _labels) {
      label.dispose();
    }
  }
}

/// The moving layer of the plots: the cursor at `(t, ease(t))` and at
/// `(t, dy/dt)`. It repaints at each tick of the clock, with no
/// allocation.
final class _CursorPainter(
  final EaseDemoController model,
  final Animation<double> clock,
  final ValueNotifier<_EaseColors?> colors,
) extends CustomPainter {
  this : super(repaint: clock);

  final _line = Paint()..strokeWidth = 1;
  final _dot = Paint();
  final _ring = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  _EaseColors? _builtColors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors.value;
    if (c == null) return;
    if (_builtColors != c) {
      _line.color = c.axis;
      _dot.color = c.curve;
      _ring.color = c.velocity;
      _builtColors = c;
    }
    final t = clock.value;
    final (top, bottom) = _plots(size);
    final x = top.left + top.width * t;
    final y = _scale(model.ease(t), model.valueRange, top);
    final v = _scale(model.velocity(t), model.velocityRange, bottom);
    canvas
      ..drawLine(Offset(x, top.top), Offset(x, bottom.bottom), _line)
      ..drawCircle(Offset(x, y), 6, _dot)
      ..drawCircle(Offset(x, v), 5, _ring);
  }

  @override
  bool shouldRepaint(covariant _CursorPainter oldDelegate) =>
      oldDelegate.model != model || oldDelegate.clock != clock;
}

const _laneNames = ['linear', 'In', 'Out', 'InOut'];

/// The static layer of the lanes: the tracks and their names.
final class _LanesPainter(
  final EaseDemoController model,
  final ValueNotifier<_EaseColors?> colors,
) extends CustomPainter {
  this : super(repaint: Listenable.merge([model.configuration, colors]));

  final _track = Paint();
  final _selected = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  final List<TextPainter> _names = List.generate(
    4,
    (_) => TextPainter(textDirection: TextDirection.ltr),
  );
  _EaseColors? _builtColors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors.value;
    if (c == null) return;
    if (_builtColors != c) {
      for (var i = 0; i < 4; i++) {
        _names[i]
          ..text = TextSpan(
            text: _laneNames[i],
            style: TextStyle(color: c.text, fontSize: 12),
          )
          ..layout();
      }
      _track.color = c.lane;
      _selected.color = c.accent;
      _builtColors = c;
    }
    final selected = model.family == EaseFamily.linear
        ? 0
        : model.mode.index + 1;
    for (var i = 0; i < 4; i++) {
      final lane = _laneRect(size, i);
      final track = RRect.fromRectAndRadius(lane, const Radius.circular(8));
      canvas.drawRRect(track, _track);
      if (i == selected) canvas.drawRRect(track, _selected);
      _names[i].paint(canvas, Offset(8, lane.center.dy - 8));
    }
  }

  @override
  bool shouldRepaint(covariant _LanesPainter oldDelegate) =>
      oldDelegate.model != model;

  void dispose() {
    for (final name in _names) {
      name.dispose();
    }
  }
}

Rect _laneRect(Size size, int i) =>
    Rect.fromLTWH(56, i * _laneHeight + 6, size.width - 64, _laneHeight - 12);

/// The moving layer of the lanes: a dot, a bar and a scaled square for the
/// eased value of each lane. It repaints at each tick, with no allocation.
final class _MotionPainter(
  final EaseDemoController model,
  final Animation<double> clock,
  final ValueNotifier<_EaseColors?> colors,
) extends CustomPainter {
  this : super(repaint: clock);

  final _bar = Paint();
  final _dot = Paint();
  final _square = Paint();
  _EaseColors? _builtColors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors.value;
    if (c == null) return;
    if (_builtColors != c) {
      _bar.color = c.curve.withValues(alpha: 0.25);
      _dot.color = c.curve;
      _square.color = c.velocity;
      _builtColors = c;
    }
    final t = clock.value;
    final eases = model.eases;
    for (var i = 0; i < 4; i++) {
      final lane = _laneRect(size, i);
      final e = i == 0 ? t : eases[i - 1](t);
      // The track keeps 48 px on the right for the square.
      final track = lane.width - 64;
      final x = lane.left + 12 + track * e;
      canvas
        ..drawRect(
          Rect.fromLTRB(lane.left + 12, lane.top + 8, x, lane.bottom - 8),
          _bar,
        )
        ..drawCircle(Offset(x, lane.center.dy), 8, _dot);
      final side = 6 + 18 * e.clamp(0.0, 1.6);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(lane.right - 26, lane.center.dy),
          width: side,
          height: side,
        ),
        _square,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MotionPainter oldDelegate) =>
      oldDelegate.model != model || oldDelegate.clock != clock;
}
