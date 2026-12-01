// Ported from d3-selection v3.0.0 src/selection/on.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/each.dart';
import 'package:flutter_d3_selection_port/src/selection/node.dart';

// DIVERGES(d3-selection): adapt-selection-native-scene, D3Node listener list.

typedef _TypeName = ({String type, String name});

List<_TypeName> _parseTypenames(String typenames) {
  final trimmed = typenames.trim();
  if (trimmed.isEmpty) return const <_TypeName>[];
  final out = <_TypeName>[];
  var start = 0;
  final len = trimmed.length;
  while (start < len) {
    while (start < len && trimmed.codeUnitAt(start) <= 32) {
      start++;
    }
    if (start >= len) break;
    var end = start;
    while (end < len && trimmed.codeUnitAt(end) > 32) {
      end++;
    }
    final token = trimmed.substring(start, end);
    final dot = token.indexOf('.');
    if (dot >= 0) {
      out.add((type: token.substring(0, dot), name: token.substring(dot + 1)));
    } else {
      out.add((type: token, name: ''));
    }
    start = end;
  }
  return out;
}

/// Returns the first listener matching [typename] registered on the first
/// non-null node in [groups], or `null` if none matches.
///
/// Ported from `selection_on` getter in
/// `d3-selection/src/selection/on.js:52-62`.
D3EventListener<D, T>? selectionGetOn<D, T>(
  List<List<D3Node?>> groups,
  String typename,
) {
  final node = selectionNode(groups);
  final on = node?.rawListeners;
  if (on == null || on.isEmpty) return null;
  final typenames = _parseTypenames(typename);
  for (var j = 0, m = on.length; j < m; ++j) {
    final o = on[j];
    for (var i = 0, n = typenames.length; i < n; ++i) {
      final t = typenames[i];
      if (t.type == o.type && t.name == o.name) {
        final orig = o.original;
        return orig is D3EventListener<D, T> ? orig : null;
      }
    }
  }
  return null;
}

void _removeOnNode(D3Node node, _TypeName typename) {
  final on = node.rawListeners;
  if (on == null) return;
  var write = 0;
  for (var j = 0, m = on.length; j < m; ++j) {
    final o = on[j];
    if ((typename.type.isEmpty || o.type == typename.type) &&
        o.name == typename.name) {
      continue;
    }
    on[write++] = o;
  }
  if (write == 0) {
    node.rawListeners = null;
  } else {
    on.length = write;
  }
}

void _addOnNode<D, T>(
  D3Node node,
  _TypeName typename,
  D3EventListener<D, T> listener,
  bool capture,
) {
  // Upstream: selection.on(".foo", listener) has no effect (empty event type).
  if (typename.type.isEmpty) return;

  void invoke(D3Node targetNode, D3Event<Object?> rawEvent) {
    final D3Event<T> typedEvent;
    if (rawEvent is D3Event<T>) {
      typedEvent = rawEvent;
    } else {
      typedEvent = D3Event<T>(
        rawEvent.type,
        bubbles: rawEvent.bubbles,
        cancelable: rawEvent.cancelable,
        detail: rawEvent.detail is T ? rawEvent.detail as T : null,
        target: rawEvent.target,
        currentTarget: rawEvent.currentTarget,
      );
    }
    listener(targetNode, typedEvent, readNodeDatum<D>(targetNode));
    if (!identical(typedEvent, rawEvent)) {
      if (typedEvent.defaultPrevented) rawEvent.preventDefault();
      if (typedEvent.propagationStopped) rawEvent.stopPropagation();
    }
  }

  final on = node.rawListeners;
  if (on != null) {
    for (var j = 0, m = on.length; j < m; ++j) {
      final o = on[j];
      if (o.type == typename.type && o.name == typename.name) {
        o
          ..capture = capture
          ..original = listener
          ..invoke = invoke;
        return;
      }
    }
    on.add(
      D3EventEntry(
        type: typename.type,
        name: typename.name,
        capture: capture,
        original: listener,
        invoke: invoke,
      ),
    );
  } else {
    node.rawListeners = <D3EventEntry>[
      D3EventEntry(
        type: typename.type,
        name: typename.name,
        capture: capture,
        original: listener,
        invoke: invoke,
      ),
    ];
  }
}

/// Adds or removes (when [listener] is `null`) namespaced event listeners on
/// every non-null node in [groups].
///
/// Ported from `selection_on` setter in
/// `d3-selection/src/selection/on.js:49-67`.
void selectionSetOn<D, T>(
  List<List<D3Node?>> groups,
  String typename,
  D3EventListener<D, T>? listener, {
  bool capture = false,
}) {
  final typenames = _parseTypenames(typename);
  for (var tIdx = 0; tIdx < typenames.length; ++tIdx) {
    final t = typenames[tIdx];
    for (var j = 0, m = groups.length; j < m; ++j) {
      final group = groups[j];
      for (var i = 0, n = group.length; i < n; ++i) {
        final node = group[i];
        if (node == null) continue;
        if (listener == null) {
          _removeOnNode(node, t);
        } else {
          _addOnNode<D, T>(node, t, listener, capture);
        }
      }
    }
  }
}
