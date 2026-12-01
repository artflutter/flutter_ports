// Ported from d3-selection v3.0.0 src/local.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';

// DIVERGES(d3-selection): adapt-selection-typed-api, generic D3Local<T>.

int _nextLocalId = 0;

/// Declares a new typed local variable scoped to [D3Node] instances.
///
/// Ported from `local` in `d3-selection/src/local.js:3-5`.
D3Local<T> local<T>() => D3Local<T>();

/// A node-scoped, ancestor-inheriting local variable of type [T].
///
/// Ported from `Local` in `d3-selection/src/local.js:7-28`.
final class D3Local<T>() {
  /// Creates a new unique local variable key.
  this : _key = ++_nextLocalId {
    _id = '@${_key.toRadixString(36)}';
  }

  final int _key;
  late final String _id;

  /// Returns the value of this local on [node], or on the nearest ancestor of
  /// [node] that defines it, or `null` if undefined on all ancestors.
  T? get(D3Node node) {
    D3Node? cur = node;
    while (cur != null) {
      if (cur.hasLocalKey(_key)) {
        final raw = cur.getLocalRaw(_key);
        return raw is T ? raw : null;
      }
      cur = cur.parent;
    }
    return null;
  }

  /// Sets the value of this local on [node] to [value] and returns [value].
  T set(D3Node node, T value) {
    node.setLocalRaw(_key, value);
    return value;
  }

  /// Removes this local's value from [node] (if defined directly on [node]) and
  /// returns `true` if a value was removed.
  bool remove(D3Node node) => node.removeLocalRaw(_key);

  @override
  String toString() => _id;
}
