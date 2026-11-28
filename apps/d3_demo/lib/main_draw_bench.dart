// Original code, not ported from D3: a web bench of draw forms.

// A bench writes each form plainly, one loop per form.
// ignore_for_file: prefer_foreach, cascade_invocations

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Draws `n` shapes in one draw form (`?mode=...&n=...`) and moves them by one
/// pixel on each frame, so the web engine renders the picture on each frame.
/// A trace of the render worker gives the cost of the form.
void main() {
  final q = Uri.base.queryParameters;
  runApp(
    _Bench(mode: q['mode'] ?? 'none', n: int.tryParse(q['n'] ?? '') ?? 2000),
  );
}

class const _Bench({required final String mode, required final int n})
    extends StatefulWidget {
  @override
  State<_Bench> createState() => _BenchState();
}

class _BenchState() extends State<_Bench> with SingleTickerProviderStateMixin {
  final String _frac = Uri.base.queryParameters['frac'] ?? '0';

  // frac=0: two whole-pixel positions; frac=1: 40 positions at fractional
  // device pixels; frac=2: 40 positions one device pixel apart, all with the
  // same fraction 0.37.
  double _offset(double dpr) {
    final v = _ticker.value;
    return switch (_frac) {
      '1' => 0.37 + (v * 120 % 40) / dpr,
      '2' => 0.37 + (v * 120).floorToDouble() % 40 / dpr,
      // 120 whole-pixel positions over 600 device pixels: the shapes cross
      // the bottom edge of the screen.
      '3' => 0.37 + ((v * 120).floorToDouble() % 120) * 5 / dpr,
      // 120 whole-pixel positions over 2400 device pixels: the shapes go
      // almost fully out of the screen.
      '4' => 0.37 + ((v * 120).floorToDouble() % 120) * 20 / dpr,
      _ => (v * 60).floorToDouble() % 2,
    };
  }

  late final AnimationController _ticker = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..repeat();

  @override
  void dispose() {
    _list.dispose();
    _ticker.dispose();
    super.dispose();
  }

  late final ScrollController _list = ScrollController();

  @override
  Widget build(BuildContext context) {
    if (Uri.base.queryParameters['host'] == 'list') return _buildList(context);
    return _buildTransform(context);
  }

  // host=list: the shapes in a ListView, scrolled on each frame by
  // ScrollController.jumpTo to the same positions as the Transform host.
  Widget _buildList(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: AnimatedBuilder(
        animation: _ticker,
        builder: (context, child) {
          final target = 200 + _offset(dpr);
          if (_list.hasClients && _list.position.pixels != target) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_list.hasClients) _list.jumpTo(target);
            });
          }
          return child!;
        },
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: ListView(
            controller: _list,
            children: [
              const SizedBox(height: 200),
              SizedBox(
                height: MediaQuery.sizeOf(context).height,
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _FormPainter(widget.mode, widget.n),
                  ),
                ),
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransform(BuildContext context) => ColoredBox(
    color: const Color(0xFFFFFFFF),
    child: AnimatedBuilder(
      animation: _ticker,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, _offset(MediaQuery.devicePixelRatioOf(context))),
        child: child,
      ),
      child: RepaintBoundary(
        child: switch (Uri.base.queryParameters['clip']) {
          // The clip of Card.outlined with Clip.antiAlias.
          'rrect' => ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CustomPaint(
              size: Size.infinite,
              painter: _FormPainter(widget.mode, widget.n),
            ),
          ),
          'rect' => ClipRect(
            child: CustomPaint(
              size: Size.infinite,
              painter: _FormPainter(widget.mode, widget.n),
            ),
          ),
          _ => CustomPaint(
            size: Size.infinite,
            painter: _FormPainter(widget.mode, widget.n),
          ),
        },
      ),
    ),
  );
}

const _colors = [
  Color(0xFF4E79A7),
  Color(0xFFF28E2B),
  Color(0xFFE15759),
  Color(0xFF76B7B2),
  Color(0xFF59A14F),
  Color(0xFFEDC948),
  Color(0xFFB07AA1),
  Color(0xFFFF9DA7),
];

