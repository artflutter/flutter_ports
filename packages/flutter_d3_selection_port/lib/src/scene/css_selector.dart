// Original code, not ported from d3-selection: zero-RegExp CSS selector engine.

import 'package:flutter_d3_selection_port/src/namespaces.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';

/// Attribute matching operator in a CSS selector.
enum _AttrOp() {
  exists,
  equals,
  includes,
  prefix,
  suffix,
  substring,
}

final class const _AttrCheck(
  final String name,
  final _AttrOp op,
  final String value,
) {
  @pragma('vm:prefer-inline')
  bool matches(D3Node node) {
    final actual = node.getAttribute(name);
    if (actual == null) return false;
    return switch (op) {
      _AttrOp.exists => true,
      _AttrOp.equals => actual == value,
      _AttrOp.includes => _containsWord(actual, value),
      _AttrOp.prefix => value.isNotEmpty && actual.startsWith(value),
      _AttrOp.suffix => value.isNotEmpty && actual.endsWith(value),
      _AttrOp.substring => value.isNotEmpty && actual.contains(value),
    };
  }

  static bool _containsWord(String actual, String word) {
    if (word.isEmpty) return false;
    var start = 0;
    final len = actual.length;
    while (start < len) {
      while (start < len && actual.codeUnitAt(start) <= 32) {
        start++;
      }
      if (start >= len) break;
      var end = start;
      while (end < len && actual.codeUnitAt(end) > 32) {
        end++;
      }
      if (end - start == word.length && actual.startsWith(word, start)) {
        return true;
      }
      start = end;
    }
    return false;
  }
}

enum _PseudoKind() {
  firstChild,
  lastChild,
  empty,
}

/// A single compound selector without combinators, e.g. `rect.bar#b1[x="0"]`.
final class const _CompoundSelector({
  final bool universal = false,
  final String? tag,
  final String? tagLower,
  final String? id,
  final List<String>? classes,
  final List<_AttrCheck>? attrs,
  final List<_PseudoKind>? pseudos,
}) {
  @pragma('vm:prefer-inline')
  bool matches(D3Node node) {
    if (tag != null && !universal) {
      if (node.namespace == xhtml) {
        if (node.tag != tagLower) return false;
      } else {
        if (node.tag != tag && node.tag != tagLower) return false;
      }
    }
    if (id != null && node.id != id) return false;
    final cls = classes;
    if (cls != null) {
      for (var i = 0; i < cls.length; i++) {
        if (!node.hasClass(cls[i])) return false;
      }
    }
    final attrList = attrs;
    if (attrList != null) {
      for (var i = 0; i < attrList.length; i++) {
        if (!attrList[i].matches(node)) return false;
      }
    }
    final pseudoList = pseudos;
    if (pseudoList != null) {
      for (var i = 0; i < pseudoList.length; i++) {
        switch (pseudoList[i]) {
          case _PseudoKind.firstChild:
            if (node.previousSibling != null) return false;
          case _PseudoKind.lastChild:
            if (node.nextSibling != null) return false;
          case _PseudoKind.empty:
            if (node.children.isNotEmpty || node.textContent.isNotEmpty) {
              return false;
            }
        }
      }
    }
    return true;
  }
}

enum _Combinator() {
  descendant,
  child,
}

/// A complex selector chain, stored right-to-left for fast matching.
final class const _ComplexSelector(
  /// Compound parts in left-to-right order (length >= 1).
  final List<_CompoundSelector> parts,

  /// Combinators between `parts[i]` and `parts[i + 1]`.
  final List<_Combinator> combinators,
) {
  bool matches(D3Node node) {
    final last = parts.length - 1;
    if (!parts[last].matches(node)) return false;
    if (last == 0) return true;
    return _matchFrom(node, last - 1);
  }

  bool _matchFrom(D3Node node, int partIndex) {
    final comb = combinators[partIndex];
    final target = parts[partIndex];
    if (comb == _Combinator.child) {
      final parent = node.parent;
      if (parent == null || !target.matches(parent)) return false;
      return partIndex == 0 || _matchFrom(parent, partIndex - 1);
    }
    // Descendant combinator.
    var cur = node.parent;
    while (cur != null) {
      if (target.matches(cur)) {
        if (partIndex == 0 || _matchFrom(cur, partIndex - 1)) return true;
      }
      cur = cur.parent;
    }
    return false;
  }
}

