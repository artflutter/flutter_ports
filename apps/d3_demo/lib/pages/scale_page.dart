// Original code, not ported from D3: flutter_d3_scale_port interactive demo.

import 'dart:math' as math;

import 'package:flutter_d3_color_port/flutter_d3_color_port.dart' as d3_color;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart'
    as d3_chromatic;
import 'package:flutter_d3_scale_port/d3_scale.dart' as d3_scale;
import 'package:material_ui/material_ui.dart';

enum _ScaleFamily(final String label) {
  continuous('Continuous'),
  time('Time / UTC'),
  band('Band / Point'),
  color('Color Ramp'),
}

enum _ContinuousKind(final String label, final String apiName) {
  linear('Linear', 'scaleLinear'),
  log('Log', 'scaleLog'),
  sqrt('Sqrt', 'scaleSqrt'),
  symlog('Symlog', 'scaleSymlog'),
}

enum _ColorKind(final String label, final String apiName) {
  sequential('Sequential', 'scaleSequential'),
  diverging('Diverging', 'scaleDiverging'),
  quantize('Quantize', 'scaleQuantize'),
  quantile('Quantile', 'scaleQuantile'),
  threshold('Threshold', 'scaleThreshold'),
}

const List<String> _bandCategories = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<double> _bandValues = <double>[42, 68, 55, 91, 77, 38, 63];

const List<double> _quantileSample = <double>[
  2,
  5,
  8,
  11,
  14,
  19,
  23,
  27,
  34,
  41,
  52,
  68,
  85,
  96,
];

/// Interactive showcase of `flutter_d3_scale_port`: live scale laboratory
/// covering continuous (`Linear`, `Log`, `Sqrt`, `Symlog`), `ScaleTime` /
/// `ScaleUtc`, `ScaleBand` / `ScalePoint` bar layout with padding/align/round
/// controls, and `ScaleSequential` / `ScaleDiverging` / `ScaleQuantize` /
/// `ScaleQuantile` / `ScaleThreshold` color ramps via
/// `flutter_d3_scale_chromatic_port`, with live ticks, `nice()`, `clamp()`,
/// and interactive cursor `call(x)` + `invert(y)` readouts.
class const ScaleDemoPage({super.key}) extends StatefulWidget {
  /// Creates the `d3-scale` demo page.
  this;

  @override
  State<ScaleDemoPage> createState() => _ScaleDemoPageState();
}

class _ScaleDemoPageState() extends State<ScaleDemoPage> {
  _ScaleFamily _family = _ScaleFamily.continuous;
  _ContinuousKind _continuous = _ContinuousKind.linear;
  bool _isUtc = true;
  bool _isPoint = false;
  _ColorKind _colorKind = _ColorKind.sequential;

  bool _nice = false;
  bool _clamp = false;
  double _symlogC = 1;
  int _tickCount = 8;

  // Band / Point controls.
  double _paddingInner = 0.2;
  double _paddingOuter = 0.15;
  double _align = 0.5;
  bool _round = false;

  // Normalized cursor position in [0, 1] across the interactive canvas.
  double _cursorFraction = 0.42;

  int _fontGeneration = 0;

