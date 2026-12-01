// Original code, not ported from D3: Tree of Life (@d3/tree-of-life).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_hierarchy_port/flutter_d3_hierarchy_port.dart';
import 'package:flutter_d3_scale_chromatic_port/flutter_d3_scale_chromatic_port.dart';
import 'package:material_ui/material_ui.dart';

enum _LifeDomain(final String label) {
  bacteria('Bacteria'),
  archaea('Archaea'),
  eukaryota('Eukaryota'),
}

final class const _PhyloNode(
  final String name, {
  final double length = 0.0,
  final _LifeDomain? domain,
  final List<_PhyloNode> children = const [],
});

/// Curated phylogenetic Tree of Life across Bacteria, Archaea, and Eukaryota
/// with evolutionary branch substitution lengths (modeled after
/// `@d3/tree-of-life`).
const _PhyloNode _treeOfLifeData = _PhyloNode(
  'LUCA',
  children: [
    _PhyloNode(
      'Bacteria',
      length: 0.14,
      domain: _LifeDomain.bacteria,
      children: [
        _PhyloNode(
          'Proteobacteria',
          length: 0.16,
          children: [
            _PhyloNode(
              'Gammaproteobacteria',
              length: 0.12,
              children: [
                _PhyloNode('Escherichia coli', length: 0.14),
                _PhyloNode('Salmonella enterica', length: 0.13),
                _PhyloNode('Vibrio cholerae', length: 0.21),
                _PhyloNode('Pseudomonas aeruginosa', length: 0.24),
                _PhyloNode('Yersinia pestis', length: 0.16),
              ],
            ),
            _PhyloNode(
              'Alphaproteobacteria',
              length: 0.19,
              children: [
                _PhyloNode('Rickettsia prowazekii', length: 0.34),
                _PhyloNode('Agrobacterium tumefaciens', length: 0.22),
                _PhyloNode('Caulobacter crescentus', length: 0.25),
              ],
            ),
            _PhyloNode(
              'Epsilonproteobacteria',
              length: 0.26,
              children: [
                _PhyloNode('Helicobacter pylori', length: 0.31),
                _PhyloNode('Campylobacter jejuni', length: 0.28),
              ],
            ),
          ],
        ),
        _PhyloNode(
          'Firmicutes',
          length: 0.20,
          children: [
            _PhyloNode('Bacillus subtilis', length: 0.19),
            _PhyloNode('Staphylococcus aureus', length: 0.22),
            _PhyloNode('Clostridium botulinum', length: 0.27),
            _PhyloNode('Lactobacillus casei', length: 0.24),
            _PhyloNode('Streptococcus pneumoniae', length: 0.26),
          ],
        ),
        _PhyloNode(
          'Cyanobacteria',
          length: 0.23,
          children: [
            _PhyloNode('Prochlorococcus marinus', length: 0.29),
            _PhyloNode('Synechocystis sp.', length: 0.21),
            _PhyloNode('Nostoc punctiforme', length: 0.20),
            _PhyloNode('Anabaena variabilis', length: 0.18),
          ],
        ),
        _PhyloNode(
          'Actinobacteria',
          length: 0.21,
          children: [
            _PhyloNode('Mycobacterium tuberculosis', length: 0.26),
            _PhyloNode('Streptomyces coelicolor', length: 0.23),
            _PhyloNode('Bifidobacterium longum', length: 0.29),
          ],
        ),
        _PhyloNode(
          'Spirochaetes',
          length: 0.30,
          children: [
            _PhyloNode('Borrelia burgdorferi', length: 0.36),
            _PhyloNode('Treponema pallidum', length: 0.34),
          ],
        ),
        _PhyloNode(
          'Thermotogae',
          length: 0.15,
          children: [
            _PhyloNode('Thermotoga maritima', length: 0.20),
            _PhyloNode('Aquifex aeolicus', length: 0.18),
          ],
        ),
      ],
    ),
    _PhyloNode(
      'Archaea',
      length: 0.13,
      domain: _LifeDomain.archaea,
      children: [
        _PhyloNode(
          'Euryarchaeota',
          length: 0.17,
          children: [
            _PhyloNode('Halobacterium salinarum', length: 0.29),
            _PhyloNode('Methanocaldococcus jannaschii', length: 0.23),
            _PhyloNode('Pyrococcus furiosus', length: 0.18),
            _PhyloNode('Thermoplasma acidophilum', length: 0.31),
            _PhyloNode('Archaeoglobus fulgidus', length: 0.22),
          ],
        ),
        _PhyloNode(
          'Crenarchaeota',
          length: 0.15,
          children: [
            _PhyloNode('Sulfolobus solfataricus', length: 0.25),
            _PhyloNode('Pyrobaculum aerophilum', length: 0.21),
            _PhyloNode('Aeropyrum pernix', length: 0.23),
          ],
        ),
        _PhyloNode(
          'Thaumarchaeota',
          length: 0.22,
          children: [
            _PhyloNode('Nitrosopumilus maritimus', length: 0.24),
            _PhyloNode('Cenarchaeum symbiosum', length: 0.22),
          ],
        ),
      ],
    ),
    _PhyloNode(
      'Eukaryota',
      length: 0.18,
      domain: _LifeDomain.eukaryota,
      children: [
        _PhyloNode(
          'Metazoa',
          length: 0.15,
          children: [
            _PhyloNode('Homo sapiens', length: 0.20),
            _PhyloNode('Mus musculus', length: 0.21),
            _PhyloNode('Danio rerio', length: 0.23),
            _PhyloNode('Drosophila melanogaster', length: 0.29),
            _PhyloNode('Caenorhabditis elegans', length: 0.34),
          ],
        ),
        _PhyloNode(
          'Fungi',
          length: 0.19,
          children: [
            _PhyloNode('Saccharomyces cerevisiae', length: 0.28),
            _PhyloNode('Schizosaccharomyces pombe', length: 0.25),
            _PhyloNode('Neurospora crassa', length: 0.24),
            _PhyloNode('Aspergillus nidulans', length: 0.22),
          ],
        ),
        _PhyloNode(
          'Viridiplantae',
          length: 0.18,
          children: [
            _PhyloNode('Arabidopsis thaliana', length: 0.22),
            _PhyloNode('Oryza sativa', length: 0.23),
            _PhyloNode('Physcomitrium patens', length: 0.19),
            _PhyloNode('Chlamydomonas reinhardtii', length: 0.28),
          ],
        ),
        _PhyloNode(
          'Protists',
          length: 0.24,
          children: [
            _PhyloNode('Plasmodium falciparum', length: 0.38),
            _PhyloNode('Dictyostelium discoideum', length: 0.26),
            _PhyloNode('Trypanosoma brucei', length: 0.40),
            _PhyloNode('Giardia lamblia', length: 0.44),
          ],
        ),
      ],
    ),
  ],
);

