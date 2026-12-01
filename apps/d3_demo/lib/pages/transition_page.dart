// Original code, not ported from D3: the d3-transition choreography studio.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:d3_demo/demo_timer_clock.dart';
import 'package:flutter_d3_color_port/flutter_d3_color_port.dart' as d3color;
import 'package:flutter_d3_ease_port/d3_ease.dart' as ease;
import 'package:flutter_d3_interpolate_port/d3_interpolate.dart' as interp;
import 'package:flutter_d3_timer_port/d3_timer.dart' as timer;
import 'package:flutter_d3_transition_port/flutter_d3_transition_port.dart'
    as d3;
import 'package:material_ui/material_ui.dart';

/// The two shapes of the marks.
enum TransitionShape(
  /// The label of the shape selector.
  final String label,
) {
  /// Bars: each mark is a rectangle of its width and height.
  bars('Bars'),

  /// Circles: each mark is a disc of its radius.
  circles('Circles'),
}

/// The layouts of the marks. Each one gives a position, a size and a color
/// to each mark.
enum TransitionLayout(
  /// The label of the layout.
  final String label,
) {
  /// A bar chart along the bottom.
  bars('Bar chart'),

  /// A grid of squares.
  grid('Grid'),

  /// A ring around the center.
  ring('Ring'),

  /// A phyllotaxis spiral.
  spiral('Spiral'),

  /// A sine wave.
  wave('Wave'),
}

/// The easings of the selector: their labels and their typed functions.
final List<(String, ease.EaseFunction)> transitionEases = [
  ('Cubic', ease.easeCubic),
  ('Linear', ease.easeLinear),
  ('Quad', ease.easeQuad),
  ('Sin', ease.easeSin),
  ('Exp', ease.easeExp),
  ('Circle', ease.easeCircle),
  ('Bounce', ease.easeBounce),
  ('Back', ease.easeBackOut.call),
  ('Elastic', ease.easeElasticOut.call),
  ('Poly 4', ease.easePolyInOut.exponent(4).call),
];

/// One mark: a target of the transitions with the fast schedule slot. Its
/// values live in the buffers of [TransitionDemoController] at [index].
final class TransitionMark(
  /// The index of the mark in the buffers.
  final int index,
) with d3.TransitionTarget {
  /// Creates the mark [index].
  this;
}

/// The state of the studio: the marks, their flat buffers, the options and
/// the lifecycle counters. A transition frame changes only the buffers and
/// notifies [frame]; it rebuilds no widget.
final class TransitionDemoController() extends ChangeNotifier {
  /// Places the marks in the first layout.
  this {
    frame.addListener(_publish);
    _place(_layoutValues(TransitionLayout.bars, count.value), count.value);
  }

  /// The most marks of the studio.
  static const capacity = 64;

  /// The marks, in the order of the buffers.
  final List<TransitionMark> marks = [
    for (var i = 0; i < capacity; i++) TransitionMark(i),
  ];

  /// The center x of each mark, in the units of the width.
  final Float64List x = Float64List(capacity);

  /// The center y of each mark, in the units of the height.
  final Float64List y = Float64List(capacity);

  /// The width of each bar, in the units of the width.
  final Float64List w = Float64List(capacity);

  /// The height of each bar, in the units of the height.
  final Float64List h = Float64List(capacity);

  /// The radius of each circle, in the units of the shorter side.
  final Float64List r = Float64List(capacity);

  /// The ARGB color of each mark.
  final Uint32List argb = Uint32List(capacity);

  /// The repaint signal of the scene: one notification for each frame of
  /// the running transitions.
  final d3.TransitionFrameNotifier frame = d3.TransitionFrameNotifier();

  /// The count of the marks on the scene.
  final ValueNotifier<int> count = ValueNotifier(40);

  /// The shape of the marks.
  final ValueNotifier<TransitionShape> shape = ValueNotifier(
    TransitionShape.bars,
  );

  /// The duration of each transition, in milliseconds.
  final ValueNotifier<double> duration = ValueNotifier(900);

  /// The delay between two marks, in milliseconds (`delayBy`).
  final ValueNotifier<double> stagger = ValueNotifier(18);

  /// The index of the easing in [transitionEases].
  final ValueNotifier<int> easeIndex = ValueNotifier(0);

