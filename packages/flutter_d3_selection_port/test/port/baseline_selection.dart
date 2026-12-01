// Original code, not ported from d3-selection: frozen baseline implementation.

import 'package:flutter_d3_selection_port/d3_selection.dart';

/// Frozen RegExp-based baseline CSS matcher (pre-optimization reference).
bool baselineMatches(D3Node node, String selectorText) {
  final parts = selectorText.split(',');
  for (final raw in parts) {
    final s = raw.trim();
    if (s.isEmpty) continue;
    if (_baselineMatchComplex(node, s)) return true;
  }
  return false;
}

final RegExp _reId = RegExp(r'^#([A-Za-z0-9_-]+)$');
final RegExp _reClass = RegExp(r'^\.([A-Za-z0-9_-]+)$');
final RegExp _reTag = RegExp(r'^([A-Za-z0-9_-]+)$');
final RegExp _reCompoundToken = RegExp(
  r'([#.]?[A-Za-z0-9_-]+|\[[^\]]+\]|:[A-Za-z0-9_-]+|\*)',
);

bool _baselineMatchSimple(D3Node node, String compound) {
  if (compound == '*') return true;
  final idM = _reId.firstMatch(compound);
  if (idM != null) return node.id == idM.group(1);
  final clsM = _reClass.firstMatch(compound);
  if (clsM != null) return node.hasClass(clsM.group(1)!);
  final tagM = _reTag.firstMatch(compound);
  if (tagM != null) {
    final t = tagM.group(1)!;
    return node.namespace == xhtml
        ? node.tag == t.toLowerCase()
        : (node.tag == t || node.tag == t.toLowerCase());
  }

  for (final m in _reCompoundToken.allMatches(compound)) {
    final tok = m.group(0)!;
    if (tok == '*') continue;
    if (tok.startsWith('#')) {
      if (node.id != tok.substring(1)) return false;
    } else if (tok.startsWith('.')) {
      if (!node.hasClass(tok.substring(1))) return false;
    } else if (tok.startsWith('[')) {
      final inner = tok.substring(1, tok.length - 1);
      final eq = inner.indexOf('=');
      if (eq < 0) {
        if (!node.hasAttribute(inner.trim())) return false;
      } else {
        final k = inner.substring(0, eq).trim();
        var v = inner.substring(eq + 1).trim();
        if (v.length >= 2 &&
            ((v.startsWith('"') && v.endsWith('"')) ||
                (v.startsWith("'") && v.endsWith("'")))) {
          v = v.substring(1, v.length - 1);
        }
        if (node.getAttribute(k) != v) return false;
      }
    } else if (tok == ':first-child') {
      if (node.previousSibling != null) return false;
    } else if (tok == ':last-child') {
      if (node.nextSibling != null) return false;
    } else {
      final expected = tok.toLowerCase();
      if (node.namespace == xhtml) {
        if (node.tag != expected) return false;
      } else if (node.tag != tok && node.tag != expected) {
        return false;
      }
    }
  }
  return true;
}

bool _baselineMatchComplex(D3Node node, String complex) {
  final tokens = complex.replaceAll('>', ' > ').trim().split(RegExp(r'\s+'));
  if (tokens.isEmpty) return false;
  if (!_baselineMatchSimple(node, tokens.last)) return false;

  var idx = tokens.length - 2;
  var cur = node;
  while (idx >= 0) {
    if (tokens[idx] == '>') {
      idx--;
      final p = cur.parent;
      if (p == null || !_baselineMatchSimple(p, tokens[idx])) return false;
      cur = p;
      idx--;
    } else {
      final target = tokens[idx];
      var p = cur.parent;
      var found = false;
      while (p != null) {
        if (_baselineMatchSimple(p, target)) {
          cur = p;
          found = true;
          break;
        }
        p = p.parent;
      }
      if (!found) return false;
      idx--;
    }
  }
  return true;
}

/// Frozen baseline `querySelectorAll` using `baselineMatches`.
List<D3Node> baselineQuerySelectorAll(D3Node root, String selectorText) {
  final out = <D3Node>[];
  void walk(D3Node n) {
    for (final c in n.children) {
      if (baselineMatches(c, selectorText)) out.add(c);
      walk(c);
    }
  }

  walk(root);
  return out;
}

/// Frozen baseline two-pass keyed bind matching upstream `src/selection/data.js`
/// literally (allocates `keyValues` list + `Map<String, D3Node>` + second
/// lookup pass).
({List<D3EnterNode<N>?> enter, List<D3Node?> update, List<D3Node?> exit})
baselineBindKey<N>(
  D3Node? parent,
  List<D3Node?> group,
  List<N> data,
  String Function(N datum, int index) key,
) {
  final groupLength = group.length;
  final dataLength = data.length;
  final enter = List<D3EnterNode<N>?>.filled(dataLength, null);
  final update = List<D3Node?>.filled(dataLength, null);
  final exit = List<D3Node?>.filled(groupLength, null);
  final nodeByKeyValue = <String, D3Node>{};
  final keyValues = List<String?>.filled(groupLength, null);

  for (var i = 0; i < groupLength; ++i) {
    final node = group[i];
    if (node != null) {
      if (node.hasDatum && node.datum is N) {
        final kv = key(node.datum as N, i);
        keyValues[i] = kv;
        if (nodeByKeyValue.containsKey(kv)) {
          exit[i] = node;
        } else {
          nodeByKeyValue[kv] = node;
        }
      } else {
        exit[i] = node;
      }
    }
  }

  for (var i = 0; i < dataLength; ++i) {
    final kv = key(data[i], i);
    final node = nodeByKeyValue[kv];
    if (node != null) {
      update[i] = node;
      node.setDatum<N>(data[i]);
      nodeByKeyValue.remove(kv);
    } else {
      enter[i] = D3EnterNode<N>(parent, data[i]);
    }
  }

  for (var i = 0; i < groupLength; ++i) {
    final node = group[i];
    if (node != null &&
        keyValues[i] != null &&
        identical(nodeByKeyValue[keyValues[i]], node)) {
      exit[i] = node;
    }
  }

  // Link enter._next
  var i1 = 0;
  for (var i0 = 0; i0 < dataLength; ++i0) {
    final previous = enter[i0];
    if (previous != null) {
      if (i0 >= i1) i1 = i0 + 1;
      D3Node? next;
      while (i1 < dataLength) {
        next = update[i1];
        if (next != null) break;
        ++i1;
      }
      previous.next = next;
    }
  }

  return (enter: enter, update: update, exit: exit);
}

/// Frozen baseline `order()` calling `compareDocumentPosition` unconditionally
/// and detaching before re-inserting.
void baselineOrder(List<D3Node?> group) {
  if (group.isEmpty) return;
  var i = group.length - 1;
  var next = group[i];
  while (--i >= 0) {
    final node = group[i];
    if (node != null) {
      if (next != null &&
          (node.compareDocumentPosition(next) ^ d3PositionFollowing) != 0) {
        next.parent?.insertBefore(node, next);
      }
      next = node;
    }
  }
}