final class _PhyloLayout(
  final HierarchyPointNode<_PhyloNode> root,
  final Map<HierarchyPointNode<_PhyloNode>, double> branchRadii,
  final Map<HierarchyPointNode<_PhyloNode>, double> cumulativeLengths,
  final Map<HierarchyPointNode<_PhyloNode>, _LifeDomain?> domains,
  final double outerRadius,
);

double _maxBranchLength(HierarchyPointNode<_PhyloNode> node) {
  final children = node.children;
  var maxChild = 0.0;
  if (children != null) {
    for (final c in children) {
      final v = _maxBranchLength(c);
      if (v > maxChild) maxChild = v;
    }
  }
  return node.data.length + maxChild;
}

_PhyloLayout _computeTreeOfLife(double innerRadius) {
  final root =
      hierarchy<_PhyloNode>(
          _treeOfLifeData,
          (d) => d.children.isEmpty ? null : d.children,
        )
        ..sum((d) => d.children.isEmpty ? 1 : 0)
        ..sort((a, b) {
          final cmp = (a.value ?? 0).compareTo(b.value ?? 0);
          return cmp != 0 ? cmp : a.data.name.compareTo(b.data.name);
        });

  final pointRoot = cluster<_PhyloNode>(
    size: (2 * math.pi, math.max<double>(1, innerRadius)),
    separation: (a, b) => 1.0,
  )(root);

  final maxLen = math.max<double>(1e-6, _maxBranchLength(pointRoot));
  final k = innerRadius / maxLen;
  final branchRadii = <HierarchyPointNode<_PhyloNode>, double>{};
  final cumulativeLengths = <HierarchyPointNode<_PhyloNode>, double>{};
  final domains = <HierarchyPointNode<_PhyloNode>, _LifeDomain?>{};

  void assign(
    HierarchyPointNode<_PhyloNode> node,
    double y0,
    _LifeDomain? inheritedDomain,
  ) {
    final cum = y0 + node.data.length;
    final dom = node.data.domain ?? inheritedDomain;
    cumulativeLengths[node] = cum;
    branchRadii[node] = cum * k;
    domains[node] = dom;
    final children = node.children;
    if (children != null) {
      for (final c in children) {
        assign(c, cum, dom);
      }
    }
  }

  assign(pointRoot, 0, null);
  return _PhyloLayout(
    pointRoot,
    branchRadii,
    cumulativeLengths,
    domains,
    innerRadius,
  );
}

