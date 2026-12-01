// Original code, not ported from D3: zero-rebuild interactive d3-selection
// General Update Pattern demo rendered via D3Node + D3ScenePainter.

import 'dart:math' as math;

import 'package:flutter_d3_selection_port/flutter_d3_selection_port.dart';
import 'package:material_ui/material_ui.dart';

/// Immutable datum bound to each letter bar in the General Update Pattern.
final class const _LetterDatum(
  final String letter,
  final double height,
  final int generation,
);

/// Snapshot of the latest data-join partition counts.
final class const _JoinStats({
  required final int enterCount,
  required final int updateCount,
  required final int exitCount,
  required final int totalNodes,
  required final bool keyed,
  required final int cycle,
});

/// Snapshot of an inspected [D3Node] for the narrow inspector panel.
final class const _InspectedNode({
  required final String tag,
  required final String id,
  required final String classes,
  required final String datumSummary,
  required final String attributesSummary,
  required final bool pinned,
});

const List<String> _alphabet = <String>[
  'A',
  'B',
  'C',
  'D',
  'E',
  'F',
  'G',
  'H',
  'I',
  'J',
  'K',
  'L',
  'M',
  'N',
  'O',
  'P',
  'Q',
  'R',
  'S',
  'T',
  'U',
  'V',
  'W',
  'X',
  'Y',
  'Z',
];

const String _enterFill = '#2e7d32';
const String _updateFill = '#1565c0';
const String _exitFill = '#c62828';
const String _highlightStroke = '#f59e0b';

/// Interactive `d3-selection` General Update Pattern visualizer.
///
/// Renders a pure-Dart [D3Node] scene tree directly onto Flutter's `Canvas`
/// through [D3SceneView] (`RepaintBoundary` + `D3ScenePainter(repaint: ...)`)
/// with zero `setState` calls during joins, hover, or node inspection.
class const SelectionDemoPage({super.key}) extends StatefulWidget {
  /// Creates the `d3-selection` demo page.
  this;

  @override
  State<SelectionDemoPage> createState() => _SelectionDemoPageState();
}

class _SelectionDemoPageState() extends State<SelectionDemoPage> {
  final math.Random _rng = math.Random(42);
  final D3Node _sceneRoot = D3Node.svg();
  late final D3Node _axisLayer = _sceneRoot.appendChild(
    D3Node.svg('g')..id = 'axis-layer',
  );
  late final D3Node _barsLayer = _sceneRoot.appendChild(
    D3Node.svg('g')..id = 'bars-layer',
  );
  late final D3Node _labelsLayer = _sceneRoot.appendChild(
    D3Node.svg('g')..id = 'labels-layer',
  );

  final D3SceneRenderCache _renderCache = D3SceneRenderCache();
  final _SceneNotifier _sceneNotifier = _SceneNotifier();
  final ValueNotifier<bool> _keyedJoin = ValueNotifier<bool>(true);
  final ValueNotifier<_JoinStats> _stats = ValueNotifier<_JoinStats>(
    const _JoinStats(
      enterCount: 0,
      updateCount: 0,
      exitCount: 0,
      totalNodes: 0,
      keyed: true,
      cycle: 0,
    ),
  );
  final ValueNotifier<_InspectedNode?> _inspected =
      ValueNotifier<_InspectedNode?>(null);

  List<_LetterDatum> _currentData = const <_LetterDatum>[];
  D3Node? _hoveredNode;
  D3Node? _selectedNode;
  int _generation = 0;
  double _lastWidth = 760;

  @override
  void initState() {
    super.initState();
    _axisLayer.appendChild(
      D3Node.svg('line')
        ..id = 'baseline'
        ..setAttribute('x1', '24')
        ..setAttribute('y1', '264')
        ..setAttribute('x2', '736')
        ..setAttribute('y2', '264')
        ..setAttribute('stroke', '#94a3b8')
        ..setAttribute('stroke-width', '1.5'),
    );
    _applyJoin(_sampleLetters(initial: true));
  }

