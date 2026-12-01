// Original code, not ported from D3: Color legend (@d3/color-legend).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_axis_port/flutter_d3_axis_port.dart';
import 'package:flutter_d3_format_port/flutter_d3_format_port.dart' as d3fmt;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart' hide Axis;

enum _LegendSchemePack(final String label) {
  classic('Viridis · RdBu · Blues · Tableau10'),
  vivid('Turbo · PiYG · OrRd · Observable10'),
  muted('Plasma · Spectral · YlGnBu · Set2'),
}

final class const _LegendBundle({
  required final String seqName,
  required final Color Function(double) seqInterpolator,
  required final String divName,
  required final Color Function(double) divInterpolator,
  required final String quantName,
  required final List<Color> quantColors,
  required final String threshName,
  required final List<Color> threshColors,
  required final String catName,
  required final List<Color> catColors,
});

_LegendBundle _bundleFor(_LegendSchemePack pack) => switch (pack) {
  _LegendSchemePack.classic => _LegendBundle(
    seqName: 'Continuous · scaleSequential(interpolateViridis)',
    seqInterpolator: interpolateViridis.toUiColorInterpolator(),
    divName: 'Diverging · scaleDiverging(interpolateRdBu)',
    divInterpolator: interpolateRdBu.toUiColorInterpolator(),
    quantName: 'Quantize · scaleQuantize(schemeBlues[7])',
    quantColors: schemeBlues[7]!.toUiColors(),
    threshName: 'Threshold · scaleThreshold([2.5, 5, 10, 20, 40])',
    threshColors: schemeOrRd[6]!.toUiColors(),
    catName: 'Categorical Swatches · scaleOrdinal(schemeTableau10)',
    catColors: schemeTableau10.toUiColors(),
  ),
  _LegendSchemePack.vivid => _LegendBundle(
    seqName: 'Continuous · scaleSequential(interpolateTurbo)',
    seqInterpolator: interpolateTurbo.toUiColorInterpolator(),
    divName: 'Diverging · scaleDiverging(interpolatePiYG)',
    divInterpolator: interpolatePiYG.toUiColorInterpolator(),
    quantName: 'Quantize · scaleQuantize(schemeOrRd[7])',
    quantColors: schemeOrRd[7]!.toUiColors(),
    threshName: 'Threshold · scaleThreshold([2.5, 5, 10, 20, 40])',
    threshColors: schemePuBuGn[6]!.toUiColors(),
    catName: 'Categorical Swatches · scaleOrdinal(schemeObservable10)',
    catColors: schemeObservable10.toUiColors(),
  ),
  _LegendSchemePack.muted => _LegendBundle(
    seqName: 'Continuous · scaleSequential(interpolatePlasma)',
    seqInterpolator: interpolatePlasma.toUiColorInterpolator(),
    divName: 'Diverging · scaleDiverging(interpolateSpectral)',
    divInterpolator: interpolateSpectral.toUiColorInterpolator(),
    quantName: 'Quantize · scaleQuantize(schemeYlGnBu[7])',
    quantColors: schemeYlGnBu[7]!.toUiColors(),
    threshName: 'Threshold · scaleThreshold([2.5, 5, 10, 20, 40])',
    threshColors: schemeBuPu[6]!.toUiColors(),
    catName: 'Categorical Swatches · scaleOrdinal(schemeSet2)',
    catColors: schemeSet2.toUiColors(),
  ),
};

const List<String> _categories = [
  'Solar',
  'Wind',
  'Hydro',
  'Nuclear',
  'Geothermal',
  'Storage',
];

String _toHex(Color c) {
  final r = (c.r * 255).round().toRadixString(16).padLeft(2, '0');
  final g = (c.g * 255).round().toRadixString(16).padLeft(2, '0');
  final b = (c.b * 255).round().toRadixString(16).padLeft(2, '0');
  return '#$r$g$b'.toUpperCase();
}

/// Live miniature thumbnail for the Color legend gallery card.
class const ColorLegendThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ColorLegendThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _ColorLegendPainter(
        pack: _LegendSchemePack.classic,
        pointer: null,
        readoutText: null,
        colorScheme: scheme,
        axisCache: null,
        compact: true,
      ),
    );
  }
}

/// Interactive D3 Color legend showcase (`@d3/color-legend`).
class const ColorLegendPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ColorLegendPage].
  this;

  @override
  State<ColorLegendPage> createState() => _ColorLegendPageState();
}

class _ColorLegendPageState() extends State<ColorLegendPage> {
  _LegendSchemePack _pack = _LegendSchemePack.classic;
  final ValueNotifier<Offset?> _pointer = ValueNotifier<Offset?>(null);
  final ValueNotifier<String?> _readoutText = ValueNotifier<String?>(null);
  final AxisPaintCache _axisCache = AxisPaintCache();