Color _domainColor(_LifeDomain? domain, ColorScheme scheme) {
  final palette = schemeTableau10.toUiColors();
  return switch (domain) {
    _LifeDomain.bacteria => palette[0],
    _LifeDomain.archaea => palette[1],
    _LifeDomain.eukaryota => palette[4],
    null => scheme.onSurfaceVariant,
  };
}

Offset _phyloPolar(double angle, double radius) {
  final a = angle - math.pi / 2;
  return Offset(radius * math.cos(a), radius * math.sin(a));
}

/// Builds the stepped polar connector (circular arc at [r0] from [angle0] to
/// [angle1], followed by a radial spoke out to [r1]), matching `@d3/tree-of-life`.
Path _buildSteppedPolarArc(double angle0, double r0, double angle1, double r1) {
  final a0 = angle0 - math.pi / 2;
  final a1 = angle1 - math.pi / 2;
  final path = Path()..moveTo(r0 * math.cos(a0), r0 * math.sin(a0));
  final sweep = a1 - a0;
  if (r0 > 0.5 && sweep.abs() > 1e-6) {
    path.arcTo(
      Rect.fromCircle(center: Offset.zero, radius: r0),
      a0,
      sweep,
      false,
    );
  }
  path.lineTo(r1 * math.cos(a1), r1 * math.sin(a1));
  return path;
}

/// Adds the stepped polar connector of [_buildSteppedPolarArc] to [path],
/// with the arc as straight pieces of about 4 px, for a small thumbnail.
void _addSteppedPolarPolyline(
  Path path,
  double angle0,
  double r0,
  double angle1,
  double r1,
) {
  final a0 = angle0 - math.pi / 2;
  final a1 = angle1 - math.pi / 2;
  path.moveTo(r0 * math.cos(a0), r0 * math.sin(a0));
  final sweep = a1 - a0;
  if (r0 > 0.5 && sweep.abs() > 1e-6) {
    final steps = math.max(1, (sweep.abs() * r0 / 4).ceil());
    for (var k = 1; k <= steps; k++) {
      final a = a0 + sweep * k / steps;
      path.lineTo(r0 * math.cos(a), r0 * math.sin(a));
    }
  }
  path.lineTo(r1 * math.cos(a1), r1 * math.sin(a1));
}

String _phyloKey(HierarchyNode<_PhyloNode> node) =>
    node.ancestors().reversed.map((n) => n.data.name).join(' / ');