  @override
  void dispose() {
    _sceneNotifier.dispose();
    _keyedJoin.dispose();
    _stats.dispose();
    _inspected.dispose();
    super.dispose();
  }

  List<_LetterDatum> _sampleLetters({bool initial = false}) {
    _generation++;
    final pool = List<String>.of(_alphabet);
    if (initial) {
      const starter = <String>[
        'A',
        'C',
        'D',
        'F',
        'H',
        'J',
        'M',
        'P',
        'R',
        'T',
        'W',
        'Z',
      ];
      return <_LetterDatum>[
        for (var i = 0; i < starter.length; i++)
          _LetterDatum(starter[i], _heightFor(starter[i]), _generation),
      ];
    }
    pool.shuffle(_rng);
    final count = 8 + _rng.nextInt(9); // 8..16 letters
    final chosen = pool.sublist(0, count)..sort();
    return <_LetterDatum>[
      for (final ch in chosen) _LetterDatum(ch, _heightFor(ch), _generation),
    ];
  }

  static double _heightFor(String letter) {
    final code = letter.codeUnitAt(0) - 0x41; // 0..25
    return 44.0 + (code * 7.2);
  }

  void _randomize() => _applyJoin(_sampleLetters());

  void _shuffle() {
    if (_currentData.isEmpty) return;
    _generation++;
    final next = List<_LetterDatum>.of(_currentData)..shuffle(_rng);
    _applyJoin(next);
  }

  void _sort() {
    if (_currentData.isEmpty) return;
    _generation++;
    final next = List<_LetterDatum>.of(_currentData)
      ..sort((a, b) => a.letter.compareTo(b.letter));
    _applyJoin(next);
  }

  void _toggleJoinMode() {
    final nextKeyed = !_keyedJoin.value;
    _keyedJoin.value = nextKeyed;
    // Re-run a join on current data (rotated by 1) to highlight mode contrast.
    if (_currentData.length > 1) {
      final rotated = <_LetterDatum>[
        ..._currentData.sublist(1),
        _currentData.first,
      ];
      _applyJoin(rotated);
    } else {
      _applyJoin(_currentData);
    }
  }

