// Original code, not ported from D3: Centerline labeling (@veltman/centerline-labeling).

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:flutter_d3_delaunay_port/flutter_d3_delaunay_port.dart';
import 'package:flutter_d3_polygon_port/flutter_d3_polygon_port.dart';
import 'package:material_ui/material_ui.dart';

enum _RegionShape(final String label, final String text) {
  california('California', 'CALIFORNIA'),
  italy('Italy', 'ITALY'),
  crescent('Crescent Island', 'CRESCENT ATOLL'),
  riverBend('River Bend', 'MEANDER VALLEY'),
}

/// Normalized `[0, 1] × [0, 1]` closed polygon outlines for each shape.
List<PolygonPoint> _shapeOutline(_RegionShape shape) => switch (shape) {
  _RegionShape.california => const [
    (0.24, 0.08),
    (0.44, 0.08),
    (0.43, 0.27),
    (0.62, 0.52),
    (0.76, 0.69),
    (0.81, 0.77),
    (0.78, 0.90),
    (0.61, 0.92),
    (0.56, 0.85),
    (0.48, 0.80),
    (0.41, 0.72),
    (0.37, 0.63),
    (0.30, 0.54),
    (0.27, 0.44),
    (0.23, 0.34),
    (0.20, 0.22),
    (0.24, 0.08),
  ],
  _RegionShape.italy => const [
    (0.22, 0.10),
    (0.36, 0.12),
    (0.43, 0.22),
    (0.50, 0.33),
    (0.59, 0.45),
    (0.71, 0.57),
    (0.83, 0.68),
    (0.88, 0.75),
    (0.80, 0.79),
    (0.71, 0.73),
    (0.68, 0.80),
    (0.62, 0.91),
    (0.53, 0.92),
    (0.55, 0.80),
    (0.59, 0.68),
    (0.50, 0.55),
    (0.40, 0.43),
    (0.31, 0.31),
    (0.22, 0.20),
    (0.22, 0.10),
  ],
  _RegionShape.crescent => [
    // Outer arc from -130° to +130°, inner arc back.
    for (var i = 0; i <= 18; i++)
      (
        0.52 + 0.40 * math.cos((-125 + i * (250 / 18)) * math.pi / 180),
        0.50 + 0.40 * math.sin((-125 + i * (250 / 18)) * math.pi / 180),
      ),
    for (var i = 18; i >= 0; i--)
      (
        0.58 + 0.24 * math.cos((-115 + i * (230 / 18)) * math.pi / 180),
        0.50 + 0.24 * math.sin((-115 + i * (230 / 18)) * math.pi / 180),
      ),
  ],
  _RegionShape.riverBend => const [
    (0.08, 0.64),
    (0.16, 0.46),
    (0.28, 0.30),
    (0.42, 0.22),
    (0.56, 0.26),
    (0.66, 0.42),
    (0.76, 0.54),
    (0.86, 0.52),
    (0.93, 0.40),
    (0.94, 0.56),
    (0.86, 0.70),
    (0.72, 0.74),
    (0.58, 0.62),
    (0.48, 0.46),
    (0.38, 0.44),
    (0.28, 0.56),
    (0.18, 0.74),
    (0.09, 0.78),
    (0.08, 0.64),
  ],
};

/// Uniformly resamples a closed polygon perimeter so its Voronoi dual closely
/// approximates the medial-axis skeleton.
List<PolygonPoint> _resamplePolygon(List<PolygonPoint> poly, double spacing) {
  final out = <PolygonPoint>[];
  for (var i = 0; i < poly.length; i++) {
    final a = poly[i];
    final b = poly[(i + 1) % poly.length];
    final dx = b.$1 - a.$1;
    final dy = b.$2 - a.$2;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len < 1e-6) continue;
    final steps = math.max(1, (len / spacing).ceil());
    for (var s = 0; s < steps; s++) {
      final t = s / steps;
      out.add((a.$1 + dx * t, a.$2 + dy * t));
    }
  }
  return out;
}

final class const _SkeletonResult({
  required final List<PolygonPoint> boundarySamples,
  required final List<(PolygonPoint, PolygonPoint)> skeletonEdges,
  required final List<PolygonPoint> centerline,
});