  @override
  void dispose() {
    _pointer.dispose();
    _readoutText.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 500,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Schemes',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final p in _LegendSchemePack.values)
            ChoiceChip(
              label: Text(p.label),
              selected: _pack == p,
              onSelected: (_) => setState(() => _pack = p),
            ),
        ],
      ),
      readout: ValueListenableBuilder<String?>(
        valueListenable: _readoutText,
        builder: (context, text, _) => Text(
          text ??
              'Hover any color ramp or swatch below to inspect its D3 scale '
                  'input value and sampled RGB hex color.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontFamily: text == null ? null : 'monospace',
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
      chart: MouseRegion(
        onHover: (e) => _pointer.value = e.localPosition,
        onExit: (_) {
          _pointer.value = null;
          _readoutText.value = null;
        },
        child: GestureDetector(
          onTapDown: (d) => _pointer.value = d.localPosition,
          onPanUpdate: (d) => _pointer.value = d.localPosition,
          child: CustomPaint(
            painter: _ColorLegendPainter(
              pack: _pack,
              pointer: _pointer,
              readoutText: _readoutText,
              colorScheme: scheme,
              axisCache: _axisCache,
              compact: false,
            ),
          ),
        ),
      ),
      notes:
          'Built with flutter_d3_scale_port (scaleSequential, scaleDiverging, '
          'scaleQuantizeOf, scaleThresholdOf, scaleOrdinal), '
          'flutter_d3_scale_chromatic_port, flutter_d3_axis_port, and '
          'flutter_d3_format_port.',
    );
  }
}

