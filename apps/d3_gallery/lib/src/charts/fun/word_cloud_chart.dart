// Original code, not ported from D3: Word cloud (@d3/word-cloud).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:flutter_d3_scale_port/flutter_d3_scale_port.dart';
import 'package:material_ui/material_ui.dart';

enum _WordCorpus(final String label) {
  d3('D3 & Visualization'),
  shakespeare('Shakespeare'),
  cosmos('Space & Cosmos'),
}

enum _OrientationMode(final String label) {
  horizontal('Horizontal'),
  mixed('Mixed 0°/90°'),
}

enum _CloudPalette(final String label) {
  tableau10('Tableau10'),
  observable10('Observable10'),
  viridis('Viridis'),
}

final class const _WordDatum(final String word, final int count);

const Map<_WordCorpus, List<_WordDatum>> _corpora =
    <_WordCorpus, List<_WordDatum>>{
      _WordCorpus.d3: <_WordDatum>[
        _WordDatum('data', 98),
        _WordDatum('scale', 86),
        _WordDatum('canvas', 78),
        _WordDatum('projection', 72),
        _WordDatum('hierarchy', 68),
        _WordDatum('transition', 64),
        _WordDatum('force', 60),
        _WordDatum('contour', 55),
        _WordDatum('domain', 52),
        _WordDatum('range', 50),
        _WordDatum('shape', 48),
        _WordDatum('voronoi', 46),
        _WordDatum('delaunay', 44),
        _WordDatum('axis', 43),
        _WordDatum('color', 41),
        _WordDatum('zoom', 40),
        _WordDatum('treemap', 38),
        _WordDatum('sunburst', 37),
        _WordDatum('chord', 35),
        _WordDatum('interpolate', 34),
        _WordDatum('selection', 33),
        _WordDatum('quadtree', 31),
        _WordDatum('curve', 30),
        _WordDatum('spline', 29),
        _WordDatum('path', 28),
        _WordDatum('arc', 27),
        _WordDatum('ticks', 26),
        _WordDatum('brush', 25),
        _WordDatum('format', 24),
        _WordDatum('dispatch', 23),
        _WordDatum('ease', 22),
        _WordDatum('geo', 21),
        _WordDatum('pack', 20),
        _WordDatum('ribbon', 19),
        _WordDatum('legend', 19),
        _WordDatum('bin', 18),
        _WordDatum('violin', 17),
        _WordDatum('cluster', 17),
        _WordDatum('stream', 16),
        _WordDatum('matrix', 15),
        _WordDatum('sankey', 15),
        _WordDatum('tooltip', 14),
        _WordDatum('layout', 14),
        _WordDatum('margin', 13),
        _WordDatum('chromatic', 12),
        _WordDatum('beeswarm', 12),
      ],
      _WordCorpus.shakespeare: <_WordDatum>[
        _WordDatum('tempest', 94),
        _WordDatum('fortune', 84),
        _WordDatum('shadow', 77),
        _WordDatum('dream', 72),
        _WordDatum('crown', 66),
        _WordDatum('winter', 61),
        _WordDatum('night', 58),
        _WordDatum('honour', 54),
        _WordDatum('spirit', 51),
        _WordDatum('mercy', 48),
        _WordDatum('sorrow', 45),
        _WordDatum('mirror', 43),
        _WordDatum('kingdom', 41),
        _WordDatum('music', 39),
        _WordDatum('light', 37),
        _WordDatum('summer', 36),
        _WordDatum('ocean', 34),
        _WordDatum('heart', 33),
        _WordDatum('sword', 31),
        _WordDatum('stage', 30),
        _WordDatum('flame', 29),
        _WordDatum('sonnet', 28),
        _WordDatum('thunder', 26),
        _WordDatum('silence', 25),
        _WordDatum('ghost', 24),
        _WordDatum('flower', 23),
        _WordDatum('whisper', 22),
        _WordDatum('truth', 21),
        _WordDatum('time', 20),
        _WordDatum('star', 19),
        _WordDatum('gold', 18),
        _WordDatum('dagger', 18),
        _WordDatum('velvet', 17),
        _WordDatum('banquet', 16),
        _WordDatum('verse', 16),
        _WordDatum('herald', 15),
        _WordDatum('destiny', 15),
        _WordDatum('moon', 14),
        _WordDatum('rose', 14),
        _WordDatum('wonder', 13),
        _WordDatum('dawn', 13),
        _WordDatum('raven', 12),
        _WordDatum('magic', 12),
        _WordDatum('echo', 11),
      ],
      _WordCorpus.cosmos: <_WordDatum>[
        _WordDatum('nebula', 96),
        _WordDatum('galaxy', 88),
        _WordDatum('gravity', 80),
        _WordDatum('orbit', 73),
        _WordDatum('pulsar', 67),
        _WordDatum('eclipse', 63),
        _WordDatum('supernova', 58),
        _WordDatum('photon', 54),
        _WordDatum('cosmos', 50),
        _WordDatum('horizon', 47),
        _WordDatum('quasar', 45),
        _WordDatum('aurora', 43),
        _WordDatum('comet', 40),
        _WordDatum('spectrum', 38),
        _WordDatum('exoplanet', 36),
        _WordDatum('parallax', 35),
        _WordDatum('equinox', 33),
        _WordDatum('zenith', 32),
        _WordDatum('asteroid', 30),
        _WordDatum('corona', 29),
        _WordDatum('solstice', 28),
        _WordDatum('voyager', 27),
        _WordDatum('redshift', 25),
        _WordDatum('magnetar', 24),
        _WordDatum('transit', 23),
        _WordDatum('cluster', 22),
        _WordDatum('apogee', 21),
        _WordDatum('perigee', 20),
        _WordDatum('plasma', 19),
        _WordDatum('fusion', 19),
        _WordDatum('lunar', 18),
        _WordDatum('solar', 17),
        _WordDatum('meteor', 17),
        _WordDatum('europa', 16),
        _WordDatum('titan', 15),
        _WordDatum('crater', 15),
        _WordDatum('cassini', 14),
        _WordDatum('rings', 14),
        _WordDatum('albedo', 13),
        _WordDatum('binary', 13),
        _WordDatum('meridian', 12),
        _WordDatum('dust', 12),
      ],
    };

