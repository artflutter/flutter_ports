// Original code, not ported from D3: Color schemes (@d3/color-schemes).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_color_port/flutter_d3_color_port.dart' as d3c;
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

enum _SchemeGroup(final String label) {
  categorical('Categorical'),
  diverging('Diverging'),
  sequentialSingle('Sequential (Single-Hue)'),
  sequentialMulti('Sequential (Multi-Hue)'),
  cyclical('Cyclical'),
}

enum _PreviewMode(final String label) {
  continuous('Continuous'),
  discrete('Discrete k-step'),
}

final class _PaletteSpec({
  required final String name,
  required final _SchemeGroup group,
  final List<d3c.Color>? categoricalColors,
  final List<List<d3c.Color>?>? brewerScheme,
  final d3c.Color Function(double)? interpolator,
}) {
  bool get isCategorical => categoricalColors != null;

  List<Color> discreteColors(int k) {
    if (categoricalColors case final cat?) {
      return cat.toUiColors();
    }
    if (brewerScheme case final table?) {
      if (k >= 3 && k < table.length && table[k] != null) {
        return table[k]!.toUiColors();
      }
    }
    final interp = interpolator!.toUiColorInterpolator();
    if (k <= 1) return <Color>[interp(0.5)];
    return List<Color>.generate(k, (i) => interp(i / (k - 1)));
  }

  String discreteSourceTag(int k) {
    if (categoricalColors case final cat?) {
      return '${cat.length} colors';
    }
    if (brewerScheme case final table?) {
      if (k >= 3 && k < table.length && table[k] != null) {
        return 'scheme$name[$k]';
      }
    }
    return 'quantize(interpolate$name, $k)';
  }
}