  void _applyJoin(List<_LetterDatum> nextData) {
    _currentData = nextData;
    final keyed = _keyedJoin.value;

    // Remove previously-exited red ghost nodes before computing the new join.
    select(_barsLayer).selectAll('rect.exit').remove();
    select(_labelsLayer).selectAll('text.exit').remove();

    final double canvasW = math.max(360, _lastWidth);
    final innerW = canvasW - 48.0;
    final count = math.max(1, nextData.length);
    final step = innerW / count;
    final double barW = math.min(44, math.max(18, step - 8));
    final offsetX = 24.0 + (innerW - step * count) * 0.5;
    const baselineY = 264.0;

    // Update axis width cleanly.
    _axisLayer
        .querySelector('#baseline')
        ?.setAttribute('x2', (canvasW - 24.0).toStringAsFixed(1));

    // 1. Keyed or Index Data Join on <rect> bars.
    final barJoin = select(_barsLayer)
        .selectAll('rect')
        .data<_LetterDatum>(nextData, key: keyed ? (d, _) => d.letter : null);
    final enterCount = barJoin.enter().size();
    final updateCount = barJoin.update().size();
    final exitCount = barJoin.exit().size();

    barJoin.join(
      enter: (enter) => enter
          .append('rect')
          .classed('bar', true)
          .classed('enter', true)
          .classed('update', false)
          .classed('exit', false)
          .attr('rx', '6')
          .attr('fill', _enterFill)
          .attr('opacity', '0.94')
          .attrBy('id', (_, d, _, _) => 'bar-${d.letter}')
          .attrBy('data-letter', (_, d, _, _) => d.letter)
          .attrBy('data-state', (_, _, _, _) => 'enter')
          .attrBy(
            'x',
            (_, _, i, _) =>
                (offsetX + i * step + (step - barW) * 0.5).toStringAsFixed(1),
          )
          .attrBy(
            'y',
            (_, d, _, _) => (baselineY - d.height).toStringAsFixed(1),
          )
          .attr('width', barW.toStringAsFixed(1))
          .attrBy('height', (_, d, _, _) => d.height.toStringAsFixed(1)),
      update: (update) => update
          .classed('enter', false)
          .classed('update', true)
          .classed('exit', false)
          .attr('fill', _updateFill)
          .attr('opacity', '0.94')
          .attrBy('id', (_, d, _, _) => 'bar-${d.letter}')
          .attrBy('data-letter', (_, d, _, _) => d.letter)
          .attrBy('data-state', (_, _, _, _) => 'update')
          .attrBy(
            'x',
            (_, _, i, _) =>
                (offsetX + i * step + (step - barW) * 0.5).toStringAsFixed(1),
          )
          .attrBy(
            'y',
            (_, d, _, _) => (baselineY - d.height).toStringAsFixed(1),
          )
          .attr('width', barW.toStringAsFixed(1))
          .attrBy('height', (_, d, _, _) => d.height.toStringAsFixed(1)),
      exit: (exit) {
        // Keep exiting bars visible for one step in red below the baseline.
        exit
          ..classed('enter', false)
          ..classed('update', false)
          ..classed('exit', true)
          ..attr('fill', _exitFill)
          ..attr('opacity', '0.78')
          ..attr('data-state', 'exit')
          ..attr('y', '${baselineY + 12}')
          ..attr('height', '34')
          ..attr('width', '28')
          ..attrBy('x', (_, _, i, _) => (28.0 + i * 34.0).toStringAsFixed(1));
      },
    );

    // 2. Parallel Data Join on <text> labels.
    select(_labelsLayer)
        .selectAll('text')
        .data<_LetterDatum>(nextData, key: keyed ? (d, _) => d.letter : null)
        .join(
          enter: (enter) => enter
              .append('text')
              .classed('label', true)
              .classed('enter', true)
              .attr('text-anchor', 'middle')
              .attr('dominant-baseline', 'middle')
              .attr('font-size', '14')
              .attr('font-weight', 'bold')
              .attr('fill', '#ffffff')
              .attrBy(
                'x',
                (_, _, i, _) =>
                    (offsetX + i * step + step * 0.5).toStringAsFixed(1),
              )
              .attrBy(
                'y',
                (_, d, _, _) => (baselineY - d.height + 18).toStringAsFixed(1),
              )
              .textBy((_, d, _, _) => d.letter),
          update: (update) => update
              .classed('enter', false)
              .classed('update', true)
              .attr('fill', '#ffffff')
              .attrBy(
                'x',
                (_, _, i, _) =>
                    (offsetX + i * step + step * 0.5).toStringAsFixed(1),
              )
              .attrBy(
                'y',
                (_, d, _, _) => (baselineY - d.height + 18).toStringAsFixed(1),
              )
              .textBy((_, d, _, _) => d.letter),
          exit: (exit) {
            exit
              ..classed('enter', false)
              ..classed('update', false)
              ..classed('exit', true)
              ..attr('fill', '#ffffff')
              ..attr('font-size', '12')
              ..attr('y', '${baselineY + 29}')
              ..attrBy(
                'x',
                (_, _, i, _) => (28.0 + i * 34.0 + 14.0).toStringAsFixed(1),
              );
          },
        );

    // Clear stale selection if node was removed from the scene tree.
    if (_selectedNode != null && _selectedNode!.parent == null) {
      _selectedNode = null;
      _inspected.value = null;
    } else if (_selectedNode != null) {
      _inspected.value = _describeNode(_selectedNode!, pinned: true);
    }
    _hoveredNode = null;
    _refreshNodeStrokes();

    _stats.value = _JoinStats(
      enterCount: enterCount,
      updateCount: updateCount,
      exitCount: exitCount,
      totalNodes: _barsLayer.children.length,
      keyed: keyed,
      cycle: _stats.value.cycle + 1,
    );
    _sceneNotifier.notify();
  }