  /// The revision of the lifecycle counters: it changes at most once in a
  /// frame, when an event came.
  final ValueNotifier<int> lifecycle = ValueNotifier(0);

  /// The count of the `start` events.
  int starts = 0;

  /// The count of the `end` events.
  int ends = 0;

  /// The count of the `interrupt` events.
  int interrupts = 0;

  /// The count of the `cancel` events.
  int cancels = 0;

  bool _dirty = false;
  TransitionLayout _layout = TransitionLayout.bars;
  final math.Random _random = math.Random(7);

  /// The layout of the last transition.
  TransitionLayout get layout => _layout;

  /// The marks on the scene.
  List<TransitionMark> get activeMarks => marks.sublist(0, count.value);

  ease.EaseFunction get _ease => transitionEases[easeIndex.value].$2;

  void _publish() {
    if (!_dirty) return;
    _dirty = false;
    lifecycle.value++;
  }

  /// Counts the events of [transition] and repaints with its frames.
  d3.D3Transition<TransitionMark> _track(
    d3.D3Transition<TransitionMark> transition,
  ) => frame.watch(
    transition
        .on('start.count', (_) {
          ++starts;
          _dirty = true;
        })
        .on('end.count', (_) {
          ++ends;
          _dirty = true;
        })
        .on('interrupt.count', (_) {
          ++interrupts;
          _dirty = true;
        })
        .on('cancel.count', (_) {
          ++cancels;
          _dirty = true;
        }),
  );

  /// The values of [layout] for [n] marks: x, y, w, h, r and the ARGB
  /// color of each one.
  ({
    Float64List x,
    Float64List y,
    Float64List w,
    Float64List h,
    Float64List r,
    Uint32List argb,
  })
  _layoutValues(TransitionLayout layout, int n) {
    final x = Float64List(n);
    final y = Float64List(n);
    final w = Float64List(n);
    final h = Float64List(n);
    final r = Float64List(n);
    final argb = Uint32List(n);
    final palette = switch (layout) {
      TransitionLayout.bars => interp.interpolateHcl(
        d3color.color('#4c78a8')!,
        d3color.color('#f58518')!,
      ),
      TransitionLayout.grid => interp.interpolateRgb.gamma(2.2)(
        d3color.color('#1b9e77')!,
        d3color.color('#7570b3')!,
      ),
      TransitionLayout.ring => interp.interpolateHslLong(
        d3color.color('hsl(0, 80%, 55%)')!,
        d3color.color('hsl(330, 80%, 55%)')!,
      ),
      TransitionLayout.spiral => interp.interpolateLab(
        d3color.color('#2c7bb6')!,
        d3color.color('#d7191c')!,
      ),
      TransitionLayout.wave => interp.interpolateCubehelixLong(
        const d3color.Cubehelix(300, 0.5, 0),
        const d3color.Cubehelix(-240, 0.5, 1),
      ),
    };
    final columns = math.sqrt(n * 2).ceil();
    final rows = (n / columns).ceil();
    for (var i = 0; i < n; i++) {
      final f = n == 1 ? 0.5 : i / (n - 1);
      switch (layout) {
        case TransitionLayout.bars:
          final value = 0.15 + 0.75 * (0.5 + 0.5 * math.sin(i * 1.7 + 0.4));
          x[i] = (i + 0.5) / n;
          h[i] = value * 0.85;
          y[i] = 0.95 - h[i] / 2;
          w[i] = 0.7 / n;
          r[i] = math.min(0.45 / n, 0.05) * 1.6;
          argb[i] = _argbOf(palette(value));
        case TransitionLayout.grid:
          final col = i % columns;
          final row = i ~/ columns;
          x[i] = (col + 0.5) / columns;
          y[i] = (row + 0.5) / rows;
          w[i] = 0.7 / columns;
          h[i] = 0.7 / rows;
          r[i] = 0.35 / math.max(columns, rows);
          argb[i] = _argbOf(palette(f));
        case TransitionLayout.ring:
          final angle = 2 * math.pi * i / n - math.pi / 2;
          x[i] = 0.5 + 0.36 * math.cos(angle);
          y[i] = 0.5 + 0.4 * math.sin(angle);
          w[i] = 0.025;
          h[i] = 0.06;
          r[i] = 0.045 * math.min(1, 24 / n) + 0.01;
          argb[i] = _argbOf(palette(f));
        case TransitionLayout.spiral:
          final radius = 0.42 * math.sqrt((i + 0.5) / n);
          final angle = i * math.pi * (3 - math.sqrt(5));
          x[i] = 0.5 + radius * math.cos(angle) * 0.75;
          y[i] = 0.5 + radius * math.sin(angle);
          w[i] = 0.02 + 0.02 * f;
          h[i] = 0.03 + 0.05 * f;
          r[i] = 0.012 + 0.03 * f;
          argb[i] = _argbOf(palette(f));
        case TransitionLayout.wave:
          x[i] = (i + 0.5) / n;
          y[i] = 0.5 + 0.3 * math.sin(f * 4 * math.pi);
          w[i] = 0.6 / n;
          h[i] = 0.08 + 0.1 * (0.5 + 0.5 * math.cos(f * 4 * math.pi));
          r[i] = 0.02 + 0.015 * (0.5 + 0.5 * math.cos(f * 4 * math.pi));
          argb[i] = _argbOf(palette(f));
      }
    }
    return (x: x, y: y, w: w, h: h, r: r, argb: argb);
  }