final List<_PaletteSpec> _allPalettes = <_PaletteSpec>[
  // Categorical (11)
  _PaletteSpec(
    name: 'Category10',
    group: _SchemeGroup.categorical,
    categoricalColors: schemeCategory10,
  ),
  _PaletteSpec(
    name: 'Observable10',
    group: _SchemeGroup.categorical,
    categoricalColors: schemeObservable10,
  ),
  _PaletteSpec(
    name: 'Tableau10',
    group: _SchemeGroup.categorical,
    categoricalColors: schemeTableau10,
  ),
  _PaletteSpec(
    name: 'Accent',
    group: _SchemeGroup.categorical,
    categoricalColors: schemeAccent,
  ),
  _PaletteSpec(
    name: 'Dark2',
    group: _SchemeGroup.categorical,
    categoricalColors: schemeDark2,
  ),
  _PaletteSpec(
    name: 'Paired',
    group: _SchemeGroup.categorical,
    categoricalColors: schemePaired,
  ),
  _PaletteSpec(
    name: 'Pastel1',
    group: _SchemeGroup.categorical,
    categoricalColors: schemePastel1,
  ),
  _PaletteSpec(
    name: 'Pastel2',
    group: _SchemeGroup.categorical,
    categoricalColors: schemePastel2,
  ),
  _PaletteSpec(
    name: 'Set1',
    group: _SchemeGroup.categorical,
    categoricalColors: schemeSet1,
  ),
  _PaletteSpec(
    name: 'Set2',
    group: _SchemeGroup.categorical,
    categoricalColors: schemeSet2,
  ),
  _PaletteSpec(
    name: 'Set3',
    group: _SchemeGroup.categorical,
    categoricalColors: schemeSet3,
  ),

  // Diverging (9)
  _PaletteSpec(
    name: 'BrBG',
    group: _SchemeGroup.diverging,
    brewerScheme: schemeBrBG,
    interpolator: interpolateBrBG,
  ),
  _PaletteSpec(
    name: 'PRGn',
    group: _SchemeGroup.diverging,
    brewerScheme: schemePRGn,
    interpolator: interpolatePRGn,
  ),
  _PaletteSpec(
    name: 'PiYG',
    group: _SchemeGroup.diverging,
    brewerScheme: schemePiYG,
    interpolator: interpolatePiYG,
  ),
  _PaletteSpec(
    name: 'PuOr',
    group: _SchemeGroup.diverging,
    brewerScheme: schemePuOr,
    interpolator: interpolatePuOr,
  ),
  _PaletteSpec(
    name: 'RdBu',
    group: _SchemeGroup.diverging,
    brewerScheme: schemeRdBu,
    interpolator: interpolateRdBu,
  ),
  _PaletteSpec(
    name: 'RdGy',
    group: _SchemeGroup.diverging,
    brewerScheme: schemeRdGy,
    interpolator: interpolateRdGy,
  ),
  _PaletteSpec(
    name: 'RdYlBu',
    group: _SchemeGroup.diverging,
    brewerScheme: schemeRdYlBu,
    interpolator: interpolateRdYlBu,
  ),
  _PaletteSpec(
    name: 'RdYlGn',
    group: _SchemeGroup.diverging,
    brewerScheme: schemeRdYlGn,
    interpolator: interpolateRdYlGn,
  ),
  _PaletteSpec(
    name: 'Spectral',
    group: _SchemeGroup.diverging,
    brewerScheme: schemeSpectral,
    interpolator: interpolateSpectral,
  ),

  // Sequential Single-Hue (6)
  _PaletteSpec(
    name: 'Blues',
    group: _SchemeGroup.sequentialSingle,
    brewerScheme: schemeBlues,
    interpolator: interpolateBlues,
  ),
  _PaletteSpec(
    name: 'Greens',
    group: _SchemeGroup.sequentialSingle,
    brewerScheme: schemeGreens,
    interpolator: interpolateGreens,
  ),
  _PaletteSpec(
    name: 'Greys',
    group: _SchemeGroup.sequentialSingle,
    brewerScheme: schemeGreys,
    interpolator: interpolateGreys,
  ),
  _PaletteSpec(
    name: 'Oranges',
    group: _SchemeGroup.sequentialSingle,
    brewerScheme: schemeOranges,
    interpolator: interpolateOranges,
  ),
  _PaletteSpec(
    name: 'Purples',
    group: _SchemeGroup.sequentialSingle,
    brewerScheme: schemePurples,
    interpolator: interpolatePurples,
  ),
  _PaletteSpec(
    name: 'Reds',
    group: _SchemeGroup.sequentialSingle,
    brewerScheme: schemeReds,
    interpolator: interpolateReds,
  ),

  // Sequential Multi-Hue (21)
  _PaletteSpec(
    name: 'Turbo',
    group: _SchemeGroup.sequentialMulti,
    interpolator: interpolateTurbo,
  ),
  _PaletteSpec(
    name: 'Viridis',
    group: _SchemeGroup.sequentialMulti,
    interpolator: interpolateViridis,
  ),
  _PaletteSpec(
    name: 'Inferno',
    group: _SchemeGroup.sequentialMulti,
    interpolator: interpolateInferno,
  ),
  _PaletteSpec(
    name: 'Magma',
    group: _SchemeGroup.sequentialMulti,
    interpolator: interpolateMagma,
  ),
  _PaletteSpec(
    name: 'Plasma',
    group: _SchemeGroup.sequentialMulti,
    interpolator: interpolatePlasma,
  ),
  _PaletteSpec(
    name: 'Cividis',
    group: _SchemeGroup.sequentialMulti,
    interpolator: interpolateCividis,
  ),
  _PaletteSpec(
    name: 'Warm',
    group: _SchemeGroup.sequentialMulti,
    interpolator: interpolateWarm,
  ),
  _PaletteSpec(
    name: 'Cool',
    group: _SchemeGroup.sequentialMulti,
    interpolator: interpolateCool,
  ),
  _PaletteSpec(
    name: 'CubehelixDefault',
    group: _SchemeGroup.sequentialMulti,
    interpolator: interpolateCubehelixDefault,
  ),
  _PaletteSpec(
    name: 'BuGn',
    group: _SchemeGroup.sequentialMulti,
    brewerScheme: schemeBuGn,
    interpolator: interpolateBuGn,
  ),
  _PaletteSpec(
    name: 'BuPu',
    group: _SchemeGroup.sequentialMulti,
    brewerScheme: schemeBuPu,
    interpolator: interpolateBuPu,
  ),
  _PaletteSpec(
    name: 'GnBu',
    group: _SchemeGroup.sequentialMulti,
    brewerScheme: schemeGnBu,
    interpolator: interpolateGnBu,
  ),
  _PaletteSpec(
    name: 'OrRd',
    group: _SchemeGroup.sequentialMulti,
    brewerScheme: schemeOrRd,
    interpolator: interpolateOrRd,
  ),
  _PaletteSpec(
    name: 'PuBuGn',
    group: _SchemeGroup.sequentialMulti,
    brewerScheme: schemePuBuGn,
    interpolator: interpolatePuBuGn,
  ),
  _PaletteSpec(
    name: 'PuBu',
    group: _SchemeGroup.sequentialMulti,
    brewerScheme: schemePuBu,
    interpolator: interpolatePuBu,
  ),
  _PaletteSpec(
    name: 'PuRd',
    group: _SchemeGroup.sequentialMulti,
    brewerScheme: schemePuRd,
    interpolator: interpolatePuRd,
  ),
  _PaletteSpec(
    name: 'RdPu',
    group: _SchemeGroup.sequentialMulti,
    brewerScheme: schemeRdPu,
    interpolator: interpolateRdPu,
  ),
  _PaletteSpec(
    name: 'YlGnBu',
    group: _SchemeGroup.sequentialMulti,
    brewerScheme: schemeYlGnBu,
    interpolator: interpolateYlGnBu,
  ),
  _PaletteSpec(
    name: 'YlGn',
    group: _SchemeGroup.sequentialMulti,
    brewerScheme: schemeYlGn,
    interpolator: interpolateYlGn,
  ),
  _PaletteSpec(
    name: 'YlOrBr',
    group: _SchemeGroup.sequentialMulti,
    brewerScheme: schemeYlOrBr,
    interpolator: interpolateYlOrBr,
  ),
  _PaletteSpec(
    name: 'YlOrRd',
    group: _SchemeGroup.sequentialMulti,
    brewerScheme: schemeYlOrRd,
    interpolator: interpolateYlOrRd,
  ),

  // Cyclical (2)
  _PaletteSpec(
    name: 'Rainbow',
    group: _SchemeGroup.cyclical,
    interpolator: interpolateRainbow,
  ),
  _PaletteSpec(
    name: 'Sinebow',
    group: _SchemeGroup.cyclical,
    interpolator: interpolateSinebow,
  ),
];