class _ColorLegendPainter({
  required final _LegendSchemePack pack,
  required final ValueNotifier<Offset?>? pointer,
  required final ValueNotifier<String?>? readoutText,
  required final ColorScheme colorScheme,
  required final AxisPaintCache? axisCache,
  required final bool compact,
}) extends CustomPainter {
  this : super(repaint: pointer);

  static final d3fmt.NumberFormat _signedFmt = d3fmt.format('+.2f');
  static final d3fmt.NumberFormat _numFmt = d3fmt.format('.1f');

  @override
  void paint(Canvas canvas, Size size) {
    final bundle = _bundleFor(pack);
    final seqScale = scaleSequential<Color>(
      bundle.seqInterpolator,
      domain: [0, 100],
    )..clamp = true;
    final divScale = scaleDiverging<Color>(
      bundle.divInterpolator,
      domain: [-1, 0, 1],
    )..clamp = true;
    final quantScale = scaleQuantizeOf<Color>(
      domain: [0, 70],
      range: bundle.quantColors,
    );
    const threshDomain = <num>[2.5, 5, 10, 20, 40];
    final threshScale = scaleThresholdOf<num, Color>(
      domain: threshDomain,
      range: bundle.threshColors,
    );
    final ordScale = scaleOrdinal<String, Color>(
      domain: _categories,
      range: bundle.catColors,
    );

    if (compact) {
      _paintCompact(
        canvas,
        size,
        seqScale,
        divScale,
        quantScale,
        bundle.threshColors,
        ordScale,
      );
      return;
    }

    const marginX = 32.0;
    final rampW = math.max<double>(120, size.width - marginX * 2);
    final rowH = (size.height - 28) / 5;
    const barH = 20.0;
    final hover = pointer?.value;
    String? activeReadout;

    void drawTitle(String title, double y) {
      TextPainter(
          text: TextSpan(
            text: title,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        )
        ..layout()
        ..paint(canvas, Offset(marginX, y));
    }

    void drawHoverMarker(double hx, double barTop, Color sampled) {
      canvas
        ..drawLine(
          Offset(hx, barTop - 3),
          Offset(hx, barTop + barH + 3),
          Paint()
            ..color = colorScheme.onSurface
            ..strokeWidth = 1.6,
        )
        ..drawCircle(Offset(hx, barTop - 5), 4.5, Paint()..color = sampled)
        ..drawCircle(
          Offset(hx, barTop - 5),
          4.5,
          Paint()
            ..color = colorScheme.onSurface
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1,
        );
    }

    // 1. Continuous scaleSequential
    {
      const y0 = 14.0;
      const barY = y0 + 22;
      drawTitle(bundle.seqName, y0);
      final stops = [for (var i = 0; i <= 32; i++) i / 32.0];
      final colors = [for (final t in stops) seqScale(t * 100)];
      final rect = Rect.fromLTWH(marginX, barY, rampW, barH);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        Paint()
          ..shader = LinearGradient(
            colors: colors,
            stops: stops,
          ).createShader(rect),
      );
      final x = scaleLinear(domain: [0, 100], range: [0, rampW]);
      final axis = Axis.linear(AxisOrientation.bottom, x)
        ..ticksCount(6)
        ..tickSizeOuter = 0
        ..tickFormat = (v) => '${v.round()}°C';
      paintAxis(
        canvas,
        axis.layout(),
        origin: const Offset(marginX, barY + barH),
        cache: axisCache,
        style: AxisStyle(
          showDomain: false,
          tickColor: colorScheme.onSurfaceVariant,
          labelStyle: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 10.5,
            fontFamily: 'monospace',
          ),
        ),
      );
      if (hover != null && rect.inflate(10).contains(hover)) {
        final hx = hover.dx.clamp(marginX, marginX + rampW);
        final v = x.invert(hx - marginX);
        final c = seqScale(v);
        drawHoverMarker(hx, barY, c);
        activeReadout = 'Continuous · value = ${_numFmt(v)}°C → ${_toHex(c)}';
      }
    }

    // 2. Diverging scaleDiverging
    {
      final y0 = 14.0 + rowH;
      final barY = y0 + 22;
      drawTitle(bundle.divName, y0);
      final stops = [for (var i = 0; i <= 32; i++) i / 32.0];
      final colors = [for (final t in stops) divScale(-1 + t * 2)];
      final rect = Rect.fromLTWH(marginX, barY, rampW, barH);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        Paint()
          ..shader = LinearGradient(
            colors: colors,
            stops: stops,
          ).createShader(rect),
      );
      final x = scaleLinear(domain: [-1, 1], range: [0, rampW]);
      final axis = Axis.linear(AxisOrientation.bottom, x)
        ..tickValues = const [-1, -0.5, 0, 0.5, 1]
        ..tickSizeOuter = 0
        ..tickFormat = (v) => v == 0 ? '0' : _signedFmt(v);
      paintAxis(
        canvas,
        axis.layout(),
        origin: Offset(marginX, barY + barH),
        cache: axisCache,
        style: AxisStyle(
          showDomain: false,
          tickColor: colorScheme.onSurfaceVariant,
          labelStyle: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 10.5,
            fontFamily: 'monospace',
          ),
        ),
      );
      if (hover != null && rect.inflate(10).contains(hover)) {
        final hx = hover.dx.clamp(marginX, marginX + rampW);
        final v = x.invert(hx - marginX);
        final c = divScale(v);
        drawHoverMarker(hx, barY, c);
        activeReadout =
            'Diverging · anomaly = ${_signedFmt(v)}σ → ${_toHex(c)}';
      }
    }

    // 3. Quantize scaleQuantizeOf
    {
      final y0 = 14.0 + rowH * 2;
      final barY = y0 + 22;
      drawTitle(bundle.quantName, y0);
      final bins = quantScale.range;
      final stepW = rampW / bins.length;
      final rect = Rect.fromLTWH(marginX, barY, rampW, barH);
      for (var i = 0; i < bins.length; i++) {
        canvas.drawRect(
          Rect.fromLTWH(marginX + i * stepW, barY, stepW + 0.5, barH),
          Paint()..color = bins[i],
        );
      }
      final x = scaleLinear(domain: [0, 70], range: [0, rampW]);
      final thresholds = quantScale.thresholds();
      final axis = Axis.linear(AxisOrientation.bottom, x)
        ..tickValues = thresholds
        ..tickSizeOuter = 0
        ..tickFormat = (v) => '${v.round()}';
      paintAxis(
        canvas,
        axis.layout(),
        origin: Offset(marginX, barY + barH),
        cache: axisCache,
        style: AxisStyle(
          showDomain: false,
          tickColor: colorScheme.onSurfaceVariant,
          labelStyle: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 10.5,
            fontFamily: 'monospace',
          ),
        ),
      );
      if (hover != null && rect.inflate(10).contains(hover)) {
        final hx = hover.dx.clamp(marginX, marginX + rampW);
        final v = x.invert(hx - marginX);
        final c = quantScale(v);
        final (e0, e1) = quantScale.invertExtent(c);
        drawHoverMarker(hx, barY, c);
        activeReadout =
            'Quantize · value = ${_numFmt(v)} in '
            '[${e0.round()}, ${e1.round()}) → ${_toHex(c)}';
      }
    }

    // 4. Threshold scaleThresholdOf
    {
      final y0 = 14.0 + rowH * 3;
      final barY = y0 + 22;
      drawTitle(bundle.threshName, y0);
      final bins = threshScale.range;
      final stepW = rampW / bins.length;
      final rect = Rect.fromLTWH(marginX, barY, rampW, barH);
      for (var i = 0; i < bins.length; i++) {
        canvas.drawRect(
          Rect.fromLTWH(marginX + i * stepW, barY, stepW + 0.5, barH),
          Paint()..color = bins[i],
        );
      }
      // Draw threshold ticks at exact bin boundaries.
      final tickPaint = Paint()
        ..color = colorScheme.onSurfaceVariant
        ..strokeWidth = 1.0;
      for (var i = 0; i < threshDomain.length; i++) {
        final tx = marginX + (i + 1) * stepW;
        canvas.drawLine(
          Offset(tx, barY + barH),
          Offset(tx, barY + barH + 6),
          tickPaint,
        );
        final tp = TextPainter(
          text: TextSpan(
            text: '${threshDomain[i]}',
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 10.5,
              fontFamily: 'monospace',
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(tx - tp.width / 2, barY + barH + 8));
      }
      if (hover != null && rect.inflate(10).contains(hover)) {
        final hx = hover.dx.clamp(marginX, marginX + rampW - 0.1);
        final binIdx = ((hx - marginX) / stepW).floor().clamp(
          0,
          bins.length - 1,
        );
        final c = bins[binIdx];
        final (lo, hi) = threshScale.invertExtent(c);
        final label = lo == null
            ? '< $hi'
            : (hi == null ? '≥ $lo' : '[$lo, $hi)');
        drawHoverMarker(hx, barY, c);
        activeReadout = 'Threshold · bin $label → ${_toHex(c)}';
      }
    }

    // 5. Categorical Swatches scaleOrdinal
    {
      final y0 = 14.0 + rowH * 4;
      final swY = y0 + 24;
      drawTitle(bundle.catName, y0);
      var sx = marginX;
      for (final cat in _categories) {
        final c = ordScale(cat) ?? colorScheme.primary;
        final tp = TextPainter(
          text: TextSpan(
            text: cat,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        final swatchRect = Rect.fromLTWH(sx, swY, 16, 16);
        final itemRect = Rect.fromLTWH(sx - 4, swY - 4, 24 + tp.width + 6, 24);
        final isHovered = hover != null && itemRect.contains(hover);

        if (isHovered) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(itemRect, const Radius.circular(6)),
            Paint()..color = colorScheme.surfaceContainerHigh,
          );
          activeReadout = 'Categorical · "$cat" → ${_toHex(c)}';
        }

        canvas.drawRRect(
          RRect.fromRectAndRadius(swatchRect, const Radius.circular(4)),
          Paint()..color = c,
        );
        tp.paint(canvas, Offset(sx + 22, swY + (16 - tp.height) / 2));
        sx += 22 + tp.width + 20;
      }
    }

    if (readoutText != null && readoutText!.value != activeReadout) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        readoutText!.value = activeReadout;
      });
    }
  }

  void _paintCompact(
    Canvas canvas,
    Size size,
    ScaleSequential<Color> seqScale,
    ScaleDiverging<Color> divScale,
    ScaleQuantize<Color> quantScale,
    List<Color> threshColors,
    ScaleOrdinal<String, Color> ordScale,
  ) {
    const padX = 12.0;
    const padY = 12.0;
    final w = math.max<double>(20, size.width - padX * 2);
    final stepY = (size.height - padY * 2) / 5;
    final barH = math.max<double>(6, stepY * 0.56);

    // 1. Continuous
    final r1 = Rect.fromLTWH(padX, padY, w, barH);
    canvas.drawRRect(
      RRect.fromRectAndRadius(r1, const Radius.circular(3)),
      Paint()
        ..shader = LinearGradient(
          colors: [for (var i = 0; i <= 8; i++) seqScale(i * 12.5)],
        ).createShader(r1),
    );

    // 2. Diverging
    final r2 = Rect.fromLTWH(padX, padY + stepY, w, barH);
    canvas.drawRRect(
      RRect.fromRectAndRadius(r2, const Radius.circular(3)),
      Paint()
        ..shader = LinearGradient(
          colors: [for (var i = 0; i <= 8; i++) divScale(-1 + i * 0.25)],
        ).createShader(r2),
    );

    // 3. Quantize
    final qBins = quantScale.range;
    final qw = w / qBins.length;
    for (var i = 0; i < qBins.length; i++) {
      canvas.drawRect(
        Rect.fromLTWH(padX + i * qw, padY + stepY * 2, qw + 0.5, barH),
        Paint()..color = qBins[i],
      );
    }

    // 4. Threshold
    final tw = w / threshColors.length;
    for (var i = 0; i < threshColors.length; i++) {
      canvas.drawRect(
        Rect.fromLTWH(padX + i * tw, padY + stepY * 3, tw + 0.5, barH),
        Paint()..color = threshColors[i],
      );
    }

    // 5. Swatches
    final sw = math.min<double>(14, (w - 20) / _categories.length);
    for (var i = 0; i < _categories.length; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(padX + i * (sw + 5), padY + stepY * 4, sw, barH),
          const Radius.circular(2.5),
        ),
        Paint()..color = ordScale(_categories[i]) ?? colorScheme.primary,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ColorLegendPainter oldDelegate) =>
      pack != oldDelegate.pack || colorScheme != oldDelegate.colorScheme;
}
