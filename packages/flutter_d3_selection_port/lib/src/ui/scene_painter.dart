// Original code, not ported from d3-selection: Flutter Canvas scene painter.

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';

/// Parsed CSS color table for common named colors (zero-`RegExp` lookup).
const Map<String, Color> _namedColors = <String, Color>{
  'black': Color(0xFF000000),
  'white': Color(0xFFFFFFFF),
  'red': Color(0xFFFF0000),
  'green': Color(0xFF008000),
  'blue': Color(0xFF0000FF),
  'yellow': Color(0xFFFFFF00),
  'cyan': Color(0xFF00FFFF),
  'magenta': Color(0xFFFF00FF),
  'orange': Color(0xFFFFA500),
  'purple': Color(0xFF800080),
  'pink': Color(0xFFFFC0CB),
  'brown': Color(0xFFA52A2A),
  'gray': Color(0xFF808080),
  'grey': Color(0xFF808080),
  'lightgray': Color(0xFFD3D3D3),
  'lightgrey': Color(0xFFD3D3D3),
  'darkgray': Color(0xFFA9A9A9),
  'darkgrey': Color(0xFFA9A9A9),
  'silver': Color(0xFFC0C0C0),
  'navy': Color(0xFF000080),
  'teal': Color(0xFF008080),
  'indigo': Color(0xFF4B0082),
  'gold': Color(0xFFFFD700),
  'coral': Color(0xFFFF7F50),
  'tomato': Color(0xFFFF6347),
  'crimson': Color(0xFFDC143C),
  'steelblue': Color(0xFF4682B4),
  'dodgerblue': Color(0xFF1E90FF),
  'forestgreen': Color(0xFF228B22),
  'mediumseagreen': Color(0xFF3CB371),
  'slategray': Color(0xFF708090),
  'slategrey': Color(0xFF708090),
  'transparent': Color(0x00000000),
};

/// Parses a CSS color string (`#rgb`, `#rgba`, `#rrggbb`, `#rrggbbaa`,
/// `rgb(r,g,b)`, `rgba(r,g,b,a)`, or common named colors) without `RegExp`.
///
/// Returns `null` for `'none'`, empty strings, or unparseable values.
Color? parseD3CssColor(String? raw) {
  if (raw == null) return null;
  final s = raw.trim();
  if (s.isEmpty) return null;
  final lower = s.toLowerCase();
  if (lower == 'none') return null;

  final named = _namedColors[lower];
  if (named != null) return named;

  if (lower.codeUnitAt(0) == 0x23) {
    // '#'
    final hex = lower.substring(1);
    final len = hex.length;
    if (len == 3) {
      final r = _hexDigit(hex.codeUnitAt(0));
      final g = _hexDigit(hex.codeUnitAt(1));
      final b = _hexDigit(hex.codeUnitAt(2));
      if (r < 0 || g < 0 || b < 0) return null;
      return Color.fromARGB(255, (r << 4) | r, (g << 4) | g, (b << 4) | b);
    }
    if (len == 4) {
      final r = _hexDigit(hex.codeUnitAt(0));
      final g = _hexDigit(hex.codeUnitAt(1));
      final b = _hexDigit(hex.codeUnitAt(2));
      final a = _hexDigit(hex.codeUnitAt(3));
      if (r < 0 || g < 0 || b < 0 || a < 0) return null;
      return Color.fromARGB(
        (a << 4) | a,
        (r << 4) | r,
        (g << 4) | g,
        (b << 4) | b,
      );
    }
    if (len == 6) {
      final v = int.tryParse(hex, radix: 16);
      if (v == null) return null;
      return Color(0xFF000000 | v);
    }
    if (len == 8) {
      final v = int.tryParse(hex, radix: 16);
      if (v == null) return null;
      final r = (v >> 24) & 0xFF;
      final g = (v >> 16) & 0xFF;
      final b = (v >> 8) & 0xFF;
      final a = v & 0xFF;
      return Color.fromARGB(a, r, g, b);
    }
    return null;
  }

  if (lower.startsWith('rgb(') || lower.startsWith('rgba(')) {
    final open = lower.indexOf('(');
    final close = lower.lastIndexOf(')');
    if (open < 0 || close <= open) return null;
    final nums = _parseNumberList(lower, open + 1, close);
    if (nums.length < 3) return null;
    final r = nums[0].round().clamp(0, 255);
    final g = nums[1].round().clamp(0, 255);
    final b = nums[2].round().clamp(0, 255);
    final a = nums.length >= 4 ? (nums[3].clamp(0.0, 1.0) * 255).round() : 255;
    return Color.fromARGB(a, r, g, b);
  }

  return null;
}

@pragma('vm:prefer-inline')
int _hexDigit(int c) {
  if (c >= 0x30 && c <= 0x39) return c - 0x30;
  if (c >= 0x61 && c <= 0x66) return c - 0x61 + 10;
  if (c >= 0x41 && c <= 0x46) return c - 0x41 + 10;
  return -1;
}