String _hexOf(Color c) {
  final r = (c.r * 255).round().toRadixString(16).padLeft(2, '0');
  final g = (c.g * 255).round().toRadixString(16).padLeft(2, '0');
  final b = (c.b * 255).round().toRadixString(16).padLeft(2, '0');
  return '#$r$g$b'.toUpperCase();
}

String _rgbOf(Color c) =>
    'rgb(${(c.r * 255).round()}, '
    '${(c.g * 255).round()}, '
    '${(c.b * 255).round()})';

final class const _InspectedSwatch({
  required final String paletteName,
  required final String detail,
  required final Color color,
});

/// Live miniature thumbnail for the Color schemes gallery card.
class const ColorSchemesThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [ColorSchemesThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(painter: _SchemesThumbPainter(colorScheme: scheme));
  }
}

class _SchemesThumbPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const padX = 10.0;
    const padY = 10.0;
    final w = math.max<double>(20, size.width - padX * 2);
    const rows = 7;
    final rowStep = (size.height - padY * 2) / rows;
    final barH = math.max<double>(5, rowStep * 0.64);

    // Row 0: Tableau10 categorical swatches
    final cat = schemeTableau10.toUiColors();
    final cw = w / cat.length;
    for (var i = 0; i < cat.length; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(padX + i * cw + 1, padY, math.max(2, cw - 2), barH),
          const Radius.circular(2.5),
        ),
        Paint()..color = cat[i],
      );
    }

    // Rows 1..6: iconic D3 interpolators
    final ramps = <Color Function(double)>[
      interpolateTurbo.toUiColorInterpolator(),
      interpolateViridis.toUiColorInterpolator(),
      interpolateRdBu.toUiColorInterpolator(),
      interpolateSpectral.toUiColorInterpolator(),
      interpolateYlGnBu.toUiColorInterpolator(),
      interpolateRainbow.toUiColorInterpolator(),
    ];

    for (var r = 0; r < ramps.length; r++) {
      final rect = Rect.fromLTWH(padX, padY + (r + 1) * rowStep, w, barH);
      final fn = ramps[r];
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        Paint()
          ..shader = LinearGradient(
            colors: [for (var i = 0; i <= 12; i++) fn(i / 12.0)],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SchemesThumbPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Interactive showcase of all `flutter_d3_scale_chromatic_port` palettes
/// (`@d3/color-schemes`).
class const ColorSchemesPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [ColorSchemesPage].
  this;

  @override
  State<ColorSchemesPage> createState() => _ColorSchemesPageState();
}

class _ColorSchemesPageState() extends State<ColorSchemesPage> {
  _SchemeGroup _group = _SchemeGroup.sequentialMulti;
  _PreviewMode _mode = _PreviewMode.continuous;
  int _steps = 7;
  _InspectedSwatch? _inspected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelMedium
        ?.copyWith(fontWeight: FontWeight.w600);
    final palettes = _allPalettes
        .where((p) => p.group == _group)
        .toList(growable: false);
    final showRampControls = _group != _SchemeGroup.categorical;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 520,
      controls: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final g in _SchemeGroup.values)
                ChoiceChip(
                  label: Text(g.label),
                  selected: _group == g,
                  onSelected: (_) => setState(() {
                    _group = g;
                    _inspected = null;
                  }),
                ),
            ],
          ),
          if (showRampControls) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final m in _PreviewMode.values)
                  ChoiceChip(
                    label: Text(m.label),
                    selected: _mode == m,
                    onSelected: (_) => setState(() => _mode = m),
                  ),
              ],
            ),
            if (_mode == _PreviewMode.discrete)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('k = $_steps', style: labelStyle),
                  SizedBox(
                    width: 120,
                    child: Slider(
                      value: _steps.toDouble(),
                      min: 3,
                      max: 11,
                      divisions: 8,
                      onChanged: (v) => setState(() => _steps = v.round()),
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
      readout: _inspected == null
          ? Text(
              'Hover or tap any ramp or swatch below to inspect its exact hex '
              'and RGB values · Showing ${palettes.length} '
              '${_group.label.toLowerCase()} schemes '
              '(${_allPalettes.length} total)',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            )
          : Row(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: _inspected!.color,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: scheme.onSurface.withValues(alpha: 0.35),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${_inspected!.paletteName} · ${_inspected!.detail} · '
                    '${_hexOf(_inspected!.color)} · '
                    '${_rgbOf(_inspected!.color)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
      chart: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: palettes.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _PaletteRow(
          spec: palettes[index],
          mode: _mode,
          steps: _steps,
          onInspect: (swatch) {
            if (_inspected?.paletteName != swatch.paletteName ||
                _inspected?.detail != swatch.detail ||
                _inspected?.color != swatch.color) {
              setState(() => _inspected = swatch);
            }
          },
        ),
      ),
      notes:
          'Complete interactive reference of all 49 color schemes and '
          'interpolators in flutter_d3_scale_chromatic_port (11 categorical, '
          '9 diverging, 6 single-hue sequential, 21 multi-hue sequential, '
          'and 2 cyclical). Modeled after @d3/color-schemes.',
    );
  }
}