/// Fast-path kind for zero-`RegExp`, zero-allocation selector matching.
enum _FastKind() {
  none,
  universal,
  tag,
  id,
  className,
  tagAndClass,
  complex,
}

/// A compiled CSS selector supporting `*`, tag, `#id`, `.class`, `[attr=val]`,
/// `:first-child`, `:last-child`, `:empty`, compound selectors, descendant
/// (`A B`) and child (`A > B`) combinators, and comma-separated selector lists.
final class const D3CompiledSelector._({
  required final _FastKind _kind,
  final String? _primary,
  final String? _primaryLower,
  final String? _secondary,
  final List<_ComplexSelector>? _complexList,
}) {
  /// Compiles [selector], using an LRU-bounded cache so repeated calls like
  /// `selectAll('rect')` or `filter('.active')` pay zero parse overhead.
  factory parse(String selector) {
    final cached = _cache[selector];
    if (cached != null) return cached;
    final compiled = _compileSelector(selector);
    if (_cache.length >= _maxCacheEntries) {
      _cache.clear();
    }
    _cache[selector] = compiled;
    return compiled;
  }

  static const int _maxCacheEntries = 256;
  static final Map<String, D3CompiledSelector> _cache =
      <String, D3CompiledSelector>{};

  /// Returns `true` if [node] matches this selector.
  @pragma('vm:prefer-inline')
  bool matches(D3Node node) {
    // Fast path: match without RegExp.
    switch (_kind) {
      case _FastKind.none:
        return false;
      case _FastKind.universal:
        return true;
      case _FastKind.tag:
        if (node.namespace == xhtml) {
          return node.tag == _primaryLower;
        }
        return node.tag == _primary || node.tag == _primaryLower;
      case _FastKind.id:
        return node.id == _primary;
      case _FastKind.className:
        return node.hasClass(_primary!);
      case _FastKind.tagAndClass:
        if (node.namespace == xhtml) {
          if (node.tag != _primaryLower) return false;
        } else if (node.tag != _primary && node.tag != _primaryLower) {
          return false;
        }
        return node.hasClass(_secondary!);
      case _FastKind.complex:
        final list = _complexList!;
        for (var i = 0; i < list.length; i++) {
          if (list[i].matches(node)) return true;
        }
        return false;
    }
  }

  /// Returns the first descendant of [root] (in pre-order) matching this
  /// selector, or `null` if none matches.
  D3Node? queryFirst(D3Node root) {
    final children = root.rawChildren;
    if (children == null || children.isEmpty) return null;
    return _queryFirstInChildren(children);
  }

  D3Node? _queryFirstInChildren(List<D3Node> children) {
    final len = children.length;
    // Fast-path specialized loops avoid indirect switches per node.
    switch (_kind) {
      case _FastKind.none:
        return null;
      case _FastKind.universal:
        return len > 0 ? children[0] : null;
      case _FastKind.tag:
        return _firstByTag(children, _primary!, _primaryLower!);
      case _FastKind.id:
        return _firstById(children, _primary!);
      case _FastKind.className:
        return _firstByClass(children, _primary!);
      case _FastKind.tagAndClass:
      case _FastKind.complex:
        for (var i = 0; i < len; i++) {
          final child = children[i];
          if (matches(child)) return child;
          final grand = child.rawChildren;
          if (grand != null && grand.isNotEmpty) {
            final found = _queryFirstInChildren(grand);
            if (found != null) return found;
          }
        }
        return null;
    }
  }

  static D3Node? _firstByTag(
    List<D3Node> children,
    String tag,
    String tagLower,
  ) {
    final len = children.length;
    for (var i = 0; i < len; i++) {
      final child = children[i];
      if (child.tag == tagLower ||
          (child.namespace != xhtml && child.tag == tag)) {
        return child;
      }
      final grand = child.rawChildren;
      if (grand != null && grand.isNotEmpty) {
        final found = _firstByTag(grand, tag, tagLower);
        if (found != null) return found;
      }
    }
    return null;
  }

  static D3Node? _firstById(List<D3Node> children, String id) {
    final len = children.length;
    for (var i = 0; i < len; i++) {
      final child = children[i];
      if (child.id == id) return child;
      final grand = child.rawChildren;
      if (grand != null && grand.isNotEmpty) {
        final found = _firstById(grand, id);
        if (found != null) return found;
      }
    }
    return null;
  }

  static D3Node? _firstByClass(List<D3Node> children, String cls) {
    final len = children.length;
    for (var i = 0; i < len; i++) {
      final child = children[i];
      if (child.hasClass(cls)) return child;
      final grand = child.rawChildren;
      if (grand != null && grand.isNotEmpty) {
        final found = _firstByClass(grand, cls);
        if (found != null) return found;
      }
    }
    return null;
  }

  /// Returns all descendants of [root] (in pre-order) matching this selector.
  List<D3Node> queryAll(D3Node root) {
    final out = <D3Node>[];
    final children = root.rawChildren;
    if (children == null || children.isEmpty) return out;
    switch (_kind) {
      case _FastKind.none:
        return out;
      case _FastKind.universal:
        _collectAll(children, out);
      case _FastKind.tag:
        _collectByTag(children, _primary!, _primaryLower!, out);
      case _FastKind.id:
        _collectById(children, _primary!, out);
      case _FastKind.className:
        _collectByClass(children, _primary!, out);
      case _FastKind.tagAndClass:
        _collectByTagAndClass(
          children,
          _primary!,
          _primaryLower!,
          _secondary!,
          out,
        );
      case _FastKind.complex:
        _collectComplex(children, out);
    }
    return out;
  }

  static void _collectAll(List<D3Node> children, List<D3Node> out) {
    final len = children.length;
    for (var i = 0; i < len; i++) {
      final child = children[i];
      out.add(child);
      final grand = child.rawChildren;
      if (grand != null && grand.isNotEmpty) {
        _collectAll(grand, out);
      }
    }
  }

  static void _collectByTag(
    List<D3Node> children,
    String tag,
    String tagLower,
    List<D3Node> out,
  ) {
    final len = children.length;
    for (var i = 0; i < len; i++) {
      final child = children[i];
      if (child.tag == tagLower ||
          (child.namespace != xhtml && child.tag == tag)) {
        out.add(child);
      }
      final grand = child.rawChildren;
      if (grand != null && grand.isNotEmpty) {
        _collectByTag(grand, tag, tagLower, out);
      }
    }
  }

  static void _collectById(List<D3Node> children, String id, List<D3Node> out) {
    final len = children.length;
    for (var i = 0; i < len; i++) {
      final child = children[i];
      if (child.id == id) out.add(child);
      final grand = child.rawChildren;
      if (grand != null && grand.isNotEmpty) {
        _collectById(grand, id, out);
      }
    }
  }

  static void _collectByClass(
    List<D3Node> children,
    String cls,
    List<D3Node> out,
  ) {
    final len = children.length;
    for (var i = 0; i < len; i++) {
      final child = children[i];
      if (child.hasClass(cls)) out.add(child);
      final grand = child.rawChildren;
      if (grand != null && grand.isNotEmpty) {
        _collectByClass(grand, cls, out);
      }
    }
  }

  static void _collectByTagAndClass(
    List<D3Node> children,
    String tag,
    String tagLower,
    String cls,
    List<D3Node> out,
  ) {
    final len = children.length;
    for (var i = 0; i < len; i++) {
      final child = children[i];
      if ((child.tag == tagLower ||
              (child.namespace != xhtml && child.tag == tag)) &&
          child.hasClass(cls)) {
        out.add(child);
      }
      final grand = child.rawChildren;
      if (grand != null && grand.isNotEmpty) {
        _collectByTagAndClass(grand, tag, tagLower, cls, out);
      }
    }
  }

  void _collectComplex(List<D3Node> children, List<D3Node> out) {
    final len = children.length;
    for (var i = 0; i < len; i++) {
      final child = children[i];
      if (matches(child)) out.add(child);
      final grand = child.rawChildren;
      if (grand != null && grand.isNotEmpty) {
        _collectComplex(grand, out);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Zero-RegExp scanner & fast-path detector
  // ---------------------------------------------------------------------------

  @pragma('vm:prefer-inline')
  static bool _isIdentChar(int c) =>
      (c >= 0x61 && c <= 0x7A) || // a-z
      (c >= 0x41 && c <= 0x5A) || // A-Z
      (c >= 0x30 && c <= 0x39) || // 0-9
      c == 0x5F || // _
      c == 0x2D; // -
}

D3CompiledSelector _compileSelector(String raw) {
  final s = raw.trim();
  final len = s.length;
  if (len == 0) {
    return const D3CompiledSelector._(kind: _FastKind.none);
  }
  if (len == 1 && s.codeUnitAt(0) == 0x2A) {
    return const D3CompiledSelector._(kind: _FastKind.universal);
  }

  // Fast path: #id
  final first = s.codeUnitAt(0);
  if (first == 0x23) {
    // '#'
    var ok = len > 1;
    for (var i = 1; i < len; i++) {
      if (!D3CompiledSelector._isIdentChar(s.codeUnitAt(i))) {
        ok = false;
        break;
      }
    }
    if (ok) {
      return D3CompiledSelector._(kind: _FastKind.id, primary: s.substring(1));
    }
  } else if (first == 0x2E) {
    // '.'
    var ok = len > 1;
    for (var i = 1; i < len; i++) {
      if (!D3CompiledSelector._isIdentChar(s.codeUnitAt(i))) {
        ok = false;
        break;
      }
    }
    if (ok) {
      return D3CompiledSelector._(
        kind: _FastKind.className,
        primary: s.substring(1),
      );
    }
  } else if (D3CompiledSelector._isIdentChar(first)) {
    var dotIndex = -1;
    var ok = true;
    for (var i = 1; i < len; i++) {
      final c = s.codeUnitAt(i);
      if (c == 0x2E && dotIndex < 0 && i + 1 < len) {
        dotIndex = i;
      } else if (!D3CompiledSelector._isIdentChar(c)) {
        ok = false;
        break;
      }
    }
    if (ok) {
      if (dotIndex < 0) {
        return D3CompiledSelector._(
          kind: _FastKind.tag,
          primary: s,
          primaryLower: s.toLowerCase(),
        );
      }
      final tag = s.substring(0, dotIndex);
      final cls = s.substring(dotIndex + 1);
      return D3CompiledSelector._(
        kind: _FastKind.tagAndClass,
        primary: tag,
        primaryLower: tag.toLowerCase(),
        secondary: cls,
      );
    }
  }

  // General zero-RegExp parser for compound, combinator, attribute, pseudo,
  // and comma-separated selectors.
  final parser = _SelectorParser(s);
  final list = parser.parseList();
  if (list.isEmpty) {
    return const D3CompiledSelector._(kind: _FastKind.none);
  }
  return D3CompiledSelector._(kind: _FastKind.complex, complexList: list);
}

final class _SelectorParser(final String input) {
  int pos = 0;

  int get len => input.length;

  void _skipWs() {
    while (pos < len && input.codeUnitAt(pos) <= 32) {
      pos++;
    }
  }

  String _readIdent() {
    final start = pos;
    while (pos < len &&
        D3CompiledSelector._isIdentChar(input.codeUnitAt(pos))) {
      pos++;
    }
    return input.substring(start, pos);
  }

  List<_ComplexSelector> parseList() {
    final result = <_ComplexSelector>[];
    while (pos < len) {
      _skipWs();
      if (pos >= len) break;
      final complex = _parseComplex();
      if (complex != null) result.add(complex);
      _skipWs();
      if (pos < len && input.codeUnitAt(pos) == 0x2C) {
        // ','
        pos++;
      } else {
        break;
      }
    }
    return result;
  }

  _ComplexSelector? _parseComplex() {
    final parts = <_CompoundSelector>[];
    final combinators = <_Combinator>[];

    final first = _parseCompound();
    if (first == null) return null;
    parts.add(first);

    while (pos < len) {
      final beforeWs = pos;
      _skipWs();
      if (pos >= len || input.codeUnitAt(pos) == 0x2C) {
        break;
      }
      _Combinator? comb;
      if (input.codeUnitAt(pos) == 0x3E) {
        // '>'
        comb = _Combinator.child;
        pos++;
        _skipWs();
      } else if (pos > beforeWs) {
        comb = _Combinator.descendant;
      } else {
        break;
      }
      final next = _parseCompound();
      if (next == null) break;
      combinators.add(comb);
      parts.add(next);
    }

    return _ComplexSelector(parts, combinators);
  }

  _CompoundSelector? _parseCompound() {
    var universal = false;
    String? tag;
    String? id;
    List<String>? classes;
    List<_AttrCheck>? attrs;
    List<_PseudoKind>? pseudos;
    var matchedAny = false;

    if (pos < len && input.codeUnitAt(pos) == 0x2A) {
      // '*'
      universal = true;
      matchedAny = true;
      pos++;
    } else if (pos < len &&
        D3CompiledSelector._isIdentChar(input.codeUnitAt(pos))) {
      tag = _readIdent();
      matchedAny = true;
    }

    while (pos < len) {
      final c = input.codeUnitAt(pos);
      if (c == 0x23) {
        // '#'
        pos++;
        id = _readIdent();
        matchedAny = true;
      } else if (c == 0x2E) {
        // '.'
        pos++;
        final cls = _readIdent();
        (classes ??= <String>[]).add(cls);
        matchedAny = true;
      } else if (c == 0x5B) {
        // '['
        final attr = _parseAttr();
        if (attr != null) {
          (attrs ??= <_AttrCheck>[]).add(attr);
          matchedAny = true;
        }
      } else if (c == 0x3A) {
        // ':'
        pos++;
        final pseudo = _readIdent().toLowerCase();
        if (pseudo == 'first-child') {
          (pseudos ??= <_PseudoKind>[]).add(_PseudoKind.firstChild);
          matchedAny = true;
        } else if (pseudo == 'last-child') {
          (pseudos ??= <_PseudoKind>[]).add(_PseudoKind.lastChild);
          matchedAny = true;
        } else if (pseudo == 'empty') {
          (pseudos ??= <_PseudoKind>[]).add(_PseudoKind.empty);
          matchedAny = true;
        } else {
          // Unknown pseudo-class: skip optional (...) arguments safely.
          if (pos < len && input.codeUnitAt(pos) == 0x28) {
            var depth = 1;
            pos++;
            while (pos < len && depth > 0) {
              final ch = input.codeUnitAt(pos++);
              if (ch == 0x28) depth++;
              if (ch == 0x29) depth--;
            }
          }
          matchedAny = true;
        }
      } else {
        break;
      }
    }

    if (!matchedAny) return null;
    return _CompoundSelector(
      universal: universal,
      tag: tag,
      tagLower: tag?.toLowerCase(),
      id: id,
      classes: classes,
      attrs: attrs,
      pseudos: pseudos,
    );
  }

  _AttrCheck? _parseAttr() {
    pos++; // skip '['
    _skipWs();
    final nameStart = pos;
    while (pos < len) {
      final c = input.codeUnitAt(pos);
      if (c == 0x5D ||
          c == 0x3D ||
          c == 0x7E ||
          c == 0x5E ||
          c == 0x24 ||
          c == 0x2A ||
          c <= 32) {
        break;
      }
      pos++;
    }
    final name = input.substring(nameStart, pos);
    _skipWs();
    if (pos >= len) return null;
    if (input.codeUnitAt(pos) == 0x5D) {
      pos++; // ']'
      return _AttrCheck(name, _AttrOp.exists, '');
    }

    var op = _AttrOp.equals;
    final c = input.codeUnitAt(pos);
    if (c == 0x3D) {
      pos++;
    } else if (c == 0x7E &&
        pos + 1 < len &&
        input.codeUnitAt(pos + 1) == 0x3D) {
      op = _AttrOp.includes;
      pos += 2;
    } else if (c == 0x5E &&
        pos + 1 < len &&
        input.codeUnitAt(pos + 1) == 0x3D) {
      op = _AttrOp.prefix;
      pos += 2;
    } else if (c == 0x24 &&
        pos + 1 < len &&
        input.codeUnitAt(pos + 1) == 0x3D) {
      op = _AttrOp.suffix;
      pos += 2;
    } else if (c == 0x2A &&
        pos + 1 < len &&
        input.codeUnitAt(pos + 1) == 0x3D) {
      op = _AttrOp.substring;
      pos += 2;
    }
    _skipWs();

    String val;
    if (pos < len &&
        (input.codeUnitAt(pos) == 0x22 || input.codeUnitAt(pos) == 0x27)) {
      final quote = input.codeUnitAt(pos++);
      final valStart = pos;
      while (pos < len && input.codeUnitAt(pos) != quote) {
        pos++;
      }
      val = input.substring(valStart, pos);
      if (pos < len) pos++; // closing quote
    } else {
      final valStart = pos;
      while (pos < len &&
          input.codeUnitAt(pos) != 0x5D &&
          input.codeUnitAt(pos) > 32) {
        pos++;
      }
      val = input.substring(valStart, pos);
    }
    _skipWs();
    if (pos < len && input.codeUnitAt(pos) == 0x5D) {
      pos++; // ']'
    }
    return _AttrCheck(name, op, val);
  }
}