/// A parsed 2D SVG transform (`translate`, `scale`, `rotate`).
final class const D3Transform({
  /// X translation in logical pixels.
  final double tx = 0,

  /// Y translation in logical pixels.
  final double ty = 0,

  /// X scale factor.
  final double sx = 1,

  /// Y scale factor.
  final double sy = 1,

  /// Rotation in degrees.
  final double rotateDeg = 0,

  /// Rotation pivot X.
  final double rotateCx = 0,

  /// Rotation pivot Y.
  final double rotateCy = 0,
}) {
  /// Creates an affine transform summary.
  this;

  /// Identity transform.
  static const D3Transform identity = D3Transform();

  /// Whether this transform is an exact identity no-op.
  bool get isIdentity =>
      tx == 0 && ty == 0 && sx == 1 && sy == 1 && rotateDeg == 0;

  /// Applies this transform onto [canvas].
  void applyToCanvas(Canvas canvas) {
    if (tx != 0 || ty != 0) canvas.translate(tx, ty);
    if (rotateDeg != 0) {
      if (rotateCx != 0 || rotateCy != 0) {
        canvas.translate(rotateCx, rotateCy);
      }
      canvas.rotate(rotateDeg * math.pi / 180.0);
      if (rotateCx != 0 || rotateCy != 0) {
        canvas.translate(-rotateCx, -rotateCy);
      }
    }
    if (sx != 1 || sy != 1) canvas.scale(sx, sy);
  }

  /// Transforms a parent-space [point] into local node coordinates.
  Offset invertPoint(Offset point) {
    var x = point.dx - tx;
    var y = point.dy - ty;
    if (rotateDeg != 0) {
      final rad = -rotateDeg * math.pi / 180.0;
      final cosA = math.cos(rad);
      final sinA = math.sin(rad);
      final dx = x - rotateCx;
      final dy = y - rotateCy;
      x = dx * cosA - dy * sinA + rotateCx;
      y = dx * sinA + dy * cosA + rotateCy;
    }
    if (sx != 1 && sx != 0) x /= sx;
    if (sy != 1 && sy != 0) y /= sy;
    return Offset(x, y);
  }
}

/// Parses an SVG `transform` attribute (`translate`, `scale`, `rotate`)
/// without `RegExp`.
D3Transform parseD3Transform(String? raw) {
  if (raw == null || raw.isEmpty) return D3Transform.identity;
  var tx = 0.0;
  var ty = 0.0;
  var sx = 1.0;
  var sy = 1.0;
  var rot = 0.0;
  var rcx = 0.0;
  var rcy = 0.0;

  final len = raw.length;
  var i = 0;
  while (i < len) {
    while (i < len && (raw.codeUnitAt(i) <= 32 || raw.codeUnitAt(i) == 0x2C)) {
      i++;
    }
    if (i >= len) break;
    final nameStart = i;
    while (i < len && raw.codeUnitAt(i) != 0x28) {
      i++;
    }
    if (i >= len) break;
    final name = raw.substring(nameStart, i).trim().toLowerCase();
    final argsStart = i + 1;
    final close = raw.indexOf(')', argsStart);
    if (close < 0) break;
    final nums = _parseNumberList(raw, argsStart, close);
    if (name == 'translate' && nums.isNotEmpty) {
      tx += nums[0];
      if (nums.length >= 2) ty += nums[1];
    } else if (name == 'scale' && nums.isNotEmpty) {
      sx *= nums[0];
      sy *= nums.length >= 2 ? nums[1] : nums[0];
    } else if (name == 'rotate' && nums.isNotEmpty) {
      rot += nums[0];
      if (nums.length >= 3) {
        rcx = nums[1];
        rcy = nums[2];
      }
    }
    i = close + 1;
  }

  return D3Transform(
    tx: tx,
    ty: ty,
    sx: sx,
    sy: sy,
    rotateDeg: rot,
    rotateCx: rcx,
    rotateCy: rcy,
  );
}

List<double> _parseNumberList(String s, int start, int end) {
  final out = <double>[];
  var i = start;
  while (i < end) {
    while (i < end) {
      final c = s.codeUnitAt(i);
      if (c > 32 && c != 0x2C) break;
      i++;
    }
    if (i >= end) break;
    final numStart = i;
    if (s.codeUnitAt(i) == 0x2D || s.codeUnitAt(i) == 0x2B) i++;
    var hasDot = false;
    var hasExp = false;
    while (i < end) {
      final c = s.codeUnitAt(i);
      if (c >= 0x30 && c <= 0x39) {
        i++;
      } else if (c == 0x2E && !hasDot && !hasExp) {
        hasDot = true;
        i++;
      } else if ((c == 0x65 || c == 0x45) && !hasExp) {
        hasExp = true;
        i++;
        if (i < end && (s.codeUnitAt(i) == 0x2D || s.codeUnitAt(i) == 0x2B)) {
          i++;
        }
      } else {
        break;
      }
    }
    if (i > numStart) {
      final v = double.tryParse(s.substring(numStart, i));
      if (v != null) out.add(v);
    } else {
      i++;
    }
  }
  return out;
}