class const _PaletteRow({
  required final _PaletteSpec spec,
  required final _PreviewMode mode,
  required final int steps,
  required final ValueChanged<_InspectedSwatch> onInspect,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final useContinuous =
        !spec.isCategorical && mode == _PreviewMode.continuous;
    final tag = useContinuous
        ? 'interpolate${spec.name}(t)'
        : spec.discreteSourceTag(steps);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  spec.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  tag,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontFamily: 'monospace',
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 30,
            child: useContinuous
                ? _ContinuousRampBar(spec: spec, onInspect: onInspect)
                : _DiscreteSwatchBar(
                    spec: spec,
                    steps: steps,
                    onInspect: onInspect,
                  ),
          ),
        ],
      ),
    );
  }
}

class const _ContinuousRampBar({
  required final _PaletteSpec spec,
  required final ValueChanged<_InspectedSwatch> onInspect,
}) extends StatelessWidget {
  void _sampleAt(double dx, double width) {
    if (width <= 0) return;
    final t = (dx / width).clamp(0.0, 1.0);
    final color = spec.interpolator!.toUiColorInterpolator()(t);
    onInspect(
      _InspectedSwatch(
        paletteName: 'interpolate${spec.name}',
        detail: 't = ${t.toStringAsFixed(2)}',
        color: color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final interp = spec.interpolator!.toUiColorInterpolator();
    final colors = [for (var i = 0; i <= 32; i++) interp(i / 32.0)];

    return LayoutBuilder(
      builder: (context, constraints) => MouseRegion(
        cursor: SystemMouseCursors.precise,
        onHover: (e) => _sampleAt(e.localPosition.dx, constraints.maxWidth),
        child: GestureDetector(
          onTapDown: (d) => _sampleAt(d.localPosition.dx, constraints.maxWidth),
          onPanUpdate: (d) =>
              _sampleAt(d.localPosition.dx, constraints.maxWidth),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              gradient: LinearGradient(colors: colors),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant
                    .withValues(alpha: 0.6),
              ),
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class const _DiscreteSwatchBar({
  required final _PaletteSpec spec,
  required final int steps,
  required final ValueChanged<_InspectedSwatch> onInspect,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = spec.discreteColors(steps);
    final borderColor = Theme.of(context).colorScheme.outlineVariant
        .withValues(alpha: 0.55);

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < colors.length; i++)
            Expanded(
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => onInspect(
                  _InspectedSwatch(
                    paletteName: 'scheme${spec.name}',
                    detail: 'swatch ${i + 1} / ${colors.length}',
                    color: colors[i],
                  ),
                ),
                child: GestureDetector(
                  onTap: () => onInspect(
                    _InspectedSwatch(
                      paletteName: 'scheme${spec.name}',
                      detail: 'swatch ${i + 1} / ${colors.length}',
                      color: colors[i],
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors[i],
                      border: Border(
                        right: i < colors.length - 1
                            ? BorderSide(color: borderColor, width: 0.5)
                            : BorderSide.none,
                      ),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
