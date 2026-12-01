// Original code, not ported from D3: Streamgraph Transitions (@d3/streamgraph-transitions).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_ease_port/flutter_d3_ease_port.dart';
import 'package:flutter_d3_interpolate_port/flutter_d3_interpolate_port.dart';
import 'package:flutter_d3_random_port/flutter_d3_random_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:flutter_d3_shape_port/flutter_d3_shape_port.dart';
import 'package:material_ui/material_ui.dart';

const int _layerCount = 16;
const int _sampleCount = 60;

enum _StreamPalette(final String label) {
  cool('Cool'),
  warm('Warm'),
  spectral('Spectral'),
  viridis('Viridis'),
}

final Color Function(double) _coolUi = interpolateCool.toUiColorInterpolator();
final Color Function(double) _warmUi = interpolateWarm.toUiColorInterpolator();
final Color Function(double) _spectralUi = interpolateSpectral
    .toUiColorInterpolator();
final Color Function(double) _viridisUi = interpolateViridis
    .toUiColorInterpolator();

Color _layerColor(int index, _StreamPalette palette) {
  final t = _layerCount <= 1 ? 0.5 : index / (_layerCount - 1);
  return switch (palette) {
    _StreamPalette.cool => _coolUi(0.08 + t * 0.84),
    _StreamPalette.warm => _warmUi(0.08 + t * 0.84),
    _StreamPalette.spectral => _spectralUi(0.06 + t * 0.88),
    _StreamPalette.viridis => _viridisUi(0.08 + t * 0.84),
  };
}

final class const _WaveState(
  final List<StackSeries<List<double>, int>> layers,
  final double minY,
  final double maxY,
);

/// Generates a bumped-wave streamgraph stacked with `stackOffsetWiggle`.
_WaveState _generateWave(int seed) {
  final rng = randomLcg(seed);
  final raw = List<List<double>>.generate(_layerCount, (_) {
    final values = List<double>.filled(_sampleCount, 0);
    for (var bump = 0; bump < 6; bump++) {
      final a = 1 / (0.1 + rng());
      final b = 2 * rng() - 0.5;
      final c = 10 / (0.1 + rng());
      for (var i = 0; i < _sampleCount; i++) {
        final w = (i / _sampleCount - b) * c;
        values[i] += a * math.exp(-w * w);
      }
    }
    return values;
  });

  final rows = List<List<double>>.generate(
    _sampleCount,
    (x) => List<double>.generate(_layerCount, (k) => raw[k][x]),
  );

  final stackGen = stack<List<double>, int>(
    keys: List<int>.generate(_layerCount, (i) => i),
    offset: stackOffsetWiggle,
    order: stackOrderNone,
  );
  final layers = stackGen(rows);

  var minY = double.infinity;
  var maxY = double.negativeInfinity;
  for (final layer in layers) {
    for (final pt in layer.points) {
      if (pt.y0 < minY) minY = pt.y0;
      if (pt.y1 > maxY) maxY = pt.y1;
    }
  }
  return _WaveState(layers, minY, maxY);
}

final _WaveState _initialWave = _generateWave(101);

final class const _InterpPoint(
  final int xIndex,
  final double y0,
  final double y1,
);

/// Static miniature thumbnail for the Streamgraph Transitions gallery card.
class const StreamgraphTransitionsThumbnail({super.key})
    extends StatelessWidget {
  /// Creates a [StreamgraphTransitionsThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _StreamgraphPainter(
        fromWave: _initialWave,
        toWave: _initialWave,
        morphT: 0,
        palette: _StreamPalette.cool,
        hoveredLayer: null,
        compact: true,
      ),
    );
  }
}

/// Interactive Streamgraph Transitions animation
/// (`@d3/streamgraph-transitions`).
class const StreamgraphTransitionsPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [StreamgraphTransitionsPage].
  this;

  @override
  State<StreamgraphTransitionsPage> createState() =>
      _StreamgraphTransitionsPageState();
}