/// Live miniature thumbnail for the Tree of Life gallery card.
class const TreeOfLifeThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [TreeOfLifeThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _TreeOfLifeThumbnailPainter(colorScheme: scheme),
    );
  }
}

class _TreeOfLifeThumbnailPainter({required final ColorScheme colorScheme})
    extends CustomPainter {
  static Size? _cachedSize;
  static Map<_LifeDomain?, Path> _paths = const {};

  /// The links of [size] in one path per domain.
  static Map<_LifeDomain?, Path> _pathsFor(Size size) {
    if (size == _cachedSize) return _paths;
    final r = math.min(size.width, size.height) * 0.43;
    final layout = _computeTreeOfLife(r);
    final paths = <_LifeDomain?, Path>{};
    for (final link in layout.root.links()) {
      _addSteppedPolarPolyline(
        paths[layout.domains[link.target]] ??= Path(),
        link.source.x,
        layout.branchRadii[link.source] ?? 0,
        link.target.x,
        layout.branchRadii[link.target] ?? 0,
      );
    }
    _cachedSize = size;
    return _paths = paths;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05
      ..strokeCap = StrokeCap.round;

    for (final MapEntry(key: domain, value: path) in _pathsFor(size).entries) {
      paint.color = _domainColor(domain, colorScheme).withValues(alpha: 0.85);
      canvas.drawPath(path, paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TreeOfLifeThumbnailPainter oldDelegate) =>
      colorScheme != oldDelegate.colorScheme;
}

/// Interactive circular phylogenetic Tree of Life (`@d3/tree-of-life`).
class const TreeOfLifePage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [TreeOfLifePage].
  this;

  @override
  State<TreeOfLifePage> createState() => _TreeOfLifePageState();
}

class _TreeOfLifePageState() extends State<TreeOfLifePage> {
  bool _showBranchLength = true;
  _LifeDomain? _selectedDomain;
  final ValueNotifier<String?> _hoveredKey = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _hoveredSummary = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _hoveredDetail = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _hoveredKey.dispose();
    _hoveredSummary.dispose();
    _hoveredDetail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      chartHeight: 580,
      controls: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilterChip(
            label: const Text('Show branch length'),
            selected: _showBranchLength,
            onSelected: (v) => setState(() => _showBranchLength = v),
          ),
          const SizedBox(width: 4),
          Text(
            'Clade',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          ChoiceChip(
            label: const Text('All'),
            selected: _selectedDomain == null,
            onSelected: (_) => setState(() => _selectedDomain = null),
          ),
          for (final dom in _LifeDomain.values)
            ChoiceChip(
              avatar: CircleAvatar(
                radius: 5,
                backgroundColor: _domainColor(dom, scheme),
              ),
              label: Text(dom.label),
              selected: _selectedDomain == dom,
              onSelected: (_) => setState(
                () => _selectedDomain = _selectedDomain == dom ? null : dom,
              ),
            ),
        ],
      ),
      readout: ValueListenableBuilder<String?>(
        valueListenable: _hoveredKey,
        builder: (context, key, _) {
          final summary = _hoveredSummary.value;
          if (key == null || summary == null) {
            return Text(
              'Hover or tap any species or branch to trace its phylogeny back '
              'to LUCA. Toggle "Show branch length" to compare cladogram vs '
              'phylogram distances.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            );
          }
          final detail = _hoveredDetail.value ?? '';
          return Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                summary,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.italic,
                ),
              ),
              Text(
                detail,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );
        },
      ),
      chart: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final innerR = math.max<double>(
            64,
            math.min(size.width, size.height) * 0.5 - 122,
          );
          final layout = _computeTreeOfLife(innerR);
          final center = Offset(size.width / 2, size.height / 2);

          void hitTest(Offset local) {
            final p = local - center;
            final dist = p.distance;
            var angle = math.atan2(p.dy, p.dx) + math.pi / 2;
            if (angle < 0) angle += 2 * math.pi;

            HierarchyPointNode<_PhyloNode>? best;
            var bestDist = 16.0;

            for (final node in layout.root.descendants()) {
              final r = _showBranchLength
                  ? (layout.branchRadii[node] ?? node.y)
                  : node.y;
              final d = (_phyloPolar(node.x, r) - p).distance;
              if (d < bestDist) {
                bestDist = d;
                best = node;
              }
            }

            // Label ring hit test for leaves.
            if (best == null && dist >= innerR * 0.45 && dist <= innerR + 126) {
              var bestDiff = 0.08;
              for (final leaf in layout.root.leaves()) {
                var diff = (leaf.x - angle).abs();
                if (diff > math.pi) diff = 2 * math.pi - diff;
                if (diff < bestDiff) {
                  bestDiff = diff;
                  best = leaf;
                }
              }
            }

            if (best != null) {
              final dom = layout.domains[best]?.label ?? 'Root';
              final cumLen = layout.cumulativeLengths[best] ?? 0;
              final lineage = best
                  .ancestors()
                  .reversed
                  .map((n) => n.data.name)
                  .join(' › ');
              _hoveredSummary.value = best.data.name;
              _hoveredDetail.value =
                  '$dom · branch Σ=${cumLen.toStringAsFixed(2)} · $lineage';
              _hoveredKey.value = _phyloKey(best);
            } else {
              _hoveredKey.value = null;
              _hoveredSummary.value = null;
              _hoveredDetail.value = null;
            }
          }

          return MouseRegion(
            onHover: (e) => hitTest(e.localPosition),
            onExit: (_) {
              _hoveredKey.value = null;
              _hoveredSummary.value = null;
              _hoveredDetail.value = null;
            },
            child: GestureDetector(
              onTapDown: (d) => hitTest(d.localPosition),
              child: CustomPaint(
                size: size,
                painter: _TreeOfLifePainter(
                  layout: layout,
                  showBranchLength: _showBranchLength,
                  selectedDomain: _selectedDomain,
                  hoveredKey: _hoveredKey,
                  colorScheme: scheme,
                ),
              ),
            ),
          );
        },
      ),
      notes:
          'Built with flutter_d3_hierarchy_port (hierarchy, cluster) using '
          'stepped polar arcs and evolutionary branch-length scaling modeled '
          'after @d3/tree-of-life.',
    );
  }
}