  void _relayoutGeometry() {
    final double canvasW = math.max(360, _lastWidth);
    final innerW = canvasW - 48.0;
    final count = math.max(1, _currentData.length);
    final step = innerW / count;
    final double barW = math.min(44, math.max(18, step - 8));
    final offsetX = 24.0 + (innerW - step * count) * 0.5;
    _axisLayer
        .querySelector('#baseline')
        ?.setAttribute('x2', (canvasW - 24.0).toStringAsFixed(1));
    var i = 0;
    for (final bar in _barsLayer.children) {
      if (bar.classes.contains('exit')) continue;
      bar
        ..setAttribute(
          'x',
          (offsetX + i * step + (step - barW) * 0.5).toStringAsFixed(1),
        )
        ..setAttribute('width', barW.toStringAsFixed(1));
      i++;
    }
    var j = 0;
    for (final label in _labelsLayer.children) {
      if (label.classes.contains('exit')) continue;
      label.setAttribute(
        'x',
        (offsetX + j * step + step * 0.5).toStringAsFixed(1),
      );
      j++;
    }
    _sceneNotifier.notify();
  }

  void _refreshNodeStrokes() {
    for (final node in _barsLayer.children) {
      final isSelected = identical(node, _selectedNode);
      final isHovered = identical(node, _hoveredNode);
      if (isSelected) {
        node
          ..setAttribute('stroke', _highlightStroke)
          ..setAttribute('stroke-width', '3');
      } else if (isHovered) {
        node
          ..setAttribute('stroke', '#38bdf8')
          ..setAttribute('stroke-width', '2.5');
      } else {
        node
          ..removeAttribute('stroke')
          ..removeAttribute('stroke-width');
      }
    }
  }

  D3Node? _resolveInspectable(D3Node? hit) {
    if (hit == null) return null;
    if (hit.tag == 'rect') return hit;
    if (hit.tag == 'text') {
      final letter = hit.textContent;
      if (letter.isNotEmpty) {
        return _barsLayer.querySelector('#bar-$letter') ?? hit;
      }
    }
    return hit;
  }

  void _handleHover(D3Node? hit, Offset _) {
    final target = _resolveInspectable(hit);
    if (identical(target, _hoveredNode)) return;
    _hoveredNode = target;
    _refreshNodeStrokes();
    _sceneNotifier.notify();
    if (_selectedNode == null) {
      _inspected.value = target != null
          ? _describeNode(target, pinned: false)
          : null;
    }
  }

  void _handleTap(D3Node? hit, Offset _) {
    final target = _resolveInspectable(hit);
    _selectedNode = target;
    _refreshNodeStrokes();
    _sceneNotifier.notify();
    _inspected.value = target != null
        ? _describeNode(target, pinned: true)
        : null;
  }