final class _PlacedWord({
  required final _WordDatum datum,
  required final double fontSize,
  required final bool vertical,
  required final Color color,
  required final Rect bounds,
  required final TextPainter painter,
});

List<Color> _paletteColors(_CloudPalette palette, int count) {
  switch (palette) {
    case _CloudPalette.tableau10:
      final list = schemeTableau10.toUiColors();
      return List<Color>.generate(count, (i) => list[i % list.length]);
    case _CloudPalette.observable10:
      final list = schemeObservable10.toUiColors();
      return List<Color>.generate(count, (i) => list[i % list.length]);
    case _CloudPalette.viridis:
      final interp = interpolateViridis.toUiColorInterpolator();
      return List<Color>.generate(
        count,
        (i) => interp(0.12 + 0.78 * (i / math.max(1, count - 1))),
      );
  }
}

/// Archimedean spiral collision-free word cloud layout engine.
List<_PlacedWord> _layoutWordCloud({
  required List<_WordDatum> words,
  required Size size,
  required _OrientationMode orientation,
  required _CloudPalette palette,
  required int seed,
  required bool compact,
}) {
  if (size.width < 40 || size.height < 40) return <_PlacedWord>[];

  final sorted = List<_WordDatum>.of(words)
    ..sort((a, b) => b.count.compareTo(a.count));
  final subset = compact ? sorted.take(22).toList() : sorted;

  final minCount = subset.last.count.toDouble();
  final maxCount = subset.first.count.toDouble();
  final minFont = compact ? 9.0 : 13.0;
  final maxFont = compact
      ? math.min<double>(26, size.height * 0.21)
      : math.min<double>(56, math.min(size.width, size.height) * 0.145);

  final fontScale = scaleSqrt(
    domain: [minCount, maxCount],
    range: [minFont, maxFont],
  );
  final colors = _paletteColors(palette, subset.length);
  final rng = math.Random(seed);

  final placed = <_PlacedWord>[];
  final pad = compact ? 2.0 : 4.0;
  final margin = compact ? 6.0 : 16.0;
  final stageRect = Rect.fromLTWH(
    margin,
    margin,
    math.max<double>(10, size.width - margin * 2),
    math.max<double>(10, size.height - margin * 2),
  );
  final aspect = stageRect.width / math.max<double>(1, stageRect.height);

  for (var i = 0; i < subset.length; i++) {
    final datum = subset[i];
    final fontSize = fontScale(datum.count);
    final vertical =
        orientation == _OrientationMode.mixed &&
        i > 0 &&
        rng.nextDouble() < 0.32;
    final color = colors[i];

    final tp = TextPainter(
      text: TextSpan(
        text: datum.word,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: i < 6 ? FontWeight.w800 : FontWeight.w600,
          letterSpacing: -0.3,
          height: 1.02,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final bw = vertical ? tp.height : tp.width;
    final bh = vertical ? tp.width : tp.height;

    final startX = stageRect.center.dx + (rng.nextDouble() - 0.5) * 28;
    final startY = stageRect.center.dy + (rng.nextDouble() - 0.5) * 18;
    final stepSign = rng.nextBool() ? 1.0 : -1.0;

    Rect? chosen;
    var lastHit = -1;
    const maxSteps = 900;
    for (var step = 0; step < maxSteps; step++) {
      final t = step * 0.22 * stepSign;
      final r = (compact ? 1.2 : 2.1) * t.abs();
      final cx = startX + r * math.cos(t) * aspect;
      final cy = startY + r * math.sin(t);
      final candidate = Rect.fromCenter(
        center: Offset(cx, cy),
        width: bw,
        height: bh,
      );

      if (candidate.left < stageRect.left ||
          candidate.right > stageRect.right ||
          candidate.top < stageRect.top ||
          candidate.bottom > stageRect.bottom) {
        continue;
      }

      final padded = candidate.inflate(pad);
      // The word that blocked the last step most often blocks this one too:
      // test it first (same answer, far fewer tests).
      var overlaps = lastHit >= 0 && padded.overlaps(placed[lastHit].bounds);
      for (var k = 0; !overlaps && k < placed.length; k++) {
        if (padded.overlaps(placed[k].bounds)) {
          overlaps = true;
          lastHit = k;
        }
      }
      if (!overlaps) {
        chosen = candidate;
        break;
      }
    }

    if (chosen != null) {
      placed.add(
        _PlacedWord(
          datum: datum,
          fontSize: fontSize,
          vertical: vertical,
          color: color,
          bounds: chosen,
          painter: tp,
        ),
      );
    }
  }

  return placed;
}

final Map<
  (_WordCorpus, _OrientationMode, _CloudPalette, int, bool, int, int),
  List<_PlacedWord>
>
_layoutCache = {};

/// [_layoutWordCloud] keyed by its inputs and the size quantized to 8 px:
/// thumbnail copies and later page visits reuse the text layout and the
/// spiral placement.
List<_PlacedWord> _cachedWordCloud({
  required _WordCorpus corpus,
  required Size size,
  required _OrientationMode orientation,
  required _CloudPalette palette,
  required int seed,
  required bool compact,
}) {
  final key = (
    corpus,
    orientation,
    palette,
    seed,
    compact,
    (size.width / 8).round(),
    (size.height / 8).round(),
  );
  final cached = _layoutCache.remove(key);
  if (cached != null) return _layoutCache[key] = cached;
  final words = _layoutWordCloud(
    words: _corpora[corpus]!,
    size: size,
    orientation: orientation,
    palette: palette,
    seed: seed,
    compact: compact,
  );
  if (_layoutCache.length >= 12) _layoutCache.remove(_layoutCache.keys.first);
  return _layoutCache[key] = words;
}

/// Live miniature thumbnail for the Word cloud gallery card.
class const WordCloudThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [WordCloudThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final words = _cachedWordCloud(
          corpus: _WordCorpus.d3,
          size: size,
          orientation: _OrientationMode.mixed,
          palette: _CloudPalette.tableau10,
          seed: 7,
          compact: true,
        );
        return CustomPaint(
          size: size,
          painter: _WordCloudPainter(
            words: words,
            hoveredIndex: null,
            colorScheme: scheme,
          ),
        );
      },
    );
  }
}