/// Computes the interior Voronoi medial axis and extracts the longest smoothed
/// path inside [polygon] (Noah Veltman's centerline labeling algorithm).
_SkeletonResult _computeCenterline(
  List<PolygonPoint> polygon,
  Size bounds,
  int smoothingPasses,
) {
  final spacing = math.max<double>(
    10,
    math.min(bounds.width, bounds.height) / 36,
  );
  final samples = _resamplePolygon(polygon, spacing);
  final delaunay = Delaunay.from(samples);
  final voronoi = delaunay.voronoi((0, 0, bounds.width, bounds.height));

  // Map rounded vertex coordinates to node indices to build the skeleton graph.
  final nodeCoords = <PolygonPoint>[];
  final nodeIndex = <int, int>{};
  int getNode(double x, double y) {
    final key = (x * 4).round() * 1000003 + (y * 4).round();
    final existing = nodeIndex[key];
    if (existing != null) return existing;
    final id = nodeCoords.length;
    nodeCoords.add((x, y));
    nodeIndex[key] = id;
    return id;
  }

  final adj = <int, List<(int, double)>>{};
  final edges = <(PolygonPoint, PolygonPoint)>[];
  final seenEdges = <int>{};

  final cc = voronoi.circumcenters;
  final halfedges = delaunay.halfedges;
  for (var e = 0; e < halfedges.length; e++) {
    final opp = halfedges[e];
    if (opp < e) continue; // visit each interior Voronoi edge once
    final t0 = (e ~/ 3) << 1;
    final t1 = (opp ~/ 3) << 1;
    final x0 = cc[t0];
    final y0 = cc[t0 | 1];
    final x1 = cc[t1];
    final y1 = cc[t1 | 1];
    if (x0.isNaN || y0.isNaN || x1.isNaN || y1.isNaN) continue;

    final p0 = (x0, y0);
    final p1 = (x1, y1);
    final mid = ((x0 + x1) * 0.5, (y0 + y1) * 0.5);
    if (!polygonContains(polygon, p0) ||
        !polygonContains(polygon, p1) ||
        !polygonContains(polygon, mid)) {
      continue;
    }

    final u = getNode(x0, y0);
    final v = getNode(x1, y1);
    if (u == v) continue;
    final edgeKey = u < v ? (u * 100003 + v) : (v * 100003 + u);
    if (!seenEdges.add(edgeKey)) continue;

    final dx = x1 - x0;
    final dy = y1 - y0;
    final len = math.sqrt(dx * dx + dy * dy);
    (adj[u] ??= []).add((v, len));
    (adj[v] ??= []).add((u, len));
    edges.add((p0, p1));
  }

  if (nodeCoords.isEmpty) {
    return _SkeletonResult(
      boundarySamples: samples,
      skeletonEdges: const [],
      centerline: const [],
    );
  }

  // Two-pass BFS/Dijkstra over the skeleton graph to approximate tree diameter
  // (the longest interior centerline path).
  (int, List<int>, List<double>) farthestFrom(int start) {
    final dist = List<double>.filled(nodeCoords.length, -1);
    final parent = List<int>.filled(nodeCoords.length, -1);
    final queue = <int>[start];
    dist[start] = 0;
    var bestNode = start;
    var bestDist = 0.0;
    var head = 0;
    while (head < queue.length) {
      final cur = queue[head++];
      final d = dist[cur];
      if (d > bestDist) {
        bestDist = d;
        bestNode = cur;
      }
      for (final (next, w) in adj[cur] ?? const <(int, double)>[]) {
        if (dist[next] < 0) {
          dist[next] = d + w;
          parent[next] = cur;
          queue.add(next);
        }
      }
    }
    return (bestNode, parent, dist);
  }

  // Pick a starting node from the largest connected component.
  final visited = List<bool>.filled(nodeCoords.length, false);
  var bestStart = 0;
  var bestCompSize = 0;
  for (var i = 0; i < nodeCoords.length; i++) {
    if (visited[i] || (adj[i]?.isEmpty ?? true)) continue;
    final q = <int>[i];
    visited[i] = true;
    for (var h = 0; h < q.length; h++) {
      for (final (n, _) in adj[q[h]] ?? const <(int, double)>[]) {
        if (!visited[n]) {
          visited[n] = true;
          q.add(n);
        }
      }
    }
    if (q.length > bestCompSize) {
      bestCompSize = q.length;
      bestStart = i;
    }
  }

  final (endA, _, _) = farthestFrom(bestStart);
  final (endB, parents, _) = farthestFrom(endA);

  final path = <PolygonPoint>[];
  var cur = endB;
  while (cur != -1) {
    path.add(nodeCoords[cur]);
    cur = parents[cur];
  }

  // Orient left-to-right (or top-to-bottom if nearly vertical) so text reads
  // naturally right-side up.
  if (path.length >= 2) {
    final first = path.first;
    final last = path.last;
    if (first.$1 > last.$1) {
      final rev = path.reversed.toList();
      path
        ..clear()
        ..addAll(rev);
    }
  }

  // Trim 10% from both tips so labels stay inside the wide body of the shape.
  var trimmed = path;
  if (path.length > 10) {
    final cut = math.max(1, (path.length * 0.1).floor());
    trimmed = path.sublist(cut, path.length - cut);
  }

  // Chaikin corner-cutting smoothing.
  var smooth = trimmed;
  for (var p = 0; p < smoothingPasses; p++) {
    if (smooth.length < 3) break;
    final next = <PolygonPoint>[smooth.first];
    for (var i = 0; i < smooth.length - 1; i++) {
      final a = smooth[i];
      final b = smooth[i + 1];
      next
        ..add((a.$1 * 0.75 + b.$1 * 0.25, a.$2 * 0.75 + b.$2 * 0.25))
        ..add((a.$1 * 0.25 + b.$1 * 0.75, a.$2 * 0.25 + b.$2 * 0.75));
    }
    next.add(smooth.last);
    smooth = next;
  }

  return _SkeletonResult(
    boundarySamples: samples,
    skeletonEdges: edges,
    centerline: smooth,
  );
}