class _StreamgraphTransitionsPageState()
    extends State<StreamgraphTransitionsPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  final ValueNotifier<double> _morphT = ValueNotifier<double>(0);
  final ValueNotifier<int?> _hoveredLayer = ValueNotifier<int?>(null);

  int _seed = 101;
  _WaveState _fromWave = _initialWave;
  late _WaveState _toWave = _generateWave(138);
  _StreamPalette _palette = _StreamPalette.cool;
  bool _playing = true;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 2200),
          )
          ..addListener(_onTick)
          ..addStatusListener(_onStatus)
          ..forward();
  }

  void _onTick() {
    _morphT.value = easeCubicInOut(_controller.value);
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _playing) {
      _advanceWave();
    }
  }

  void _advanceWave() {
    _seed += 37;
    setState(() {
      _fromWave = _toWave;
      _toWave = _generateWave(_seed);
      _morphT.value = 0;
    });
    _controller.forward(from: 0);
  }

  void _morphNow() {
    final curT = _morphT.value;
    // Snapshot current interpolated wave as the new starting state so manual
    // morphs never snap discontinuously.
    final snapLayers = List<StackSeries<List<double>, int>>.generate(
      _layerCount,
      (k) => StackSeries<List<double>, int>(
        k,
        List<StackPoint<List<double>>>.generate(_sampleCount, (x) {
          final a = _fromWave.layers[k][x];
          final b = _toWave.layers[k][x];
          return StackPoint<List<double>>(
            interpolateNumber(a.y0, b.y0)(curT),
            interpolateNumber(a.y1, b.y1)(curT),
            b.data,
          );
        }),
      ),
    );
    final curMin = interpolateNumber(_fromWave.minY, _toWave.minY)(curT);
    final curMax = interpolateNumber(_fromWave.maxY, _toWave.maxY)(curT);

    _seed += 37;
    setState(() {
      _fromWave = _WaveState(snapLayers, curMin, curMax);
      _toWave = _generateWave(_seed);
      _morphT.value = 0;
    });
    _controller.forward(from: 0);
  }

  void _togglePlay() {
    if (_playing) {
      _controller.stop();
      setState(() => _playing = false);
    } else {
      setState(() => _playing = true);
      if (_controller.isCompleted) {
        _advanceWave();
      } else {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..removeStatusListener(_onStatus)
      ..dispose();
    _morphT.dispose();
    _hoveredLayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 480,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.icon(
            onPressed: _togglePlay,
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow, size: 18),
            label: Text(_playing ? 'Pause' : 'Play'),
          ),
          OutlinedButton.icon(
            onPressed: _morphNow,
            icon: const Icon(Icons.waves, size: 16),
            label: const Text('Morph Now'),
          ),
          const SizedBox(width: 4),
          Text(
            'Palette',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final p in _StreamPalette.values)
            ChoiceChip(
              label: Text(p.label),
              selected: _palette == p,
              onSelected: (_) => setState(() => _palette = p),
            ),
        ],
      ),
      readout: ListenableBuilder(
        listenable: Listenable.merge([_morphT, _hoveredLayer]),
        builder: (context, _) {
          final layer = _hoveredLayer.value;
          if (layer == null) {
            return Text(
              '$_layerCount wiggle-offset stream layers · '
              'Palette: ${_palette.label} · Hover any ribbon to isolate.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontFamily: 'monospace',
              ),
            );
          }
          final t = _morphT.value;
          var peak = 0.0;
          var sum = 0.0;
          for (var x = 0; x < _sampleCount; x++) {
            final a = _fromWave.layers[layer][x];
            final b = _toWave.layers[layer][x];
            final y0 = interpolateNumber(a.y0, b.y0)(t);
            final y1 = interpolateNumber(a.y1, b.y1)(t);
            final thickness = (y1 - y0).abs();
            if (thickness > peak) peak = thickness;
            sum += thickness;
          }
          final mean = sum / _sampleCount;
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: _layerColor(layer, _palette),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Layer #${layer + 1}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
              Text(
                'peak ${peak.toStringAsFixed(2)} · '
                'mean ${mean.toStringAsFixed(2)}',
                style: theme.textTheme.labelLarge?.copyWith(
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
          const padV = 18.0;

          void hitTest(Offset local) {
            final t = _morphT.value;
            final xIdx =
                ((local.dx / math.max(1, size.width)) * (_sampleCount - 1))
                    .round()
                    .clamp(0, _sampleCount - 1);
            final minY = interpolateNumber(_fromWave.minY, _toWave.minY)(t);
            final maxY = interpolateNumber(_fromWave.maxY, _toWave.maxY)(t);
            final yScale = scaleLinear(
              domain: [minY, maxY],
              range: [size.height - padV, padV],
            );

            for (var k = _layerCount - 1; k >= 0; k--) {
              final a = _fromWave.layers[k][xIdx];
              final b = _toWave.layers[k][xIdx];
              final y0 = yScale(interpolateNumber(a.y0, b.y0)(t));
              final y1 = yScale(interpolateNumber(a.y1, b.y1)(t));
              final top = math.min(y0, y1);
              final bottom = math.max(y0, y1);
              if (local.dy >= top && local.dy <= bottom) {
                _hoveredLayer.value = k;
                return;
              }
            }
            _hoveredLayer.value = null;
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) => _hoveredLayer.value = null,
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: ListenableBuilder(
                listenable: Listenable.merge([_morphT, _hoveredLayer]),
                builder: (context, _) => CustomPaint(
                  size: size,
                  painter: _StreamgraphPainter(
                    fromWave: _fromWave,
                    toWave: _toWave,
                    morphT: _morphT.value,
                    palette: _palette,
                    hoveredLayer: _hoveredLayer.value,
                    compact: false,
                  ),
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_shape_port (stack, stackOffsetWiggle, area, '
          'curveBasis, toUiPath), flutter_d3_ease_port (easeCubicInOut), '
          'flutter_d3_interpolate_port (interpolateNumber), '
          'flutter_d3_scale_port (scaleLinear), '
          'flutter_d3_scale_chromatic_port (interpolateCool, interpolateWarm, '
          'interpolateSpectral, interpolateViridis), and '
          'flutter_d3_random_port (randomLcg).',
    );
  }
}

class _StreamgraphPainter({
  required final _WaveState fromWave,
  required final _WaveState toWave,
  required final double morphT,
  required final _StreamPalette palette,
  required final int? hoveredLayer,
  required final bool compact,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final padV = compact ? 6.0 : 18.0;
    final xScale = scaleLinear(
      domain: [0, _sampleCount - 1],
      range: [0, size.width],
    );
    final minY = interpolateNumber(fromWave.minY, toWave.minY)(morphT);
    final maxY = interpolateNumber(fromWave.maxY, toWave.maxY)(morphT);
    final yScale = scaleLinear(
      domain: [minY, maxY],
      range: [math.max(padV + 10, size.height - padV), padV],
    );

    final areaGen = area<_InterpPoint>()
      ..x0 = ((d, _, _) => xScale(d.xIndex))
      ..y0 = ((d, _, _) => yScale(d.y0))
      ..y1 = ((d, _, _) => yScale(d.y1))
      ..curve = curveBasis;

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;

    for (var k = 0; k < _layerCount; k++) {
      final pts = List<_InterpPoint>.generate(_sampleCount, (x) {
        final a = fromWave.layers[k][x];
        final b = toWave.layers[k][x];
        return _InterpPoint(
          x,
          interpolateNumber(a.y0, b.y0)(morphT),
          interpolateNumber(a.y1, b.y1)(morphT),
        );
      });

      final path = areaGen.toUiPath(pts);
      final base = _layerColor(k, palette);
      final isHovered = !compact && hoveredLayer == k;
      final dimmed = !compact && hoveredLayer != null && !isHovered;

      fillPaint.color = base.withValues(
        alpha: dimmed ? 0.28 : (isHovered ? 1.0 : 0.92),
      );
      canvas.drawPath(path, fillPaint);

      if (!compact && isHovered) {
        strokePaint.color = Colors.white.withValues(alpha: 0.9);
        canvas.drawPath(path, strokePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StreamgraphPainter oldDelegate) =>
      fromWave != oldDelegate.fromWave ||
      toWave != oldDelegate.toWave ||
      morphT != oldDelegate.morphT ||
      palette != oldDelegate.palette ||
      hoveredLayer != oldDelegate.hoveredLayer ||
      compact != oldDelegate.compact;
}