/// Interactive Archimedean-spiral collision-free word cloud (`@d3/word-cloud`).
class const WordCloudPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [WordCloudPage].
  this;

  @override
  State<WordCloudPage> createState() => _WordCloudPageState();
}

class _WordCloudPageState() extends State<WordCloudPage> {
  _WordCorpus _corpus = _WordCorpus.d3;
  _OrientationMode _orientation = _OrientationMode.mixed;
  _CloudPalette _palette = _CloudPalette.tableau10;
  int _seed = 11;
  int? _hoveredIndex;

  // Cached layout keyed by parameters + quantized canvas size.
  List<_PlacedWord> _cachedWords = <_PlacedWord>[];
  String _cacheKey = '';

  List<_PlacedWord> _resolveLayout(Size size) {
    final qw = (size.width / 8).round();
    final qh = (size.height / 8).round();
    final key = '$_corpus|$_orientation|$_palette|$_seed|$qw|$qh';
    if (key != _cacheKey) {
      _cacheKey = key;
      _cachedWords = _cachedWordCloud(
        corpus: _corpus,
        size: size,
        orientation: _orientation,
        palette: _palette,
        seed: _seed,
        compact: false,
      );
      _hoveredIndex = null;
    }
    return _cachedWords;
  }

  void _updateHover(Offset? pos) {
    if (pos == null) {
      if (_hoveredIndex != null) setState(() => _hoveredIndex = null);
      return;
    }
    int? hit;
    for (var i = 0; i < _cachedWords.length; i++) {
      if (_cachedWords[i].bounds.inflate(3).contains(pos)) {
        hit = i;
        break;
      }
    }
    if (hit != _hoveredIndex) {
      setState(() => _hoveredIndex = hit);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelMedium
        ?.copyWith(fontWeight: FontWeight.w600);
    final hovered =
        _hoveredIndex != null && _hoveredIndex! < _cachedWords.length
        ? _cachedWords[_hoveredIndex!]
        : null;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 470,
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
              Text('Corpus', style: labelStyle),
              for (final c in _WordCorpus.values)
                ChoiceChip(
                  label: Text(c.label),
                  selected: _corpus == c,
                  onSelected: (_) => setState(() => _corpus = c),
                ),
            ],
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Angle', style: labelStyle),
              for (final m in _OrientationMode.values)
                ChoiceChip(
                  label: Text(m.label),
                  selected: _orientation == m,
                  onSelected: (_) => setState(() => _orientation = m),
                ),
            ],
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Palette', style: labelStyle),
              for (final p in _CloudPalette.values)
                ChoiceChip(
                  label: Text(p.label),
                  selected: _palette == p,
                  onSelected: (_) => setState(() => _palette = p),
                ),
            ],
          ),
          OutlinedButton.icon(
            onPressed: () => setState(() => _seed += 7),
            icon: const Icon(Icons.shuffle_rounded, size: 16),
            label: const Text('Re-layout'),
          ),
        ],
      ),
      readout: Text(
        hovered == null
            ? 'Hover or tap any word to inspect its frequency · '
                  'Placed ${_cachedWords.length} / '
                  '${_corpora[_corpus]!.length} words'
            : '"${hovered.datum.word}" · frequency: ${hovered.datum.count} · '
                  'size: ${hovered.fontSize.toStringAsFixed(1)} px · '
                  'angle: ${hovered.vertical ? '90°' : '0°'}',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontFamily: hovered == null ? null : 'monospace',
          color: scheme.onSurfaceVariant,
        ),
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final words = _resolveLayout(size);
          return MouseRegion(
            onHover: (e) => _updateHover(e.localPosition),
            onExit: (_) => _updateHover(null),
            child: GestureDetector(
              onTapDown: (d) => _updateHover(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _WordCloudPainter(
                  words: words,
                  hoveredIndex: _hoveredIndex,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Archimedean spiral collision-free layout built with '
          'flutter_d3_scale_port (scaleSqrt) for perceptual font sizing and '
          'flutter_d3_scale_chromatic_port (schemeTableau10, '
          'schemeObservable10, interpolateViridis).',
    );
  }
}

class _WordCloudPainter({
  required final List<_PlacedWord> words,
  required final int? hoveredIndex,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final hasHover = hoveredIndex != null;

    for (var i = 0; i < words.length; i++) {
      final w = words[i];
      final isHovered = i == hoveredIndex;

      if (isHovered) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            w.bounds.inflate(5),
            const Radius.circular(6),
          ),
          Paint()..color = w.color.withValues(alpha: 0.16),
        );
      }

      canvas.save();
      if (hasHover && !isHovered) {
        canvas.saveLayer(
          w.bounds.inflate(4),
          Paint()..color = Colors.white.withValues(alpha: 0.36),
        );
      }

      if (w.vertical) {
        canvas
          ..translate(w.bounds.center.dx, w.bounds.center.dy)
          ..rotate(-math.pi / 2);
        w.painter.paint(
          canvas,
          Offset(-w.painter.width / 2, -w.painter.height / 2),
        );
      } else {
        w.painter.paint(canvas, w.bounds.topLeft);
      }

      if (hasHover && !isHovered) {
        canvas.restore();
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _WordCloudPainter oldDelegate) =>
      words != oldDelegate.words ||
      hoveredIndex != oldDelegate.hoveredIndex ||
      colorScheme != oldDelegate.colorScheme;
}