class _FormPainter(final String mode, final int n) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(7);
    final mixed = mode.endsWith('Mixed');
    final m = mixed ? mode.substring(0, mode.length - 5) : mode;
    final rects = List.generate(n, (i) {
      final w = 6 + rnd.nextDouble() * 30;
      final h = 6 + rnd.nextDouble() * 30;
      return Rect.fromLTWH(
        rnd.nextDouble() * (size.width - w),
        rnd.nextDouble() * (size.height - h),
        w,
        h,
      );
    });
    final centers = [for (final r in rects) r.center];
    Paint paintOf(int i, {bool aa = true, double? stroke}) {
      final p = Paint()
        ..isAntiAlias = aa
        ..color = mixed ? _colors[i % _colors.length] : _colors[0];
      if (stroke != null) {
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke;
      }
      return p;
    }

    switch (m) {
      case 'none':
        return;
      case 'rectFill':
        for (var i = 0; i < n; i++) {
          canvas.drawRect(rects[i], paintOf(i));
        }
      case 'rectFillNoAA':
        for (var i = 0; i < n; i++) {
          canvas.drawRect(rects[i], paintOf(i, aa: false));
        }
      case 'rectStroke':
        for (var i = 0; i < n; i++) {
          canvas.drawRect(rects[i], paintOf(i, stroke: 0.6));
        }
      case 'rectStrokeNoAA':
        for (var i = 0; i < n; i++) {
          canvas.drawRect(rects[i], paintOf(i, aa: false, stroke: 0.6));
        }
      case 'rectHairline':
        for (var i = 0; i < n; i++) {
          canvas.drawRect(rects[i], paintOf(i, stroke: 0));
        }
      case 'rectStroke1':
        for (var i = 0; i < n; i++) {
          canvas.drawRect(rects[i], paintOf(i, stroke: 1));
        }
      case 'rrectFill':
        for (var i = 0; i < n; i++) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(rects[i], const Radius.circular(3)),
            paintOf(i),
          );
        }
      case 'circle':
        for (var i = 0; i < n; i++) {
          canvas.drawCircle(centers[i], 2.2, paintOf(i));
        }
      case 'circleNoAA':
        for (var i = 0; i < n; i++) {
          canvas.drawCircle(centers[i], 2.2, paintOf(i, aa: false));
        }
      case 'circleStroke':
        for (var i = 0; i < n; i++) {
          canvas.drawCircle(centers[i], 2.2, paintOf(i, stroke: 1));
        }
      case 'pointsRound':
        final pts = Float32List(n * 2);
        for (var i = 0; i < n; i++) {
          pts[2 * i] = centers[i].dx;
          pts[2 * i + 1] = centers[i].dy;
        }
        canvas.drawRawPoints(
          ui.PointMode.points,
          pts,
          paintOf(0, stroke: 4.4)..strokeCap = StrokeCap.round,
        );
      case 'pointsSquare':
        final pts = Float32List(n * 2);
        for (var i = 0; i < n; i++) {
          pts[2 * i] = centers[i].dx;
          pts[2 * i + 1] = centers[i].dy;
        }
        canvas.drawRawPoints(ui.PointMode.points, pts, paintOf(0, stroke: 4.4));
      case 'lines':
        final pts = Float32List(n * 16);
        var k = 0;
        for (final r in rects) {
          for (final v in [
            r.left, r.top, r.right, r.top, //
            r.right, r.top, r.right, r.bottom,
            r.right, r.bottom, r.left, r.bottom,
            r.left, r.bottom, r.left, r.top,
          ]) {
            pts[k++] = v;
          }
        }
        canvas.drawRawPoints(ui.PointMode.lines, pts, paintOf(0, stroke: 0.6));
      case 'linesHairline':
        final pts = Float32List(n * 16);
        var k = 0;
        for (final r in rects) {
          for (final v in [
            r.left, r.top, r.right, r.top, //
            r.right, r.top, r.right, r.bottom,
            r.right, r.bottom, r.left, r.bottom,
            r.left, r.bottom, r.left, r.top,
          ]) {
            pts[k++] = v;
          }
        }
        canvas.drawRawPoints(ui.PointMode.lines, pts, paintOf(0, stroke: 0));
      case 'drawLine':
        for (var i = 0; i < n; i++) {
          canvas.drawLine(
            rects[i].topLeft,
            rects[i].bottomRight,
            paintOf(i, stroke: 0.6),
          );
        }
      case 'pathRectFill':
        final path = Path();
        for (final r in rects) {
          path.addRect(r);
        }
        canvas.drawPath(path, paintOf(0));
      case 'pathRectStroke':
        final path = Path();
        for (final r in rects) {
          path.addRect(r);
        }
        canvas.drawPath(path, paintOf(0, stroke: 0.6));
      case 'pathOval':
        final path = Path();
        for (final c in centers) {
          path.addOval(Rect.fromCircle(center: c, radius: 2.2));
        }
        canvas.drawPath(path, paintOf(0));
      case 'pathPolyFill':
        for (var i = 0; i < n; i++) {
          final r = rects[i];
          canvas.drawPath(
            Path()..addPolygon([r.topLeft, r.topRight, r.bottomCenter], true),
            paintOf(i),
          );
        }
      case 'verticesRect':
        final pos = Float32List(n * 12);
        final colors = Int32List(n * 6);
        var k = 0;
        for (var i = 0; i < n; i++) {
          final r = rects[i];
          for (final v in [
            r.left, r.top, r.right, r.top, r.right, r.bottom, //
            r.left, r.top, r.right, r.bottom, r.left, r.bottom,
          ]) {
            pos[k++] = v;
          }
          final c = (mixed ? _colors[i % _colors.length] : _colors[0])
              .toARGB32();
          colors.fillRange(i * 6, i * 6 + 6, c);
        }
        canvas.drawVertices(
          ui.Vertices.raw(VertexMode.triangles, pos, colors: colors),
          BlendMode.dst,
          Paint(),
        );
      case 'verticesCircle':
        const seg = 10;
        final pos = Float32List(n * seg * 6);
        var k = 0;
        for (final c in centers) {
          for (var s = 0; s < seg; s++) {
            final a0 = 2 * math.pi * s / seg;
            final a1 = 2 * math.pi * (s + 1) / seg;
            pos[k++] = c.dx;
            pos[k++] = c.dy;
            pos[k++] = c.dx + 2.2 * math.cos(a0);
            pos[k++] = c.dy + 2.2 * math.sin(a0);
            pos[k++] = c.dx + 2.2 * math.cos(a1);
            pos[k++] = c.dy + 2.2 * math.sin(a1);
          }
        }
        canvas.drawVertices(
          ui.Vertices.raw(VertexMode.triangles, pos),
          BlendMode.src,
          paintOf(0),
        );
      case 'pathBorderFill':
        // Each rect border as 4 thin filled rects of width 0.6, in one path.
        const w = 0.6;
        final path = Path();
        for (final r in rects) {
          path
            ..addRect(
              Rect.fromLTRB(
                r.left - w / 2,
                r.top - w / 2,
                r.right + w / 2,
                r.top + w / 2,
              ),
            )
            ..addRect(
              Rect.fromLTRB(
                r.left - w / 2,
                r.bottom - w / 2,
                r.right + w / 2,
                r.bottom + w / 2,
              ),
            )
            ..addRect(
              Rect.fromLTRB(
                r.left - w / 2,
                r.top + w / 2,
                r.left + w / 2,
                r.bottom - w / 2,
              ),
            )
            ..addRect(
              Rect.fromLTRB(
                r.right - w / 2,
                r.top + w / 2,
                r.right + w / 2,
                r.bottom - w / 2,
              ),
            );
        }
        canvas.drawPath(path, paintOf(0));
      case 'pathBorderFillMixed8':
        const w = 0.6;
        final paths = List.generate(8, (_) => Path());
        for (var i = 0; i < n; i++) {
          final r = rects[i];
          paths[i % 8]
            ..addRect(
              Rect.fromLTRB(
                r.left - w / 2,
                r.top - w / 2,
                r.right + w / 2,
                r.top + w / 2,
              ),
            )
            ..addRect(
              Rect.fromLTRB(
                r.left - w / 2,
                r.bottom - w / 2,
                r.right + w / 2,
                r.bottom + w / 2,
              ),
            )
            ..addRect(
              Rect.fromLTRB(
                r.left - w / 2,
                r.top + w / 2,
                r.left + w / 2,
                r.bottom - w / 2,
              ),
            )
            ..addRect(
              Rect.fromLTRB(
                r.right - w / 2,
                r.top + w / 2,
                r.right + w / 2,
                r.bottom - w / 2,
              ),
            );
        }
        for (var c = 0; c < 8; c++) {
          canvas.drawPath(paths[c], Paint()..color = _colors[c]);
        }
      case 'pathLineQuads':
        // Each line as a thin filled quad of width 0.6, in one path.
        final path = Path();
        for (final r in rects) {
          final a = r.topLeft;
          final b = r.bottomRight;
          final d = b - a;
          final len = d.distance;
          final nx = -d.dy / len * 0.3;
          final ny = d.dx / len * 0.3;
          path.addPolygon([
            Offset(a.dx + nx, a.dy + ny),
            Offset(b.dx + nx, b.dy + ny),
            Offset(b.dx - nx, b.dy - ny),
            Offset(a.dx - nx, a.dy - ny),
          ], true);
        }
        canvas.drawPath(path, paintOf(0));
      case 'pathPolyMerged':
        final path = Path();
        for (final r in rects) {
          path.addPolygon([r.topLeft, r.topRight, r.bottomCenter], true);
        }
        canvas.drawPath(path, paintOf(0));
      case 'pathRectFillMixed8':
        final paths = List.generate(8, (_) => Path());
        for (var i = 0; i < n; i++) {
          paths[i % 8].addRect(rects[i]);
        }
        for (var c = 0; c < 8; c++) {
          canvas.drawPath(paths[c], Paint()..color = _colors[c]);
        }
      case 'pathOvalMixed8':
        final paths = List.generate(8, (_) => Path());
        for (var i = 0; i < n; i++) {
          paths[i % 8].addOval(
            Rect.fromCircle(center: centers[i], radius: 2.2),
          );
        }
        for (var c = 0; c < 8; c++) {
          canvas.drawPath(paths[c], Paint()..color = _colors[c]);
        }
      case 'pathOvalStroke':
        final path = Path();
        for (final c in centers) {
          path.addOval(Rect.fromCircle(center: c, radius: 2.2));
        }
        canvas.drawPath(path, paintOf(0, stroke: 1));
      case 'pathSplit8' || 'pathSplit16' || 'pathSplit32' || 'pathSplit64':
        // k paths over the whole screen, one color each: k large masks.
        final k = int.parse(m.substring(9));
        final paths = List.generate(k, (_) => Path());
        for (var i = 0; i < n; i++) {
          paths[i % k].addRect(rects[i]);
        }
        for (var c = 0; c < k; c++) {
          canvas.drawPath(paths[c], Paint()..color = _colors[c % 8]);
        }
      case 'thinRect':
        // 2000 thin filled rects, 0.6 wide: grid lines as fills.
        for (var i = 0; i < n; i++) {
          final r = rects[i];
          canvas.drawRect(
            Rect.fromLTWH(r.left, r.top, r.width, 0.6),
            paintOf(i),
          );
        }
      case 'thinRectNoAA':
        for (var i = 0; i < n; i++) {
          final r = rects[i];
          canvas.drawRect(
            Rect.fromLTWH(r.left, r.top, r.width, 0.6),
            paintOf(i, aa: false),
          );
        }
      case 'smallRect':
        for (var i = 0; i < n; i++) {
          canvas.drawRect(
            Rect.fromCenter(center: centers[i], width: 4, height: 4),
            paintOf(i),
          );
        }
      case 'pathRectFillTranslucent':
        final path = Path();
        for (final r in rects) {
          path.addRect(r);
        }
        canvas.drawPath(path, Paint()..color = const Color(0x554E79A7));
      case 'pathPerShapeRect':
        for (var i = 0; i < n; i++) {
          canvas.drawPath(Path()..addRect(rects[i]), paintOf(i));
        }
      case 'text':
        for (var i = 0; i < n ~/ 10; i++) {
          final tp = TextPainter(
            text: TextSpan(
              text: '$i',
              style: const TextStyle(fontSize: 10, color: Color(0xFF333333)),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(canvas, centers[i]);
        }
    }
  }

  @override
  bool shouldRepaint(_FormPainter old) => old.mode != mode || old.n != n;
}