/// Parses an SVG `d` path data string into a Flutter [ui.Path] without
/// `RegExp`.
ui.Path parseD3SvgPath(String d) {
  final path = ui.Path();
  final len = d.length;
  var i = 0;
  var cx = 0.0;
  var cy = 0.0;
  var sx = 0.0;
  var sy = 0.0;
  var lastCtrlX = 0.0;
  var lastCtrlY = 0.0;
  var lastCmd = 0;
  var cmd = 0;

  void skipSep() {
    while (i < len) {
      final c = d.codeUnitAt(i);
      if (c > 32 && c != 0x2C) break;
      i++;
    }
  }

  double? readNum() {
    skipSep();
    if (i >= len) return null;
    final start = i;
    final c0 = d.codeUnitAt(i);
    if (c0 == 0x2D || c0 == 0x2B) i++;
    var hasDot = false;
    var hasExp = false;
    while (i < len) {
      final c = d.codeUnitAt(i);
      if (c >= 0x30 && c <= 0x39) {
        i++;
      } else if (c == 0x2E && !hasDot && !hasExp) {
        hasDot = true;
        i++;
      } else if ((c == 0x65 || c == 0x45) && !hasExp) {
        hasExp = true;
        i++;
        if (i < len && (d.codeUnitAt(i) == 0x2D || d.codeUnitAt(i) == 0x2B)) {
          i++;
        }
      } else {
        break;
      }
    }
    if (i == start) return null;
    return double.tryParse(d.substring(start, i));
  }

  bool isLetter(int c) => (c >= 0x41 && c <= 0x5A) || (c >= 0x61 && c <= 0x7A);

  while (i < len) {
    skipSep();
    if (i >= len) break;
    final c = d.codeUnitAt(i);
    if (isLetter(c)) {
      cmd = c;
      i++;
    } else if (cmd == 0) {
      break;
    }

    switch (cmd) {
      case 0x4D: // 'M'
      case 0x6D: // 'm'
        final x = readNum();
        final y = readNum();
        if (x == null || y == null) break;
        if (cmd == 0x6D) {
          cx += x;
          cy += y;
        } else {
          cx = x;
          cy = y;
        }
        path.moveTo(cx, cy);
        sx = cx;
        sy = cy;
        lastCtrlX = cx;
        lastCtrlY = cy;
        lastCmd = cmd;
        cmd = cmd == 0x6D ? 0x6C : 0x4C; // subsequent pairs are L/l
      case 0x4C: // 'L'
      case 0x6C: // 'l'
        final x = readNum();
        final y = readNum();
        if (x == null || y == null) break;
        if (cmd == 0x6C) {
          cx += x;
          cy += y;
        } else {
          cx = x;
          cy = y;
        }
        path.lineTo(cx, cy);
        lastCtrlX = cx;
        lastCtrlY = cy;
        lastCmd = cmd;
      case 0x48: // 'H'
      case 0x68: // 'h'
        final x = readNum();
        if (x == null) break;
        cx = cmd == 0x68 ? cx + x : x;
        path.lineTo(cx, cy);
        lastCtrlX = cx;
        lastCtrlY = cy;
        lastCmd = cmd;
      case 0x56: // 'V'
      case 0x76: // 'v'
        final y = readNum();
        if (y == null) break;
        cy = cmd == 0x76 ? cy + y : y;
        path.lineTo(cx, cy);
        lastCtrlX = cx;
        lastCtrlY = cy;
        lastCmd = cmd;
      case 0x43: // 'C'
      case 0x63: // 'c'
        final x1 = readNum();
        final y1 = readNum();
        final x2 = readNum();
        final y2 = readNum();
        final x = readNum();
        final y = readNum();
        if (x1 == null ||
            y1 == null ||
            x2 == null ||
            y2 == null ||
            x == null ||
            y == null) {
          break;
        }
        final rel = cmd == 0x63;
        final ax1 = rel ? cx + x1 : x1;
        final ay1 = rel ? cy + y1 : y1;
        final ax2 = rel ? cx + x2 : x2;
        final ay2 = rel ? cy + y2 : y2;
        final ax = rel ? cx + x : x;
        final ay = rel ? cy + y : y;
        path.cubicTo(ax1, ay1, ax2, ay2, ax, ay);
        lastCtrlX = ax2;
        lastCtrlY = ay2;
        cx = ax;
        cy = ay;
        lastCmd = cmd;
      case 0x53: // 'S'
      case 0x73: // 's'
        final x2 = readNum();
        final y2 = readNum();
        final x = readNum();
        final y = readNum();
        if (x2 == null || y2 == null || x == null || y == null) break;
        final rel = cmd == 0x73;
        final hasPrevCubic =
            lastCmd == 0x43 ||
            lastCmd == 0x63 ||
            lastCmd == 0x53 ||
            lastCmd == 0x73;
        final ax1 = hasPrevCubic ? 2 * cx - lastCtrlX : cx;
        final ay1 = hasPrevCubic ? 2 * cy - lastCtrlY : cy;
        final ax2 = rel ? cx + x2 : x2;
        final ay2 = rel ? cy + y2 : y2;
        final ax = rel ? cx + x : x;
        final ay = rel ? cy + y : y;
        path.cubicTo(ax1, ay1, ax2, ay2, ax, ay);
        lastCtrlX = ax2;
        lastCtrlY = ay2;
        cx = ax;
        cy = ay;
        lastCmd = cmd;
      case 0x51: // 'Q'
      case 0x71: // 'q'
        final x1 = readNum();
        final y1 = readNum();
        final x = readNum();
        final y = readNum();
        if (x1 == null || y1 == null || x == null || y == null) break;
        final rel = cmd == 0x71;
        final ax1 = rel ? cx + x1 : x1;
        final ay1 = rel ? cy + y1 : y1;
        final ax = rel ? cx + x : x;
        final ay = rel ? cy + y : y;
        path.quadraticBezierTo(ax1, ay1, ax, ay);
        lastCtrlX = ax1;
        lastCtrlY = ay1;
        cx = ax;
        cy = ay;
        lastCmd = cmd;
      case 0x54: // 'T'
      case 0x74: // 't'
        final x = readNum();
        final y = readNum();
        if (x == null || y == null) break;
        final rel = cmd == 0x74;
        final hasPrevQuad =
            lastCmd == 0x51 ||
            lastCmd == 0x71 ||
            lastCmd == 0x54 ||
            lastCmd == 0x74;
        final ax1 = hasPrevQuad ? 2 * cx - lastCtrlX : cx;
        final ay1 = hasPrevQuad ? 2 * cy - lastCtrlY : cy;
        final ax = rel ? cx + x : x;
        final ay = rel ? cy + y : y;
        path.quadraticBezierTo(ax1, ay1, ax, ay);
        lastCtrlX = ax1;
        lastCtrlY = ay1;
        cx = ax;
        cy = ay;
        lastCmd = cmd;
      case 0x41: // 'A'
      case 0x61: // 'a'
        final rx = readNum();
        final ry = readNum();
        final rot = readNum();
        final largeArc = readNum();
        final sweep = readNum();
        final x = readNum();
        final y = readNum();
        if (rx == null ||
            ry == null ||
            rot == null ||
            largeArc == null ||
            sweep == null ||
            x == null ||
            y == null) {
          break;
        }
        final rel = cmd == 0x61;
        final ax = rel ? cx + x : x;
        final ay = rel ? cy + y : y;
        path.arcToPoint(
          Offset(ax, ay),
          radius: Radius.elliptical(rx.abs(), ry.abs()),
          rotation: rot,
          largeArc: largeArc != 0,
          clockwise: sweep != 0,
        );
        cx = ax;
        cy = ay;
        lastCtrlX = cx;
        lastCtrlY = cy;
        lastCmd = cmd;
      case 0x5A: // 'Z'
      case 0x7A: // 'z'
        path.close();
        cx = sx;
        cy = sy;
        lastCtrlX = cx;
        lastCtrlY = cy;
        lastCmd = cmd;
        cmd = 0;
      default:
        cmd = 0;
        i++;
    }
  }
  return path;
}