class _TreeOfLifePainter({
  required final _PhyloLayout layout,
  required final bool showBranchLength,
  required final _LifeDomain? selectedDomain,
  required final ValueNotifier<String?> hoveredKey,
  required final ColorScheme colorScheme,
}) extends CustomPainter {
  this : super(repaint: hoveredKey);

  @override
  void paint(Canvas canvas, Size size) {
    final hovered = hoveredKey.value;
    final ancestorKeys = <String>{};
    if (hovered != null) {
      for (final node in layout.root.descendants()) {
        if (_phyloKey(node) == hovered) {
          for (final anc in node.ancestors()) {
            ancestorKeys.add(_phyloKey(anc));
          }
          break;
        }
      }
    }

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..drawCircle(
        Offset.zero,
        layout.outerRadius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7
          ..color = colorScheme.outlineVariant.withValues(alpha: 0.35),
      );

    final extPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    // Draw dashed radial extension lines from tip to outer label ring when
    // showing branch lengths.
    if (showBranchLength) {
      for (final leaf in layout.root.leaves()) {
        final dom = layout.domains[leaf];
        final inFilter = selectedDomain == null || selectedDomain == dom;
        final isAnc = ancestorKeys.contains(_phyloKey(leaf));
        final rTip = layout.branchRadii[leaf] ?? leaf.y;
        final rOuter = layout.outerRadius;
        if (rOuter - rTip <= 2) continue;

        extPaint.color = isAnc
            ? _domainColor(dom, colorScheme).withValues(alpha: 0.75)
            : colorScheme.outlineVariant.withValues(
                alpha: inFilter ? 0.42 : 0.12,
              );
        final a = leaf.x - math.pi / 2;
        final cosA = math.cos(a);
        final sinA = math.sin(a);
        const dash = 3.0;
        const gap = 3.0;
        var cur = rTip + 2;
        while (cur < rOuter) {
          final next = math.min(rOuter, cur + dash);
          canvas.drawLine(
            Offset(cur * cosA, cur * sinA),
            Offset(next * cosA, next * sinA),
            extPaint,
          );
          cur += dash + gap;
        }
      }
    }

    // Draw stepped polar phylogenetic branches.
    final linkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final link in layout.root.links()) {
      final dom = layout.domains[link.target];
      final color = _domainColor(dom, colorScheme);
      final targetKey = _phyloKey(link.target);
      final isHighlighted = hovered != null && ancestorKeys.contains(targetKey);
      final inFilter = selectedDomain == null || selectedDomain == dom;

      final r0 = showBranchLength
          ? (layout.branchRadii[link.source] ?? link.source.y)
          : link.source.y;
      final r1 = showBranchLength
          ? (layout.branchRadii[link.target] ?? link.target.y)
          : link.target.y;

      final alpha = isHighlighted
          ? 1.0
          : hovered != null
          ? 0.20
          : inFilter
          ? 0.85
          : 0.16;

      linkPaint
        ..color = color.withValues(alpha: alpha)
        ..strokeWidth = isHighlighted ? 2.6 : 1.35;

      canvas.drawPath(
        _buildSteppedPolarArc(link.source.x, r0, link.target.x, r1),
        linkPaint,
      );
    }

    // Draw species tip dots and radially aligned labels.
    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (final leaf in layout.root.leaves()) {
      final dom = layout.domains[leaf];
      final color = _domainColor(dom, colorScheme);
      final key = _phyloKey(leaf);
      final isHovered = hovered == key;
      final isAnc = ancestorKeys.contains(key);
      final inFilter = selectedDomain == null || selectedDomain == dom;
      final rTip = showBranchLength
          ? (layout.branchRadii[leaf] ?? leaf.y)
          : leaf.y;

      dotPaint.color = isHovered || isAnc
          ? color
          : color.withValues(
              alpha: hovered != null
                  ? 0.25
                  : inFilter
                  ? 0.90
                  : 0.20,
            );
      canvas.drawCircle(
        _phyloPolar(leaf.x, rTip),
        isHovered ? 4.4 : 2.5,
        dotPaint,
      );

      final flip = leaf.x >= math.pi;
      final tp = TextPainter(
        text: TextSpan(
          text: leaf.data.name,
          style: TextStyle(
            color: isHovered || isAnc
                ? color
                : hovered != null
                ? colorScheme.onSurfaceVariant.withValues(alpha: 0.26)
                : inFilter
                ? colorScheme.onSurface.withValues(alpha: 0.88)
                : colorScheme.onSurfaceVariant.withValues(alpha: 0.22),
            fontSize: isHovered ? 10.6 : 9.4,
            fontStyle: FontStyle.italic,
            fontWeight: isHovered || isAnc ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();

      canvas
        ..save()
        ..rotate(leaf.x - math.pi / 2)
        ..translate(layout.outerRadius + 6, 0);
      if (flip) {
        canvas
          ..rotate(math.pi)
          ..translate(-tp.width, -tp.height / 2);
      } else {
        canvas.translate(0, -tp.height / 2);
      }
      tp.paint(canvas, Offset.zero);
      canvas.restore();
    }

    // Center LUCA marker.
    canvas
      ..drawCircle(Offset.zero, 4, Paint()..color = colorScheme.onSurface)
      ..drawCircle(
        Offset.zero,
        4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = colorScheme.surfaceContainerLowest,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _TreeOfLifePainter oldDelegate) =>
      layout != oldDelegate.layout ||
      showBranchLength != oldDelegate.showBranchLength ||
      selectedDomain != oldDelegate.selectedDomain ||
      colorScheme != oldDelegate.colorScheme;
}