  static int _argbOf(d3color.Color color) => color.toUiColor().toARGB32();

  void _place(
    ({
      Float64List x,
      Float64List y,
      Float64List w,
      Float64List h,
      Float64List r,
      Uint32List argb,
    })
    values,
    int n,
  ) {
    for (var i = 0; i < n; i++) {
      x[i] = values.x[i];
      y[i] = values.y[i];
      w[i] = values.w[i];
      h[i] = values.h[i];
      r[i] = values.r[i];
      argb[i] = values.argb[i];
    }
  }

  /// The geometry transition of [marks] to [values], with the options of
  /// the studio, on the default channel.
  d3.D3Transition<TransitionMark> _geometry(
    d3.D3Transition<TransitionMark> transition,
    ({
      Float64List x,
      Float64List y,
      Float64List w,
      Float64List h,
      Float64List r,
      Uint32List argb,
    })
    values,
    List<int> order,
  ) => transition
      .tweenBuffer(
        'x',
        x,
        slot: _slot,
        to: (m, _, _) => values.x[order[m.index]],
      )
      .tweenBuffer(
        'y',
        y,
        slot: _slot,
        to: (m, _, _) => values.y[order[m.index]],
      )
      .tweenBuffer(
        'w',
        w,
        slot: _slot,
        to: (m, _, _) => values.w[order[m.index]],
      )
      .tweenBuffer(
        'h',
        h,
        slot: _slot,
        to: (m, _, _) => values.h[order[m.index]],
      )
      .tweenBuffer(
        'r',
        r,
        slot: _slot,
        to: (m, _, _) => values.r[order[m.index]],
      );

  static int _slot(TransitionMark mark, int index, List<TransitionMark> _) =>
      mark.index;

  void _run(
    ({
      Float64List x,
      Float64List y,
      Float64List w,
      Float64List h,
      Float64List r,
      Uint32List argb,
    })
    values,
    List<int> order,
  ) {
    final targets = activeMarks;
    final stagger = this.stagger.value;
    _track(
      _geometry(
        d3
            .transition(targets)
            .delayBy((_, i, _) => i * stagger)
            .duration(duration.value)
            .ease(_ease),
        values,
        order,
      ),
    );
    // The colors run on a named channel of their own: the geometry and the
    // colors do not interrupt each other.
    _track(
      d3
          .transition(targets, name: 'color')
          .delayBy((_, i, _) => i * stagger)
          .duration(duration.value * 1.4)
          .ease(ease.easeSinInOut)
          .tweenArgb(
            'fill',
            argb,
            slot: _slot,
            to: (m, _, _) => values.argb[order[m.index]],
          ),
    );
    _publish();
  }

  List<int> _identity(int n) => [for (var i = 0; i < n; i++) i];

  /// Moves the marks to the next layout.
  void morph() {
    _layout = TransitionLayout
        .values[(_layout.index + 1) % TransitionLayout.values.length];
    final n = count.value;
    _run(_layoutValues(_layout, n), _identity(n));
  }

  /// Moves each mark to the place of another mark of the same layout.
  void shuffle() {
    final n = count.value;
    _run(_layoutValues(_layout, n), _identity(n)..shuffle(_random));
  }