/// Inherited SVG presentation attributes propagated down `<g>` / `<svg>`
/// subtrees.
final class const _InheritedStyle({
  final Color? fill = const Color(0xFF000000),
  final bool fillSpecified = false,
  final Color? stroke,
  final double strokeWidth = 1.0,
  final double fontSize = 12.0,
  final String? fontFamily,
  final FontWeight fontWeight = FontWeight.normal,
  final String textAnchor = 'start',
  final String dominantBaseline = 'auto',
}) {
  int get styleHash => Object.hash(
    fill,
    fillSpecified,
    stroke,
    strokeWidth,
    fontSize,
    fontFamily,
    fontWeight,
    textAnchor,
    dominantBaseline,
  );
}

final class _CachedNodeVisual() {
  int revision = -1;
  int inheritedHash = -1;

  D3Transform transform = D3Transform.identity;
  Color? fill;
  Color? stroke;
  double strokeWidth = 1;
  double opacity = 1;
  double fillOpacity = 1;
  double strokeOpacity = 1;
  StrokeCap strokeCap = StrokeCap.butt;
  StrokeJoin strokeJoin = StrokeJoin.miter;

  // Geometry fields (zero allocations on subsequent frames).
  double x = 0;
  double y = 0;
  double width = 0;
  double height = 0;
  double rx = 0;
  double ry = 0;
  double cx = 0;
  double cy = 0;
  double r = 0;
  double x1 = 0;
  double y1 = 0;
  double x2 = 0;
  double y2 = 0;
  double dx = 0;
  double dy = 0;

  ui.Path? path;
  TextPainter? textPainter;
  String textAnchor = 'start';
  String dominantBaseline = 'auto';
  _InheritedStyle nextInherited = const _InheritedStyle();
}