  static _InspectedNode _describeNode(D3Node node, {required bool pinned}) {
    final d = node.datumAs<_LetterDatum>();
    final datumStr = d != null
        ? 'LetterDatum(letter: "${d.letter}", '
              'height: ${d.height.toStringAsFixed(1)}, gen: ${d.generation})'
        : '${node.datum ?? "none"}';
    final attrs = node.attributes.entries
        .where((e) => e.key != 'class')
        .map((e) => '${e.key}="${e.value}"')
        .join(', ');
    return _InspectedNode(
      tag: node.tag,
      id: node.id ?? '(none)',
      classes: node.classes.isEmpty ? '(none)' : node.classes.join(' '),
      datumSummary: datumStr,
      attributesSummary: attrs.isEmpty ? '(none)' : attrs,
      pinned: pinned,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'General Update Pattern (D3Node + D3ScenePainter)',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Pure-Dart virtual scene tree with keyed or indexed data joins '
            'rendered directly onto Flutter Canvas. Green = Enter, Blue = '
            'Update, Red = Exit (shown below the baseline until next join).',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              FilledButton.icon(
                key: const ValueKey('selection.randomize'),
                onPressed: _randomize,
                icon: const Icon(Icons.shuffle_on_outlined),
                label: const Text('Randomize Letters'),
              ),
              OutlinedButton.icon(
                key: const ValueKey('selection.shuffle'),
                onPressed: _shuffle,
                icon: const Icon(Icons.swap_horiz),
                label: const Text('Shuffle'),
              ),
              OutlinedButton.icon(
                key: const ValueKey('selection.sort'),
                onPressed: _sort,
                icon: const Icon(Icons.sort_by_alpha),
                label: const Text('Sort'),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: _keyedJoin,
                builder: (context, keyed, _) => FilterChip(
                  key: const ValueKey('selection.toggleMode'),
                  selected: keyed,
                  onSelected: (_) => _toggleJoinMode(),
                  label: Text(keyed ? 'Keyed Join (by letter)' : 'Index Join'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Narrow ValueListenableBuilder isolates live partition counts so
          // buttons and toggles rebuild 0 times per join or hover.
          ValueListenableBuilder<_JoinStats>(
            valueListenable: _stats,
            builder: (context, stats, _) => Wrap(
              key: const ValueKey('selection.stats'),
              spacing: 10,
              runSpacing: 8,
              children: <Widget>[
                _StatBadge(
                  label: 'Enter',
                  count: stats.enterCount,
                  color: const Color(0xFF2E7D32),
                ),
                _StatBadge(
                  label: 'Update',
                  count: stats.updateCount,
                  color: const Color(0xFF1565C0),
                ),
                _StatBadge(
                  label: 'Exit',
                  count: stats.exitCount,
                  color: const Color(0xFFC62828),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Cycle #${stats.cycle} · ${stats.keyed ? "Keyed" : "Index"}'
                    ' · ${stats.totalNodes} rect nodes',
                    style: const TextStyle(
                      fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 324,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                if ((constraints.maxWidth - _lastWidth).abs() > 4) {
                  _lastWidth = constraints.maxWidth;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) _relayoutGeometry();
                  });
                }
                return DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLowest,
                    border: Border.all(color: colorScheme.outlineVariant),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: D3SceneView(
                      key: const ValueKey('selection.viewport'),
                      root: _sceneRoot,
                      repaint: _sceneNotifier,
                      cache: _renderCache,
                      onNodeHover: _handleHover,
                      onNodeTap: _handleTap,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          // Narrow ValueListenableBuilder for node inspection details.
          ValueListenableBuilder<_InspectedNode?>(
            valueListenable: _inspected,
            builder: (context, info, _) => Container(
              key: const ValueKey('selection.inspector'),
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                border: Border.all(color: colorScheme.outlineVariant),
                borderRadius: BorderRadius.circular(10),
              ),
              child: info == null
                  ? Text(
                      'Hover or click any bar on the canvas to inspect its '
                      'D3Node tag, classes, attributes, and bound datum.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Inspected D3Node (<${info.tag}#${info.id}>)'
                          '${info.pinned ? " · pinned" : " · hover"}',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 6),
                        Text('Tag: ${info.tag}'),
                        Text('Classes: ${info.classes}'),
                        Text('Datum: ${info.datumSummary}'),
                        Text('Attributes: ${info.attributesSummary}'),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _SceneNotifier() extends ChangeNotifier {
  void notify() => notifyListeners();
}

class const _StatBadge({
  required final String label,
  required final int count,
  required final Color color,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      border: Border.all(color: color.withValues(alpha: 0.5)),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      '$label: $count',
      style: TextStyle(
        color: color,
        fontWeight: FontWeight.w600,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      ),
    ),
  );
}