  /// A sequence of three chained transitions: the marks fold to a line,
  /// open into the next layout in reverse order, and flash their colors.
  void chain() {
    final n = count.value;
    final targets = activeMarks;
    final stagger = this.stagger.value;
    final d = duration.value;
    _layout = TransitionLayout
        .values[(_layout.index + 1) % TransitionLayout.values.length];
    final values = _layoutValues(_layout, n);
    final order = _identity(n);
    final fold = d3
        .transition(targets)
        .delayBy((_, i, _) => i * stagger * 0.5)
        .duration(d * 0.5)
        .ease(ease.easeCubicIn)
        .tweenBuffer('y', y, slot: _slot, to: (_, _, _) => 0.5)
        .tweenBuffer('h', h, slot: _slot, to: (_, _, _) => 0.01)
        .tweenBuffer('r', r, slot: _slot, to: (_, _, _) => 0.008);
    final open = _geometry(
      fold.transition().delayBy((_, i, _) => (n - 1 - i) * stagger).ease(_ease),
      values,
      order,
    );
    final flash = open
        .transition()
        .duration(d * 0.6)
        .ease(ease.easeSinInOut)
        .tweenArgb(
          'fill',
          argb,
          slot: _slot,
          to: (m, _, _) => values.argb[m.index],
        );
    _track(fold);
    _track(open);
    _track(flash);
    _publish();
  }

  /// Interrupts the running and scheduled transitions of each channel.
  void interruptAll() {
    d3.interruptAll(marks);
    d3.interruptAll(marks, 'color');
    _publish();
  }

  /// Sets the count of the marks and moves them to the layout.
  void setCount(int value) {
    if (value == count.value) return;
    final old = count.value;
    count.value = value;
    // The new marks grow from the bottom center.
    for (var i = old; i < value; i++) {
      x[i] = 0.5;
      y[i] = 0.95;
      w[i] = 0;
      h[i] = 0;
      r[i] = 0;
    }
    _run(_layoutValues(_layout, value), _identity(value));
  }

  @override
  void dispose() {
    interruptAll();
    frame.dispose();
    count.dispose();
    shape.dispose();
    duration.dispose();
    stagger.dispose();
    easeIndex.dispose();
    lifecycle.dispose();
    super.dispose();
  }
}

/// The number of builds of the controls; the tests read it: a transition
/// frame must not build the controls.
@visibleForTesting
int debugTransitionControlsBuilds = 0;

/// The number of paints of the scene.
@visibleForTesting
int debugTransitionScenePaints = 0;

/// The d3-transition page of the demo: 24 to 64 marks that move, grow and
/// change their color with staggered, chained and interrupted transitions.
class const TransitionDemoPage({
  /// The model of the page, for the tests; the page makes one when null.
  final TransitionDemoController? controller,

  /// The time source of the vsync clock, for the tests; a stopwatch when
  /// null.
  final timer.TimerClock? timeSource,
  super.key,
}) extends StatefulWidget {
  /// Creates the page.
  this;

  @override
  State<TransitionDemoPage> createState() => _TransitionDemoPageState();
}

class _TransitionDemoPageState()
    extends State<TransitionDemoPage>
    with SingleTickerProviderStateMixin {
  late final TransitionDemoController _model =
      widget.controller ?? TransitionDemoController();
  late final d3.TransitionVsync _vsync = d3.TransitionVsync(
    this,
    timeSource: widget.timeSource,
  );
  late final _Sprites _sprites = _Sprites();
  late final _ScenePainter _painter = _ScenePainter(_model, _sprites);
  bool _active = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    if (active == _active) return;
    _active = active;
    if (active) {
      DemoTimerClockCoordinator.activateCustom(_vsync.clock, _vsync.activate);
    } else {
      // The clock change cancels each timer: stop the transitions first.
      _model.interruptAll();
      DemoTimerClockCoordinator.deactivate(
        _vsync.clock,
        onDeactivate: _vsync.deactivate,
      );
    }
  }

  @override
  void dispose() {
    _model.interruptAll();
    if (_active) {
      _active = false;
      DemoTimerClockCoordinator.deactivate(
        _vsync.clock,
        onDeactivate: _vsync.deactivate,
      );
    }
    _vsync.dispose();
    if (widget.controller == null) _model.dispose();
    _sprites.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Transition · a choreography studio',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        const Text(
          'Each mark is a Dart object. Its position, size and color live in '
          'typed buffers that flat tweens write at each vsync frame: the '
          'geometry runs on the default channel and the colors on the named '
          'channel "color", with a staggered delay, a duration and an easing '
          'of d3-ease.',
        ),
        const SizedBox(height: 16),
        _TransitionControls(
          key: const ValueKey('transition.controls'),
          model: _model,
        ),
        const SizedBox(height: 16),
        RepaintBoundary(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: SizedBox(
              height: 380,
              width: double.infinity,
              child: CustomPaint(
                key: const ValueKey('transition.scene'),
                painter: _painter,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _LifecycleCounters(model: _model),
      ],
    ),
  );
}