/// Live miniature thumbnail for the Centerline labeling gallery card.
class const CenterlineLabelingThumbnail({super.key}) extends StatelessWidget {
  /// Creates a [CenterlineLabelingThumbnail].
  this;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _CenterlineLabelingPainter(
        shape: _RegionShape.california,
        showSkeleton: true,
        showSamples: false,
        smoothing: 3,
        colorScheme: scheme,
        compact: true,
      ),
    );
  }
}

/// Interactive Centerline labeling algorithm essay
/// (`@veltman/centerline-labeling`).
class const CenterlineLabelingPage({
  /// Catalog entry metadata.
  required final GalleryChartEntry entry,
  super.key,
}) extends StatefulWidget {
  /// Creates a [CenterlineLabelingPage].
  this;

  @override
  State<CenterlineLabelingPage> createState() => _CenterlineLabelingPageState();
}

class _CenterlineLabelingPageState() extends State<CenterlineLabelingPage> {
  _RegionShape _shape = _RegionShape.california;
  bool _showSkeleton = true;
  bool _showSamples = false;
  int _smoothing = 3;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GalleryChartScaffold(
      entry: widget.entry,
      controls: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Shape',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          for (final s in _RegionShape.values)
            ChoiceChip(
              label: Text(s.label),
              selected: _shape == s,
              onSelected: (_) => setState(() => _shape = s),
            ),
          FilterChip(
            label: const Text('Voronoi skeleton'),
            selected: _showSkeleton,
            onSelected: (v) => setState(() => _showSkeleton = v),
          ),
          FilterChip(
            label: const Text('Boundary samples'),
            selected: _showSamples,
            onSelected: (v) => setState(() => _showSamples = v),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Smooth',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(
                width: 96,
                child: Slider(
                  value: _smoothing.toDouble(),
                  max: 5,
                  divisions: 5,
                  onChanged: (v) => setState(() => _smoothing = v.round()),
                ),
              ),
              Text(
                '$_smoothing',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(fontFamily: 'monospace'),
              ),
            ],
          ),
        ],
      ),
      readout: Text(
        'Resamples perimeter → Delaunay/Voronoi medial axis → filters edges '
        'via polygonContains → extracts longest path → Chaikin smoothing → '
        'arc-length curved text along centerline.',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: scheme.onSurfaceVariant),
      ),
      chart: CustomPaint(
        painter: _CenterlineLabelingPainter(
          shape: _shape,
          showSkeleton: _showSkeleton,
          showSamples: _showSamples,
          smoothing: _smoothing,
          colorScheme: scheme,
          compact: false,
        ),
      ),
      notes:
          'Built with flutter_d3_delaunay_port (Delaunay.from, voronoi) and '
          'flutter_d3_polygon_port (polygonContains) plus arc-length text '
          'layout on Flutter Canvas.',
    );
  }
}