/// Revision-keyed render cache for [D3ScenePainter] and [hitTestD3Scene].
///
/// Caches parsed CSS colors, numeric geometry attributes, SVG transforms,
/// `ui.Path` objects, and laid-out `TextPainter`s per [D3Node], invalidating
/// an entry only when `node.revision` or its inherited style actually changes.
final class D3SceneRenderCache() {
  /// Creates an empty scene render cache.
  this;

  final Expando<_CachedNodeVisual> _entries = Expando<_CachedNodeVisual>(
    'D3SceneRenderCache',
  );

  int _parseCount = 0;
  int _cacheHitCount = 0;

  /// Number of cache misses (nodes re-parsed) since creation or [resetStats].
  int get parseCount => _parseCount;

  /// Number of cache hits (nodes reused without re-parsing).
  int get cacheHitCount => _cacheHitCount;

  /// Resets telemetry counters.
  void resetStats() {
    _parseCount = 0;
    _cacheHitCount = 0;
  }

  _CachedNodeVisual _resolve(D3Node node, _InheritedStyle inherited) {
    final inhHash = inherited.styleHash;
    var entry = _entries[node];
    if (entry != null &&
        entry.revision == node.revision &&
        entry.inheritedHash == inhHash) {
      _cacheHitCount++;
      return entry;
    }

    _parseCount++;
    entry ??= _CachedNodeVisual();
    entry
      ..revision = node.revision
      ..inheritedHash = inhHash
      ..transform = parseD3Transform(_prop(node, 'transform'));

    final rawOpacity = _prop(node, 'opacity');
    entry.opacity = rawOpacity != null
        ? (double.tryParse(rawOpacity) ?? 1.0).clamp(0.0, 1.0)
        : 1.0;

    final rawFillOpacity = _prop(node, 'fill-opacity');
    entry.fillOpacity = rawFillOpacity != null
        ? (double.tryParse(rawFillOpacity) ?? 1.0).clamp(0.0, 1.0)
        : 1.0;

    final rawStrokeOpacity = _prop(node, 'stroke-opacity');
    entry.strokeOpacity = rawStrokeOpacity != null
        ? (double.tryParse(rawStrokeOpacity) ?? 1.0).clamp(0.0, 1.0)
        : 1.0;

    final rawFill = _prop(node, 'fill');
    Color? resolvedFill;
    bool fillSpecified;
    if (rawFill != null) {
      resolvedFill = parseD3CssColor(rawFill);
      fillSpecified = true;
    } else {
      resolvedFill = inherited.fill;
      fillSpecified = inherited.fillSpecified;
    }
    entry.fill = resolvedFill;

    final rawStroke = _prop(node, 'stroke');
    final resolvedStroke = rawStroke != null
        ? parseD3CssColor(rawStroke)
        : inherited.stroke;
    entry.stroke = resolvedStroke;

    final rawStrokeWidth = _prop(node, 'stroke-width');
    final resolvedStrokeWidth = rawStrokeWidth != null
        ? (_parseCssPx(rawStrokeWidth) ?? inherited.strokeWidth)
        : inherited.strokeWidth;
    entry.strokeWidth = resolvedStrokeWidth;

    final rawCap = _prop(node, 'stroke-linecap');
    entry.strokeCap = switch (rawCap) {
      'round' => StrokeCap.round,
      'square' => StrokeCap.square,
      _ => StrokeCap.butt,
    };

    final rawJoin = _prop(node, 'stroke-linejoin');
    entry.strokeJoin = switch (rawJoin) {
      'round' => StrokeJoin.round,
      'bevel' => StrokeJoin.bevel,
      _ => StrokeJoin.miter,
    };

    final rawFontSize = _prop(node, 'font-size');
    final resolvedFontSize = rawFontSize != null
        ? (_parseCssPx(rawFontSize) ?? inherited.fontSize)
        : inherited.fontSize;

    final rawFontFamily = _prop(node, 'font-family');
    final resolvedFontFamily = rawFontFamily ?? inherited.fontFamily;

    final rawFontWeight = _prop(node, 'font-weight');
    final resolvedFontWeight = rawFontWeight != null
        ? _parseFontWeight(rawFontWeight)
        : inherited.fontWeight;

    final resolvedAnchor = _prop(node, 'text-anchor') ?? inherited.textAnchor;
    final resolvedBaseline =
        _prop(node, 'dominant-baseline') ?? inherited.dominantBaseline;
    entry
      ..textAnchor = resolvedAnchor
      ..dominantBaseline = resolvedBaseline
      ..nextInherited = _InheritedStyle(
        fill: resolvedFill,
        fillSpecified: fillSpecified,
        stroke: resolvedStroke,
        strokeWidth: resolvedStrokeWidth,
        fontSize: resolvedFontSize,
        fontFamily: resolvedFontFamily,
        fontWeight: resolvedFontWeight,
        textAnchor: resolvedAnchor,
        dominantBaseline: resolvedBaseline,
      );

    switch (node.tag) {
      case 'rect':
        entry
          ..x = _parseNum(node, 'x')
          ..y = _parseNum(node, 'y')
          ..width = _parseNum(node, 'width')
          ..height = _parseNum(node, 'height')
          ..rx = _parseNum(node, 'rx')
          ..ry = _parseNum(node, 'ry');
      case 'circle':
        entry
          ..cx = _parseNum(node, 'cx')
          ..cy = _parseNum(node, 'cy')
          ..r = _parseNum(node, 'r');
      case 'line':
        entry
          ..x1 = _parseNum(node, 'x1')
          ..y1 = _parseNum(node, 'y1')
          ..x2 = _parseNum(node, 'x2')
          ..y2 = _parseNum(node, 'y2');
      case 'path':
        final d = node.getAttribute('d');
        entry.path = (d != null && d.isNotEmpty) ? parseD3SvgPath(d) : null;
      case 'text':
        entry
          ..x = _parseNum(node, 'x')
          ..y = _parseNum(node, 'y')
          ..dx = _parseNum(node, 'dx')
          ..dy = _parseNum(node, 'dy');
        final text = node.textContent;
        if (text.isEmpty) {
          entry.textPainter = null;
        } else {
          final color = (resolvedFill ?? const Color(0xFF000000)).withValues(
            alpha:
                ((resolvedFill ?? const Color(0xFF000000)).a *
                        entry.fillOpacity *
                        entry.opacity)
                    .clamp(0.0, 1.0),
          );
          final tp = TextPainter(
            text: TextSpan(
              text: text,
              style: TextStyle(
                color: color,
                fontSize: resolvedFontSize,
                fontFamily: resolvedFontFamily,
                fontWeight: resolvedFontWeight,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          entry.textPainter = tp;
        }
    }

    _entries[node] = entry;
    return entry;
  }

  static String? _prop(D3Node node, String name) {
    final s = node.getStyle(name);
    if (s.isNotEmpty) return s;
    return node.getAttribute(name);
  }

  static double _parseNum(D3Node node, String name) {
    final raw = node.getAttribute(name);
    if (raw == null || raw.isEmpty) return 0;
    return double.tryParse(raw) ?? 0;
  }

  static double? _parseCssPx(String raw) {
    final s = raw.trim();
    if (s.endsWith('px')) {
      return double.tryParse(s.substring(0, s.length - 2));
    }
    return double.tryParse(s);
  }

  static FontWeight _parseFontWeight(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'bold' || '700' => FontWeight.w700,
      '600' => FontWeight.w600,
      '500' => FontWeight.w500,
      '800' => FontWeight.w800,
      '900' => FontWeight.w900,
      '300' => FontWeight.w300,
      _ => FontWeight.normal,
    };
  }
}

/// Native Flutter [CustomPainter] that renders a pure-Dart [D3Node] virtual
/// scene tree (`svg`, `g`, `rect`, `circle`, `line`, `path`, `text`) directly
/// onto Flutter's [Canvas].
///
/// Reuses pre-allocated [Paint] objects and a revision-keyed
/// [D3SceneRenderCache] so unchanged frames perform zero CSS/transform/path
/// parsing and zero `TextPainter.layout()` work.
class D3ScenePainter({
  /// Root [D3Node] of the scene tree to paint.
  required final D3Node root,
  super.repaint,
  D3SceneRenderCache? cache,

  /// Optional solid canvas background color.
  final Color? backgroundColor,
}) extends CustomPainter {
  /// Creates a scene painter for [root].
  ///
  /// Pass a [ChangeNotifier] or [ValueNotifier] via `repaint` to trigger
  /// repaints without rebuilding any parent widgets.
  this;

  /// Revision-keyed render cache shared across frames.
  final D3SceneRenderCache cache = cache ?? D3SceneRenderCache();

  final int _lastRootRevision = root.treeRevision;

  // Pre-allocated paints reused across the entire frame (zero allocations).
  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _strokePaint = Paint()..style = PaintingStyle.stroke;
  final Paint _layerPaint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    if (backgroundColor != null) {
      _fillPaint.color = backgroundColor!;
      canvas.drawRect(Offset.zero & size, _fillPaint);
    }
    _paintNode(canvas, root, const _InheritedStyle());
  }

  void _paintNode(Canvas canvas, D3Node node, _InheritedStyle inherited) {
    final v = cache._resolve(node, inherited);
    if (v.opacity <= 0) return;

    final hasTransform = !v.transform.isIdentity;
    final needsLayer =
        v.opacity < 1.0 &&
        (node.tag == 'g' || node.tag == 'svg') &&
        (node.rawChildren?.isNotEmpty ?? false);

    if (needsLayer) {
      _layerPaint.color = Color.fromARGB((v.opacity * 255).round(), 0, 0, 0);
      canvas.saveLayer(null, _layerPaint);
    } else if (hasTransform) {
      canvas.save();
    }

    if (hasTransform) {
      v.transform.applyToCanvas(canvas);
    }

    switch (node.tag) {
      case 'rect':
        _paintRect(canvas, v);
      case 'circle':
        _paintCircle(canvas, v);
      case 'line':
        _paintLine(canvas, v);
      case 'path':
        _paintPath(canvas, v);
      case 'text':
        _paintText(canvas, v);
    }

    final kids = node.rawChildren;
    if (kids != null && kids.isNotEmpty) {
      final nextInh = v.nextInherited;
      for (var i = 0; i < kids.length; i++) {
        _paintNode(canvas, kids[i], nextInh);
      }
    }

    if (needsLayer || hasTransform) {
      canvas.restore();
    }
  }

  void _configureFill(_CachedNodeVisual v) {
    final c = v.fill!;
    final alpha = (c.a * v.fillOpacity * v.opacity).clamp(0.0, 1.0);
    _fillPaint.color = c.withValues(alpha: alpha);
  }

  void _configureStroke(_CachedNodeVisual v) {
    final c = v.stroke!;
    final alpha = (c.a * v.strokeOpacity * v.opacity).clamp(0.0, 1.0);
    _strokePaint
      ..color = c.withValues(alpha: alpha)
      ..strokeWidth = v.strokeWidth
      ..strokeCap = v.strokeCap
      ..strokeJoin = v.strokeJoin;
  }

  void _paintRect(Canvas canvas, _CachedNodeVisual v) {
    if (v.width <= 0 || v.height <= 0) return;
    final rect = Rect.fromLTWH(v.x, v.y, v.width, v.height);
    final hasRadius = v.rx > 0 || v.ry > 0;
    final rrect = hasRadius
        ? RRect.fromRectXY(rect, v.rx > 0 ? v.rx : v.ry, v.ry > 0 ? v.ry : v.rx)
        : null;
    if (v.fill != null) {
      _configureFill(v);
      if (rrect != null) {
        canvas.drawRRect(rrect, _fillPaint);
      } else {
        canvas.drawRect(rect, _fillPaint);
      }
    }
    if (v.stroke != null && v.strokeWidth > 0) {
      _configureStroke(v);
      if (rrect != null) {
        canvas.drawRRect(rrect, _strokePaint);
      } else {
        canvas.drawRect(rect, _strokePaint);
      }
    }
  }

  void _paintCircle(Canvas canvas, _CachedNodeVisual v) {
    if (v.r <= 0) return;
    final center = Offset(v.cx, v.cy);
    if (v.fill != null) {
      _configureFill(v);
      canvas.drawCircle(center, v.r, _fillPaint);
    }
    if (v.stroke != null && v.strokeWidth > 0) {
      _configureStroke(v);
      canvas.drawCircle(center, v.r, _strokePaint);
    }
  }

  void _paintLine(Canvas canvas, _CachedNodeVisual v) {
    if (v.stroke == null || v.strokeWidth <= 0) return;
    _configureStroke(v);
    canvas.drawLine(Offset(v.x1, v.y1), Offset(v.x2, v.y2), _strokePaint);
  }

  void _paintPath(Canvas canvas, _CachedNodeVisual v) {
    final path = v.path;
    if (path == null) return;
    if (v.fill != null) {
      _configureFill(v);
      canvas.drawPath(path, _fillPaint);
    }
    if (v.stroke != null && v.strokeWidth > 0) {
      _configureStroke(v);
      canvas.drawPath(path, _strokePaint);
    }
  }

  void _paintText(Canvas canvas, _CachedNodeVisual v) {
    final tp = v.textPainter;
    if (tp == null) return;
    var tx = v.x + v.dx;
    if (v.textAnchor == 'middle') {
      tx -= tp.width * 0.5;
    } else if (v.textAnchor == 'end') {
      tx -= tp.width;
    }
    final ty = _textOffsetY(tp, v.y + v.dy, v.dominantBaseline);
    tp.paint(canvas, Offset(tx, ty));
  }

  static double _textOffsetY(TextPainter tp, double y, String baseline) {
    return switch (baseline) {
      'middle' || 'central' => y - tp.height * 0.5,
      'hanging' || 'text-before-edge' => y,
      _ => y - tp.computeDistanceToActualBaseline(TextBaseline.alphabetic),
    };
  }

  @override
  bool shouldRepaint(covariant D3ScenePainter oldDelegate) =>
      !identical(oldDelegate.root, root) ||
      oldDelegate.backgroundColor != backgroundColor ||
      oldDelegate._lastRootRevision != _lastRootRevision;
}

/// Hit-tests [point] against [root] in reverse paint order (topmost node
/// first), returning the topmost hit shape/text [D3Node], or `null`.
D3Node? hitTestD3Scene(
  D3Node root,
  Offset point, {
  D3SceneRenderCache? cache,
  double lineTolerance = 4.0,
}) {
  final effectiveCache = cache ?? D3SceneRenderCache();
  return _hitTestNode(
    root,
    point,
    const _InheritedStyle(),
    effectiveCache,
    lineTolerance,
  );
}

D3Node? _hitTestNode(
  D3Node node,
  Offset point,
  _InheritedStyle inherited,
  D3SceneRenderCache cache,
  double lineTolerance,
) {
  final v = cache._resolve(node, inherited);
  if (v.opacity <= 0) return null;

  final local = v.transform.isIdentity ? point : v.transform.invertPoint(point);

  // Check children in reverse order (topmost drawn last).
  final kids = node.rawChildren;
  if (kids != null && kids.isNotEmpty) {
    final nextInh = v.nextInherited;
    for (var i = kids.length - 1; i >= 0; i--) {
      final hit = _hitTestNode(kids[i], local, nextInh, cache, lineTolerance);
      if (hit != null) return hit;
    }
  }

  // Test self geometry.
  switch (node.tag) {
    case 'rect':
      if (v.width > 0 &&
          v.height > 0 &&
          local.dx >= v.x &&
          local.dx <= v.x + v.width &&
          local.dy >= v.y &&
          local.dy <= v.y + v.height) {
        return node;
      }
    case 'circle':
      if (v.r > 0) {
        final dx = local.dx - v.cx;
        final dy = local.dy - v.cy;
        if (dx * dx + dy * dy <= v.r * v.r) return node;
      }
    case 'line':
      if (_distanceToSegment(local.dx, local.dy, v.x1, v.y1, v.x2, v.y2) <=
          math.max(lineTolerance, v.strokeWidth * 0.5)) {
        return node;
      }
    case 'path':
      final path = v.path;
      if (path != null && path.contains(local)) return node;
    case 'text':
      final tp = v.textPainter;
      if (tp != null) {
        var tx = v.x + v.dx;
        if (v.textAnchor == 'middle') {
          tx -= tp.width * 0.5;
        } else if (v.textAnchor == 'end') {
          tx -= tp.width;
        }
        final ty = D3ScenePainter._textOffsetY(
          tp,
          v.y + v.dy,
          v.dominantBaseline,
        );
        if (local.dx >= tx &&
            local.dx <= tx + tp.width &&
            local.dy >= ty &&
            local.dy <= ty + tp.height) {
          return node;
        }
      }
  }

  return null;
}

double _distanceToSegment(
  double px,
  double py,
  double x1,
  double y1,
  double x2,
  double y2,
) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final lenSq = dx * dx + dy * dy;
  if (lenSq == 0) {
    final ex = px - x1;
    final ey = py - y1;
    return math.sqrt(ex * ex + ey * ey);
  }
  final t = (((px - x1) * dx + (py - y1) * dy) / lenSq).clamp(0.0, 1.0);
  final ex = px - (x1 + t * dx);
  final ey = py - (y1 + t * dy);
  return math.sqrt(ex * ex + ey * ey);
}