  void _onSystemFontsChange() => setState(() => _fontGeneration++);

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_onSystemFontsChange);
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_onSystemFontsChange);
    super.dispose();
  }

  d3_scale.ContinuousScale<num, double> _buildContinuous(double width) {
    final w = math.max<double>(1, width);
    switch (_continuous) {
      case _ContinuousKind.linear:
        final s = d3_scale.scaleLinear(domain: [3.2, 94.7], range: [0, w])
          ..clamp = _clamp;
        if (_nice) s.nice(_tickCount);
        return s;
      case _ContinuousKind.log:
        final s = d3_scale.scaleLog(domain: [1.4, 870], range: [0, w])
          ..clamp = _clamp;
        if (_nice) s.nice();
        return s;
      case _ContinuousKind.sqrt:
        final s = d3_scale.scaleSqrt(domain: [0, 95], range: [0, w])
          ..clamp = _clamp;
        if (_nice) s.nice(_tickCount);
        return s;
      case _ContinuousKind.symlog:
        final s = d3_scale.scaleSymlog(domain: [-85, 85], range: [0, w])
          ..constant = _symlogC
          ..clamp = _clamp;
        if (_nice) s.nice(_tickCount);
        return s;
    }
  }

  List<double> _continuousTicks(d3_scale.ContinuousScale<num, double> scale) =>
      switch (scale) {
        final d3_scale.ScaleLinear<double> s => s.ticks(_tickCount),
        final d3_scale.ScaleLog<double> s => s.ticks(_tickCount),
        final d3_scale.ScalePow<double> s => s.ticks(_tickCount),
        final d3_scale.ScaleSymlog<double> s => s.ticks(_tickCount),
        _ => const <double>[],
      };

  String Function(num) _continuousFormat(
    d3_scale.ContinuousScale<num, double> scale,
  ) => switch (scale) {
    final d3_scale.ScaleLinear<double> s => s.tickFormat(_tickCount),
    final d3_scale.ScaleLog<double> s => s.tickFormat(_tickCount),
    final d3_scale.ScalePow<double> s => s.tickFormat(_tickCount),
    final d3_scale.ScaleSymlog<double> s => s.tickFormat(_tickCount),
    _ => (v) => v.toStringAsFixed(1),
  };

  d3_scale.ScaleTime<double> _buildTime(double width) {
    final w = math.max<double>(1, width);
    final s =
        (_isUtc
              ? d3_scale.scaleUtc(
                  domain: [
                    DateTime.utc(2024, 1, 12, 6),
                    DateTime.utc(2024, 11, 22, 18),
                  ],
                  range: [0, w],
                )
              : d3_scale.scaleTime(
                  domain: [
                    DateTime(2024, 1, 12, 6),
                    DateTime(2024, 11, 22, 18),
                  ],
                  range: [0, w],
                ))
          ..clamp = _clamp;
    if (_nice) s.nice(_tickCount);
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Continuous, Time, Band & Color Scales Laboratory',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Explore statically typed d3-scale v4.0.2 mappings: continuous '
          'transforms, native DateTime/UTC scales, band/point layouts, and '
          'chromatic color ramps with live ticks, nice(), clamp(), and '
          'call(x) / invert(y) inspection.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final fam in _ScaleFamily.values)
              ChoiceChip(
                label: Text(fam.label),
                selected: _family == fam,
                onSelected: (_) => setState(() => _family = fam),
              ),
          ],
        ),
        const SizedBox(height: 16),
        switch (_family) {
          _ScaleFamily.continuous => _buildContinuousCard(context),
          _ScaleFamily.time => _buildTimeCard(context),
          _ScaleFamily.band => _buildBandCard(context),
          _ScaleFamily.color => _buildColorCard(context),
        },
      ],
    );
  }

  Widget _buildContinuousCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final scale = _buildContinuous(1000);
    final domain = scale.domain;
    final ticks = _continuousTicks(scale);
    final fmt = _continuousFormat(scale);

    // Probe beyond domain ends by 10% so clamp() has a visible effect.
    final d0 = domain.first.toDouble();
    final d1 = domain.last.toDouble();
    final span = d1 - d0;
    final probeX = _continuous == _ContinuousKind.log
        ? d0 * math.pow(d1 / d0, _cursorFraction)
        : d0 - span * 0.1 + span * 1.2 * _cursorFraction;
    final mappedY = scale(probeX);
    final invertedX = scale.invert(mappedY);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final k in _ContinuousKind.values)
                  ChoiceChip(
                    label: Text(k.label),
                    selected: _continuous == k,
                    onSelected: (_) => setState(() => _continuous = k),
                  ),
                FilterChip(
                  label: const Text('nice()'),
                  selected: _nice,
                  onSelected: (v) => setState(() => _nice = v),
                ),
                FilterChip(
                  label: const Text('clamp()'),
                  selected: _clamp,
                  onSelected: (v) => setState(() => _clamp = v),
                ),
              ],
            ),
            if (_continuous == _ContinuousKind.symlog) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  SizedBox(
                    width: 110,
                    child: Text('constant = ${_symlogC.toStringAsFixed(1)}'),
                  ),
                  Expanded(
                    child: Slider(
                      value: _symlogC,
                      min: 0.2,
                      max: 20,
                      onChanged: (v) => setState(() => _symlogC = v),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                SizedBox(width: 110, child: Text('ticks = $_tickCount')),
                Expanded(
                  child: Slider(
                    value: _tickCount.toDouble(),
                    min: 3,
                    max: 14,
                    divisions: 11,
                    onChanged: (v) => setState(() => _tickCount = v.round()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _InteractiveCanvas(
              height: 220,
              onFractionChanged: (f) => setState(() => _cursorFraction = f),
              builder: (width) {
                final s = _buildContinuous(width);
                final t = _continuousTicks(s);
                final f = _continuousFormat(s);
                return CustomPaint(
                  size: Size(width, 220),
                  painter: _ContinuousPainter(
                    scale: s,
                    ticks: t,
                    format: f,
                    cursorFraction: _cursorFraction,
                    isLog: _continuous == _ContinuousKind.log,
                    primary: cs.primary,
                    onSurface: cs.onSurface,
                    gridColor: cs.outlineVariant,
                    fontGeneration: _fontGeneration,
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _ReadoutChip('API', _continuous.apiName),
                _ReadoutChip(
                  'domain',
                  '[${d0.toStringAsFixed(2)}, ${d1.toStringAsFixed(2)}]',
                ),
                _ReadoutChip(
                  'call(x)',
                  '${probeX.toStringAsFixed(2)} → '
                      '${mappedY.toStringAsFixed(1)} px',
                ),
                _ReadoutChip(
                  'invert(y)',
                  '${mappedY.toStringAsFixed(1)} px → '
                      '${invertedX.toStringAsFixed(2)}',
                ),
                _ReadoutChip(
                  'ticks (${ticks.length})',
                  ticks.map(fmt).join(', '),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final scale = _buildTime(1000);
    final d = scale.domain;
    final t0 = d.first.millisecondsSinceEpoch;
    final t1 = d.last.millisecondsSinceEpoch;
    final probeDate = DateTime.fromMillisecondsSinceEpoch(
      (t0 + (t1 - t0) * _cursorFraction).round(),
      isUtc: _isUtc,
    );
    final mappedY = scale(probeDate);
    final inverted = scale.invert(mappedY);
    final ticks = scale.ticks(_tickCount);
    final fmt = scale.tickFormat(_tickCount);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('scaleUtc'),
                  selected: _isUtc,
                  onSelected: (_) => setState(() => _isUtc = true),
                ),
                ChoiceChip(
                  label: const Text('scaleTime (Local)'),
                  selected: !_isUtc,
                  onSelected: (_) => setState(() => _isUtc = false),
                ),
                FilterChip(
                  label: const Text('nice()'),
                  selected: _nice,
                  onSelected: (v) => setState(() => _nice = v),
                ),
                FilterChip(
                  label: const Text('clamp()'),
                  selected: _clamp,
                  onSelected: (v) => setState(() => _clamp = v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _InteractiveCanvas(
              height: 150,
              onFractionChanged: (f) => setState(() => _cursorFraction = f),
              builder: (width) {
                final s = _buildTime(width);
                final ts = s.ticks(_tickCount);
                final f = s.tickFormat(_tickCount);
                return CustomPaint(
                  size: Size(width, 150),
                  painter: _TimeAxisPainter(
                    scale: s,
                    ticks: ts,
                    format: f,
                    cursorFraction: _cursorFraction,
                    primary: cs.primary,
                    onSurface: cs.onSurface,
                    gridColor: cs.outlineVariant,
                    fontGeneration: _fontGeneration,
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _ReadoutChip('API', _isUtc ? 'scaleUtc' : 'scaleTime'),
                _ReadoutChip(
                  'call(DateTime)',
                  '${probeDate.toIso8601String().substring(0, 16)} → '
                      '${mappedY.toStringAsFixed(1)} px',
                ),
                _ReadoutChip(
                  'invert(y)',
                  '${mappedY.toStringAsFixed(1)} px → '
                      '${inverted.toIso8601String().substring(0, 16)}',
                ),
                _ReadoutChip(
                  'ticks (${ticks.length})',
                  ticks.map(fmt).join(' · '),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBandCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final band =
        d3_scale.scaleBand<String>(domain: _bandCategories, range: [0, 600])
          ..paddingInner = _paddingInner
          ..paddingOuter = _paddingOuter
          ..align = _align
          ..round = _round;
    final point =
        d3_scale.scalePoint<String>(domain: _bandCategories, range: [0, 600])
          ..padding = _paddingOuter
          ..align = _align
          ..round = _round;

    final idx = (_cursorFraction * _bandCategories.length).floor().clamp(
      0,
      _bandCategories.length - 1,
    );
    final selectedCat = _bandCategories[idx];
    final pos = _isPoint ? point(selectedCat)! : band(selectedCat)!;
    final bw = _isPoint ? 0.0 : band.bandwidth;
    final step = _isPoint ? point.step : band.step;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('scaleBand'),
                  selected: !_isPoint,
                  onSelected: (_) => setState(() => _isPoint = false),
                ),
                ChoiceChip(
                  label: const Text('scalePoint'),
                  selected: _isPoint,
                  onSelected: (_) => setState(() => _isPoint = true),
                ),
                FilterChip(
                  label: const Text('round()'),
                  selected: _round,
                  onSelected: (v) => setState(() => _round = v),
                ),
              ],
            ),
            if (!_isPoint)
              Row(
                children: [
                  SizedBox(
                    width: 140,
                    child: Text(
                      'paddingInner = ${_paddingInner.toStringAsFixed(2)}',
                    ),
                  ),
                  Expanded(
                    child: Slider(
                      value: _paddingInner,
                      max: 0.9,
                      onChanged: (v) => setState(() => _paddingInner = v),
                    ),
                  ),
                ],
              ),
            Row(
              children: [
                SizedBox(
                  width: 140,
                  child: Text(
                    'paddingOuter = ${_paddingOuter.toStringAsFixed(2)}',
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: _paddingOuter,
                    max: 1.5,
                    onChanged: (v) => setState(() => _paddingOuter = v),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                SizedBox(
                  width: 140,
                  child: Text('align = ${_align.toStringAsFixed(2)}'),
                ),
                Expanded(
                  child: Slider(
                    value: _align,
                    onChanged: (v) => setState(() => _align = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _InteractiveCanvas(
              height: 200,
              onFractionChanged: (f) => setState(() => _cursorFraction = f),
              builder: (width) => CustomPaint(
                size: Size(width, 200),
                painter: _BandPainter(
                  isPoint: _isPoint,
                  paddingInner: _paddingInner,
                  paddingOuter: _paddingOuter,
                  align: _align,
                  round: _round,
                  selectedIndex: idx,
                  primary: cs.primary,
                  secondary: cs.tertiary,
                  onSurface: cs.onSurface,
                  gridColor: cs.outlineVariant,
                  fontGeneration: _fontGeneration,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _ReadoutChip('API', _isPoint ? 'scalePoint' : 'scaleBand'),
                _ReadoutChip(
                  "call('$selectedCat')",
                  '${pos.toStringAsFixed(1)} px',
                ),
                _ReadoutChip('bandwidth', '${bw.toStringAsFixed(1)} px'),
                _ReadoutChip('step', '${step.toStringAsFixed(1)} px'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final probeVal = _colorKind == _ColorKind.diverging
        ? -50 + 100 * _cursorFraction
        : 100 * _cursorFraction;

    late final Color sampledColor;
    late final String extraLabel;
    late final String extraValue;

    switch (_colorKind) {
      case _ColorKind.sequential:
        final s = d3_scale.scaleSequential<d3_color.Rgb>(
          d3_chromatic.interpolateViridis,
          domain: [0, 100],
        )..clamp = _clamp;
        sampledColor = _rgbToColor(s(probeVal));
        extraLabel = 'interpolator';
        extraValue = 'interpolateViridis';
      case _ColorKind.diverging:
        final s = d3_scale.scaleDiverging<d3_color.Rgb>(
          d3_chromatic.interpolateRdBu,
          domain: [-50, 0, 50],
        )..clamp = _clamp;
        sampledColor = _rgbToColor(s(probeVal));
        extraLabel = 'interpolator';
        extraValue = 'interpolateRdBu (midpoint 0)';
      case _ColorKind.quantize:
        final palette = d3_chromatic.schemeYlGnBu[7]!;
        final s = d3_scale.scaleQuantizeOf<d3_color.Rgb>(
          domain: [0, 100],
          range: palette,
        );
        final rgb = s(probeVal);
        sampledColor = _rgbToColor(rgb);
        final (a, b) = s.invertExtent(rgb);
        extraLabel = 'invertExtent';
        extraValue = '[${a.toStringAsFixed(1)}, ${b.toStringAsFixed(1)}]';
      case _ColorKind.quantile:
        final palette = d3_chromatic.schemePuBuGn[5]!;
        final s = d3_scale.scaleQuantile<d3_color.Rgb>(
          domain: _quantileSample,
          range: palette,
        );
        final rgb = s(probeVal);
        sampledColor = _rgbToColor(rgb);
        final (a, b) = s.invertExtent(rgb);
        extraLabel = 'quantiles';
        extraValue =
            '${s.quantiles().map((q) => q.toStringAsFixed(1)).join(', ')} '
            '(extent [${a.toStringAsFixed(1)}, ${b.toStringAsFixed(1)}])';
      case _ColorKind.threshold:
        final palette = d3_chromatic.schemeSpectral[5]!;
        final s = d3_scale.scaleThresholdOf<num, d3_color.Rgb>(
          domain: [15, 35, 65, 85],
          range: palette,
        );
        final rgb = s(probeVal);
        sampledColor = _rgbToColor(rgb);
        final (a, b) = s.invertExtent(rgb);
        extraLabel = 'invertExtent';
        extraValue = '[${a ?? '−∞'}, ${b ?? '+∞'}]';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in _ColorKind.values)
                  ChoiceChip(
                    label: Text(k.label),
                    selected: _colorKind == k,
                    onSelected: (_) => setState(() => _colorKind = k),
                  ),
                if (_colorKind == _ColorKind.sequential ||
                    _colorKind == _ColorKind.diverging)
                  FilterChip(
                    label: const Text('clamp()'),
                    selected: _clamp,
                    onSelected: (v) => setState(() => _clamp = v),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            _InteractiveCanvas(
              height: 120,
              onFractionChanged: (f) => setState(() => _cursorFraction = f),
              builder: (width) => CustomPaint(
                size: Size(width, 120),
                painter: _ColorRampPainter(
                  kind: _colorKind,
                  clamp: _clamp,
                  cursorFraction: _cursorFraction,
                  onSurface: cs.onSurface,
                  fontGeneration: _fontGeneration,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: sampledColor,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: cs.outline),
                  ),
                ),
                _ReadoutChip('API', _colorKind.apiName),
                _ReadoutChip(
                  'call(x)',
                  '${probeVal.toStringAsFixed(1)} → ${_hexColor(sampledColor)}',
                ),
                _ReadoutChip(extraLabel, extraValue),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Color _rgbToColor(d3_color.Rgb rgb) => Color.fromARGB(
  (rgb.opacity.clamp(0, 1) * 255).round(),
  rgb.r.round().clamp(0, 255),
  rgb.g.round().clamp(0, 255),
  rgb.b.round().clamp(0, 255),
);

String _hexColor(Color c) {
  final hex = c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2);
  return '#${hex.toUpperCase()}';
}

class const _ReadoutChip(final String label, final String value)
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: cs.onSurfaceVariant,
              ),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

class const _InteractiveCanvas({
  required final double height,
  required final ValueChanged<double> onFractionChanged,
  required final Widget Function(double width) builder,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? math.max<double>(200, constraints.maxWidth)
            : 600.0;
        void update(Offset local) {
          final f = (local.dx / width).clamp(0.0, 1.0);
          onFractionChanged(f);
        }

        return MouseRegion(
          cursor: SystemMouseCursors.precise,
          onHover: (e) => update(e.localPosition),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => update(d.localPosition),
            onHorizontalDragUpdate: (d) => update(d.localPosition),
            child: SizedBox(
              width: width,
              height: height,
              child: builder(width),
            ),
          ),
        );
      },
    );
  }
}

class _ContinuousPainter({
  required final d3_scale.ContinuousScale<num, double> scale,
  required final List<double> ticks,
  required final String Function(num) format,
  required final double cursorFraction,
  required final bool isLog,
  required final Color primary,
  required final Color onSurface,
  required final Color gridColor,
  required final int fontGeneration,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const padL = 24.0;
    const padR = 24.0;
    const padT = 18.0;
    const padB = 34.0;
    final plotW = math.max<double>(1, size.width - padL - padR);
    final plotH = math.max<double>(1, size.height - padT - padB);

    final axisPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    canvas.drawRect(
      Rect.fromLTWH(padL, padT, plotW, plotH),
      axisPaint..style = PaintingStyle.stroke,
    );

    final domain = scale.domain;
    final d0 = domain.first.toDouble();
    final d1 = domain.last.toDouble();

    // Draw curve mapping x -> scale(x) (normalized onto plotW x plotH).
    final curve = Path();
    const steps = 120;
    for (var i = 0; i <= steps; ++i) {
      final f = i / steps;
      final xVal = isLog ? d0 * math.pow(d1 / d0, f) : d0 + (d1 - d0) * f;
      final yNorm = (scale(xVal) / size.width).clamp(-0.15, 1.15);
      final px = padL + f * plotW;
      final py = padT + (1 - yNorm) * plotH;
      if (i == 0) {
        curve.moveTo(px, py);
      } else {
        curve.lineTo(px, py);
      }
    }
    canvas.drawPath(
      curve,
      Paint()
        ..color = primary
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );

    // Draw ticks along bottom axis.
    final tickPaint = Paint()
      ..color = onSurface.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    final labelStyle = TextStyle(color: onSurface, fontSize: 11);
    for (final t in ticks) {
      final px = padL + (scale(t) / size.width) * plotW;
      if (px < padL - 2 || px > padL + plotW + 2) continue;
      canvas.drawLine(
        Offset(px, padT + plotH),
        Offset(px, padT + plotH + 6),
        tickPaint,
      );
      final tp = TextPainter(
        text: TextSpan(text: format(t), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(px - tp.width / 2, padT + plotH + 8));
    }

    // Draw interactive cursor crosshair.
    final cx = padL + cursorFraction * plotW;
    canvas.drawLine(
      Offset(cx, padT),
      Offset(cx, padT + plotH),
      Paint()
        ..color = primary.withValues(alpha: 0.55)
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _ContinuousPainter old) =>
      old.cursorFraction != cursorFraction ||
      old.isLog != isLog ||
      old.ticks.length != ticks.length ||
      old.primary != primary ||
      old.fontGeneration != fontGeneration;
}

class _TimeAxisPainter({
  required final d3_scale.ScaleTime<double> scale,
  required final List<DateTime> ticks,
  required final String Function(DateTime) format,
  required final double cursorFraction,
  required final Color primary,
  required final Color onSurface,
  required final Color gridColor,
  required final int fontGeneration,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const padL = 24.0;
    const padR = 24.0;
    final plotW = math.max<double>(1, size.width - padL - padR);
    final midY = size.height * 0.52;

    canvas.drawLine(
      Offset(padL, midY),
      Offset(padL + plotW, midY),
      Paint()
        ..color = gridColor
        ..strokeWidth = 2,
    );

    final labelStyle = TextStyle(color: onSurface, fontSize: 11);
    final tickPaint = Paint()
      ..color = primary
      ..strokeWidth = 1.5;

    for (final t in ticks) {
      final px = padL + (scale(t) / size.width) * plotW;
      if (px < padL - 2 || px > padL + plotW + 2) continue;
      canvas.drawLine(Offset(px, midY - 12), Offset(px, midY + 12), tickPaint);
      final tp = TextPainter(
        text: TextSpan(text: format(t), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(px - tp.width / 2, midY + 18));
    }

    final cx = padL + cursorFraction * plotW;
    canvas
      ..drawLine(
        Offset(cx, 14),
        Offset(cx, midY + 14),
        Paint()
          ..color = primary
          ..strokeWidth = 2,
      )
      ..drawCircle(Offset(cx, midY), 5, Paint()..color = primary);
  }

  @override
  bool shouldRepaint(covariant _TimeAxisPainter old) =>
      old.cursorFraction != cursorFraction ||
      old.ticks.length != ticks.length ||
      old.primary != primary ||
      old.fontGeneration != fontGeneration;
}

class _BandPainter({
  required final bool isPoint,
  required final double paddingInner,
  required final double paddingOuter,
  required final double align,
  required final bool round,
  required final int selectedIndex,
  required final Color primary,
  required final Color secondary,
  required final Color onSurface,
  required final Color gridColor,
  required final int fontGeneration,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const padL = 20.0;
    const padR = 20.0;
    const padT = 16.0;
    const padB = 30.0;
    final plotW = math.max<double>(1, size.width - padL - padR);
    final plotH = math.max<double>(1, size.height - padT - padB);

    final yScale = d3_scale.scaleLinear(domain: [0, 100], range: [plotH, 0]);
    final labelStyle = TextStyle(color: onSurface, fontSize: 11);

    canvas.drawLine(
      Offset(padL, padT + plotH),
      Offset(padL + plotW, padT + plotH),
      Paint()..color = gridColor,
    );

    if (isPoint) {
      final xScale =
          d3_scale.scalePoint<String>(
              domain: _bandCategories,
              range: [padL, padL + plotW],
            )
            ..padding = paddingOuter
            ..align = align
            ..round = round;
      for (var i = 0; i < _bandCategories.length; ++i) {
        final cat = _bandCategories[i];
        final cx = xScale(cat)!;
        final cy = padT + yScale(_bandValues[i]);
        final selected = i == selectedIndex;
        canvas
          ..drawLine(
            Offset(cx, padT + plotH),
            Offset(cx, cy),
            Paint()
              ..color = (selected ? secondary : primary).withValues(alpha: 0.6)
              ..strokeWidth = 2,
          )
          ..drawCircle(
            Offset(cx, cy),
            selected ? 8 : 6,
            Paint()..color = selected ? secondary : primary,
          );
        final tp = TextPainter(
          text: TextSpan(text: cat, style: labelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(cx - tp.width / 2, padT + plotH + 8));
      }
    } else {
      final xScale =
          d3_scale.scaleBand<String>(
              domain: _bandCategories,
              range: [padL, padL + plotW],
            )
            ..paddingInner = paddingInner
            ..paddingOuter = paddingOuter
            ..align = align
            ..round = round;
      final bw = xScale.bandwidth;
      for (var i = 0; i < _bandCategories.length; ++i) {
        final cat = _bandCategories[i];
        final x = xScale(cat)!;
        final y = padT + yScale(_bandValues[i]);
        final h = padT + plotH - y;
        final selected = i == selectedIndex;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, bw, h),
            const Radius.circular(4),
          ),
          Paint()..color = selected ? secondary : primary,
        );
        final tp = TextPainter(
          text: TextSpan(text: cat, style: labelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x + bw / 2 - tp.width / 2, padT + plotH + 8));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BandPainter old) =>
      old.isPoint != isPoint ||
      old.paddingInner != paddingInner ||
      old.paddingOuter != paddingOuter ||
      old.align != align ||
      old.round != round ||
      old.selectedIndex != selectedIndex ||
      old.fontGeneration != fontGeneration;
}

class _ColorRampPainter({
  required final _ColorKind kind,
  required final bool clamp,
  required final double cursorFraction,
  required final Color onSurface,
  required final int fontGeneration,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const padX = 16.0;
    const barTop = 18.0;
    const barH = 58.0;
    final barW = math.max<double>(1, size.width - padX * 2);
    final steps = math.max(60, barW.round().clamp(60, 240));

    final seq = d3_scale.scaleSequential<d3_color.Rgb>(
      d3_chromatic.interpolateViridis,
      domain: [0, 100],
    )..clamp = clamp;
    final div = d3_scale.scaleDiverging<d3_color.Rgb>(
      d3_chromatic.interpolateRdBu,
      domain: [-50, 0, 50],
    )..clamp = clamp;
    final qz = d3_scale.scaleQuantizeOf<d3_color.Rgb>(
      domain: [0, 100],
      range: d3_chromatic.schemeYlGnBu[7]!,
    );
    final ql = d3_scale.scaleQuantile<d3_color.Rgb>(
      domain: _quantileSample,
      range: d3_chromatic.schemePuBuGn[5],
    );
    final th = d3_scale.scaleThresholdOf<num, d3_color.Rgb>(
      domain: [15, 35, 65, 85],
      range: d3_chromatic.schemeSpectral[5]!,
    );

    final sliceW = barW / steps;
    for (var i = 0; i < steps; ++i) {
      final f = (i + 0.5) / steps;
      final rgb = switch (kind) {
        _ColorKind.sequential => seq(f * 100),
        _ColorKind.diverging => div(-50 + f * 100),
        _ColorKind.quantize => qz(f * 100),
        _ColorKind.quantile => ql(f * 100),
        _ColorKind.threshold => th(f * 100),
      };
      canvas.drawRect(
        Rect.fromLTWH(padX + i * sliceW, barTop, sliceW + 0.8, barH),
        Paint()..color = _rgbToColor(rgb),
      );
    }

    // Draw cursor indicator.
    final cx = padX + cursorFraction * barW;
    canvas.drawLine(
      Offset(cx, barTop - 6),
      Offset(cx, barTop + barH + 6),
      Paint()
        ..color = onSurface
        ..strokeWidth = 2.5,
    );

    // Draw domain labels.
    final labels = kind == _ColorKind.diverging
        ? const ['-50', '-25', '0', '+25', '+50']
        : const ['0', '25', '50', '75', '100'];
    final style = TextStyle(color: onSurface, fontSize: 11);
    for (var i = 0; i < labels.length; ++i) {
      final px = padX + (i / (labels.length - 1)) * barW;
      final tp = TextPainter(
        text: TextSpan(text: labels[i], style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(px - tp.width / 2, barTop + barH + 12));
    }
  }

  @override
  bool shouldRepaint(covariant _ColorRampPainter old) =>
      old.kind != kind ||
      old.clamp != clamp ||
      old.cursorFraction != cursorFraction ||
      old.fontGeneration != fontGeneration;
}