/// The options and the actions. Each option listens to its own notifier,
/// so a transition frame builds none of them.
class const _TransitionControls({
  required final TransitionDemoController model,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    ++debugTransitionControlsBuilds;
    return Wrap(
      spacing: 16,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ValueListenableBuilder<int>(
          valueListenable: model.count,
          builder: (context, count, _) => SegmentedButton<int>(
            key: const ValueKey('transition.count'),
            segments: const [
              ButtonSegment(value: 24, label: Text('24')),
              ButtonSegment(value: 40, label: Text('40')),
              ButtonSegment(value: 64, label: Text('64')),
            ],
            selected: {count},
            onSelectionChanged: (value) => model.setCount(value.single),
          ),
        ),
        ValueListenableBuilder<TransitionShape>(
          valueListenable: model.shape,
          builder: (context, shape, _) => SegmentedButton<TransitionShape>(
            key: const ValueKey('transition.shape'),
            segments: [
              for (final s in TransitionShape.values)
                ButtonSegment(value: s, label: Text(s.label)),
            ],
            selected: {shape},
            onSelectionChanged: (value) => model.shape.value = value.single,
          ),
        ),
        ValueListenableBuilder<int>(
          valueListenable: model.easeIndex,
          builder: (context, index, _) => DropdownButton<int>(
            key: const ValueKey('transition.ease'),
            value: index,
            items: [
              for (var i = 0; i < transitionEases.length; i++)
                DropdownMenuItem(value: i, child: Text(transitionEases[i].$1)),
            ],
            onChanged: (value) => model.easeIndex.value = value ?? 0,
          ),
        ),
        _SliderOption(
          key: const ValueKey('transition.duration'),
          label: 'Duration',
          unit: 'ms',
          value: model.duration,
          min: 150,
          max: 2500,
        ),
        _SliderOption(
          key: const ValueKey('transition.stagger'),
          label: 'Stagger',
          unit: 'ms',
          value: model.stagger,
          min: 0,
          max: 60,
        ),
        FilledButton.icon(
          key: const ValueKey('transition.morph'),
          onPressed: model.morph,
          icon: const Icon(Icons.auto_awesome_motion),
          label: const Text('Morph Layout'),
        ),
        FilledButton.tonalIcon(
          key: const ValueKey('transition.shuffle'),
          onPressed: model.shuffle,
          icon: const Icon(Icons.shuffle),
          label: const Text('Shuffle'),
        ),
        FilledButton.tonalIcon(
          key: const ValueKey('transition.chain'),
          onPressed: model.chain,
          icon: const Icon(Icons.linear_scale),
          label: const Text('Chain Sequence'),
        ),
        OutlinedButton.icon(
          key: const ValueKey('transition.interrupt'),
          onPressed: model.interruptAll,
          icon: const Icon(Icons.pan_tool_outlined),
          label: const Text('Interrupt Mid-Flight'),
        ),
      ],
    );
  }
}

class const _SliderOption({
  required final String label,
  required final String unit,
  required final ValueNotifier<double> value,
  required final double min,
  required final double max,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 280,
    child: ValueListenableBuilder<double>(
      valueListenable: value,
      builder: (context, v, _) => Row(
        children: [
          SizedBox(width: 120, child: Text('$label ${v.round()} $unit')),
          Expanded(
            child: Slider(
              value: v,
              min: min,
              max: max,
              onChanged: (next) => value.value = next,
            ),
          ),
        ],
      ),
    ),
  );
}