class _CenterlineLabelingPainter({
  required final _RegionShape shape,
  required final bool showSkeleton,
  required final bool showSamples,
  required final int smoothing,
  required final ColorScheme colorScheme,
  required final bool compact,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pad = compact ? 10.0 : 28.0;
    final boxSide = math.max<double>(
      20,
      math.min(size.width - pad * 2, size.height - pad * 2),
    );
    final ox = (size.width - boxSide) / 2;
    final oy = (size.height - boxSide) / 2;

    final raw = _shapeOutline(shape);
    final polygon = [
      for (final (ux, uy) in raw) (ox + ux * boxSide, oy + uy * boxSide),
    ];

    final polyPath = Path();
    for (var i = 0; i < polygon.length; i++) {
      final (px, py) = polygon[i];
      if (i == 0) {
        polyPath.moveTo(px, py);
      } else {
        polyPath.lineTo(px, py);
      }
    }
    polyPath.close();

    final dark = colorScheme.brightness == Brightness.dark;
    canvas
      ..drawPath(
        polyPath,
        Paint()
          ..color = dark
              ? colorScheme.primaryContainer.withValues(alpha: 0.35)
              : colorScheme.primaryContainer.withValues(alpha: 0.55),
      )
      ..drawPath(
        polyPath,
        Paint()
          ..color = colorScheme.primary.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = compact ? 1.2 : 2.0
          ..strokeJoin = StrokeJoin.round,
      );

    final result = _computeCenterline(polygon, size, smoothing);

    if (showSkeleton) {
      final skelPaint = Paint()
        ..color = colorScheme.tertiary.withValues(alpha: compact ? 0.35 : 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 0.7 : 1.0;
      for (final (a, b) in result.skeletonEdges) {
        canvas.drawLine(Offset(a.$1, a.$2), Offset(b.$1, b.$2), skelPaint);
      }
    }

    if (showSamples && !compact) {
      final dotPaint = Paint()
        ..color = colorScheme.secondary.withValues(alpha: 0.75);
      for (final (sx, sy) in result.boundarySamples) {
        canvas.drawCircle(Offset(sx, sy), 2.1, dotPaint);
      }
    }

    final linePts = result.centerline;
    if (linePts.length < 2) return;

    final centerPath = Path()..moveTo(linePts.first.$1, linePts.first.$2);
    for (var i = 1; i < linePts.length; i++) {
      centerPath.lineTo(linePts[i].$1, linePts[i].$2);
    }
    canvas.drawPath(
      centerPath,
      Paint()
        ..color = colorScheme.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 1.6 : (showSkeleton ? 1.8 : 1.1)
        ..strokeCap = StrokeCap.round,
    );

    if (!compact) {
      _paintCurvedText(
        canvas: canvas,
        text: shape.text,
        curve: linePts,
        style: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 15,
          fontWeight: FontWeight.w800,
          letterSpacing: 3.5,
        ),
        haloColor: colorScheme.surfaceContainerLowest.withValues(alpha: 0.7),
      );
    }
  }

  void _paintCurvedText({
    required Canvas canvas,
    required String text,
    required List<PolygonPoint> curve,
    required TextStyle style,
    required Color haloColor,
  }) {
    // Cumulative arc length along the centerline polyline.
    final cumLen = List<double>.filled(curve.length, 0);
    for (var i = 1; i < curve.length; i++) {
      final dx = curve[i].$1 - curve[i - 1].$1;
      final dy = curve[i].$2 - curve[i - 1].$2;
      cumLen[i] = cumLen[i - 1] + math.sqrt(dx * dx + dy * dy);
    }
    final totalLen = cumLen.last;
    if (totalLen < 20) return;

    // Measure individual glyphs.
    final glyphs = <TextPainter>[];
    var textWidth = 0.0;
    const extraTrack = 3.0;
    for (var i = 0; i < text.length; i++) {
      final tp = TextPainter(
        text: TextSpan(text: text[i], style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      glyphs.add(tp);
      textWidth += tp.width + extraTrack;
    }

    (double, double, double) sampleAt(double s) {
      final clamped = s.clamp(0.0, totalLen);
      var lo = 0;
      var hi = cumLen.length - 1;
      while (lo + 1 < hi) {
        final mid = (lo + hi) >> 1;
        if (cumLen[mid] <= clamped) {
          lo = mid;
        } else {
          hi = mid;
        }
      }
      final segLen = math.max<double>(1e-6, cumLen[hi] - cumLen[lo]);
      final t = (clamped - cumLen[lo]) / segLen;
      final a = curve[lo];
      final b = curve[hi];
      final px = a.$1 + (b.$1 - a.$1) * t;
      final py = a.$2 + (b.$2 - a.$2) * t;
      final angle = math.atan2(b.$2 - a.$2, b.$1 - a.$1);
      return (px, py, angle);
    }

    // Center the label along the centerline arc.
    final scaleTrack = textWidth > totalLen * 0.85
        ? (totalLen * 0.85) / textWidth
        : 1.0;
    var cursor = (totalLen - textWidth * scaleTrack) * 0.5;

    for (final tp in glyphs) {
      final step = (tp.width + extraTrack) * scaleTrack;
      final (px, py, angle) = sampleAt(cursor + step * 0.5);
      canvas
        ..save()
        ..translate(px, py)
        ..rotate(angle)
        ..drawCircle(Offset.zero, tp.height * 0.45, Paint()..color = haloColor);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
      cursor += step;
    }
  }

  @override
  bool shouldRepaint(covariant _CenterlineLabelingPainter oldDelegate) =>
      shape != oldDelegate.shape ||
      showSkeleton != oldDelegate.showSkeleton ||
      showSamples != oldDelegate.showSamples ||
      smoothing != oldDelegate.smoothing ||
      colorScheme != oldDelegate.colorScheme;
}