/// Interactive Flutter widget wrapping [D3ScenePainter] inside a
/// [RepaintBoundary] with optional zero-rebuild hover and tap hit-testing.
class const D3SceneView({
  /// Root [D3Node] of the virtual scene tree.
  required final D3Node root,
  super.key,

  /// Optional [Listenable] driving repaints without rebuilding this widget.
  final Listenable? repaint,

  /// Optional shared [D3SceneRenderCache] reused by painting and hit-testing.
  final D3SceneRenderCache? cache,

  /// Optional canvas background color.
  final Color? backgroundColor,

  /// Preferred canvas size (defaults to expanding to parent constraints).
  final Size size = Size.zero,

  /// Optional callback invoked when the user taps a node (or empty canvas).
  final void Function(D3Node? node, Offset position)? onNodeTap,

  /// Optional callback invoked when the pointer hovers over a node (or leaves).
  final void Function(D3Node? node, Offset position)? onNodeHover,

  /// Optional child overlaid on top of the painted scene.
  final Widget? child,
}) extends StatelessWidget {
  /// Creates a view rendering [root] on Flutter's `Canvas`.
  this;

  @override
  Widget build(BuildContext context) {
    final effectiveCache = cache ?? D3SceneRenderCache();
    Widget result = CustomPaint(
      size: size,
      painter: D3ScenePainter(
        root: root,
        repaint: repaint,
        cache: effectiveCache,
        backgroundColor: backgroundColor,
      ),
      child: child,
    );

    if (onNodeTap != null) {
      result = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (details) {
          final hit = hitTestD3Scene(
            root,
            details.localPosition,
            cache: effectiveCache,
          );
          onNodeTap!(hit, details.localPosition);
        },
        child: result,
      );
    }

    if (onNodeHover != null) {
      result = MouseRegion(
        onHover: (event) {
          final hit = hitTestD3Scene(
            root,
            event.localPosition,
            cache: effectiveCache,
          );
          onNodeHover!(hit, event.localPosition);
        },
        onExit: (_) => onNodeHover!(null, Offset.zero),
        child: result,
      );
    }

    return RepaintBoundary(child: result);
  }
}