/// The lifecycle counters: the only widget that a transition rebuilds, at
/// most once in a frame with an event.
class const _LifecycleCounters({required final TransitionDemoController model})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: model.lifecycle,
    builder: (context, _, _) => Text(
      'start ${model.starts} · end ${model.ends} · '
      'interrupt ${model.interrupts} · cancel ${model.cancels} · '
      'running ${model.frame.live}',
      key: const ValueKey('transition.lifecycle'),
      style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
    ),
  );
}

/// The two white sprites of the atlas: an antialiased disc and a square.
final class _Sprites() {
  final ui.Image disc = _image(64, (canvas) {
    canvas.drawCircle(
      const Offset(32, 32),
      31,
      Paint()..color = const Color(0xFFFFFFFF),
    );
  });

  final ui.Image square = _image(256, (canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 256, 256),
      Paint()..color = const Color(0xFFFFFFFF),
    );
  });

  static ui.Image _image(int size, void Function(Canvas canvas) draw) {
    final recorder = ui.PictureRecorder();
    draw(Canvas(recorder));
    final picture = recorder.endRecording();
    final image = picture.toImageSync(size, size);
    picture.dispose();
    return image;
  }

  void dispose() {
    disc.dispose();
    square.dispose();
  }
}

/// The scene: one `drawRawAtlas` of the marks from the flat buffers, into
/// typed lists that it keeps. A paint makes no allocation.
final class _ScenePainter(
  final TransitionDemoController model,
  final _Sprites sprites,
) extends CustomPainter {
  this
    : super(repaint: Listenable.merge([model.frame, model.count, model.shape]));

  static const int _capacity = TransitionDemoController.capacity;
  final Paint _paint = Paint()..filterQuality = FilterQuality.medium;
  final Float32List _transforms = Float32List(4 * _capacity);
  final Float32List _rects = Float32List(4 * _capacity);
  final Int32List _colors = Int32List(_capacity);
  late final Uint32List _colorWords = Uint32List.view(_colors.buffer);

  // The views of the first n marks, made once for each count.
  int _n = -1;
  Float32List _transformView = Float32List(0);
  Float32List _rectView = Float32List(0);
  Int32List _colorView = Int32List(0);

  @override
  void paint(Canvas canvas, Size size) {
    ++debugTransitionScenePaints;
    final n = model.count.value;
    if (n != _n) {
      _n = n;
      _transformView = Float32List.sublistView(_transforms, 0, 4 * n);
      _rectView = Float32List.sublistView(_rects, 0, 4 * n);
      _colorView = Int32List.sublistView(_colors, 0, n);
    }
    final width = size.width;
    final height = size.height;
    final unit = math.min(width, height);
    final x = model.x;
    final y = model.y;
    final argb = model.argb;
    final transforms = _transforms;
    final rects = _rects;
    final colors = _colorWords;
    final ui.Image sprite;
    if (model.shape.value == TransitionShape.circles) {
      sprite = sprites.disc;
      final r = model.r;
      for (var i = 0; i < n; i++) {
        final radius = math.max(r[i] * unit, 0.5);
        final o = 4 * i;
        transforms[o] = radius / 32;
        transforms[o + 1] = 0;
        transforms[o + 2] = x[i] * width - radius;
        transforms[o + 3] = y[i] * height - radius;
        rects[o] = 0;
        rects[o + 1] = 0;
        rects[o + 2] = 64;
        rects[o + 3] = 64;
        colors[i] = argb[i];
      }
    } else {
      sprite = sprites.square;
      final w = model.w;
      final h = model.h;
      for (var i = 0; i < n; i++) {
        final bw = math.max(w[i] * width, 0.5);
        final bh = math.max(h[i] * height, 0.5);
        // A sub-rectangle of the white square, scaled to the bar.
        final k = math.max(math.max(bw, bh) / 256, 1 / 256);
        final o = 4 * i;
        transforms[o] = k;
        transforms[o + 1] = 0;
        transforms[o + 2] = x[i] * width - bw / 2;
        transforms[o + 3] = y[i] * height - bh / 2;
        rects[o] = 0;
        rects[o + 1] = 0;
        rects[o + 2] = bw / k;
        rects[o + 3] = bh / k;
        colors[i] = argb[i];
      }
    }
    canvas.drawRawAtlas(
      sprite,
      _transformView,
      _rectView,
      _colorView,
      BlendMode.modulate,
      null,
      _paint,
    );
  }

  @override
  bool shouldRepaint(_ScenePainter oldDelegate) =>
      !identical(oldDelegate.model, model);
}
