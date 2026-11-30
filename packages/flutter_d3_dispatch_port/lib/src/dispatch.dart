// Ported from d3-dispatch v3.0.1 src/dispatch.js (ISC, Mike Bostock).
// The upstream fluent API returns this dispatcher.
// ignore_for_file: avoid_returning_this

/// A listener receiving one statically typed event payload.
typedef DispatchCallback<T> = void Function(T event);

/// Creates a dispatcher with distinct, non-empty [types].
Dispatch<T> dispatch<T>(Iterable<String> types) => Dispatch<T>(types);

// DIVERGES(d3-dispatch): adapt-dispatch-typed-api, typed payload.
/// Synchronous, ordered, namespaced event dispatch with typed payloads.
///
/// Use a record or a class for multiple arguments and `Dispatch<void>` with
/// `call('type', null)` for an event without a payload. Listener exceptions
/// propagate immediately and stop the current dispatch.
final class Dispatch<T> {
  /// Creates a dispatcher. Invalid or duplicate types throw [ArgumentError].
  new(Iterable<String> types) : _types = {} {
    for (final type in types) {
      if (type.isEmpty ||
          _reserved.contains(type) ||
          !_plain(type) ||
          _types.containsKey(type)) {
        throw ArgumentError('illegal type: $type');
      }
      _types[type] = _Listeners<T>([]);
    }
  }

  new _(this._types);

  final Map<String, _Listeners<T>> _types;
  static const _reserved = {
    '__proto__',
    'constructor',
    'hasOwnProperty',
    'isPrototypeOf',
    'propertyIsEnumerable',
    'toLocaleString',
    'toString',
    'valueOf',
    '__defineGetter__',
    '__defineSetter__',
    '__lookupGetter__',
    '__lookupSetter__',
  };

  // DIVERGES(d3-dispatch): adapt-dispatch-fast-forms, direct lookup.
  static bool _space(int c) =>
      c == 32 ||
      (c >= 9 && c <= 13) ||
      c == 160 ||
      c == 0x1680 ||
      (c >= 0x2000 && c <= 0x200a) ||
      c == 0x2028 ||
      c == 0x2029 ||
      c == 0x202f ||
      c == 0x205f ||
      c == 0x3000 ||
      c == 0xfeff;

  static bool _plain(String value) {
    for (var i = 0; i < value.length; i++) {
      final c = value.codeUnitAt(i);
      if (c == 46 || _space(c)) return false;
    }
    return value.isNotEmpty;
  }

  List<(String, String)> _parse(String typenames) {
    final result = <(String, String)>[];
    var start = 0;
    for (var i = 0; i <= typenames.length; i++) {
      if (i == typenames.length || _space(typenames.codeUnitAt(i))) {
        if (i > start) result.add(_parseOne(typenames.substring(start, i)));
        start = i + 1;
      }
    }
    // Upstream treats an empty typename as the unnamed namespace.
    if (result.isEmpty) result.add(('', ''));
    return result;
  }

  (String, String) _parseOne(String token) {
    final dot = token.indexOf('.');
    final type = dot < 0 ? token : token.substring(0, dot);
    final name = dot < 0 ? '' : token.substring(dot + 1);
    if (type.isNotEmpty && !_types.containsKey(type)) {
      throw ArgumentError('unknown type: $type');
    }
    return (type, name);
  }

  /// Sets listeners for whitespace-separated typenames, returning this
  /// dispatch.
  ///
  /// A null or omitted callback removes listeners. A namespace alone, such as
  /// `.ui`, removes that namespace from all types; setting it has no effect.
  /// All typenames are validated before any listeners change.
  Dispatch<T> on(String typename, [DispatchCallback<T>? callback]) {
    if (_plain(typename)) {
      final listeners = _types[typename];
      if (listeners == null) throw ArgumentError('unknown type: $typename');
      _set(typename, '', callback);
      return this;
    }
    for (final (type, name) in _parse(typename)) {
      if (type.isNotEmpty) {
        _set(type, name, callback);
      } else if (callback == null) {
        for (final type in _types.keys) {
          _set(type, name, null);
        }
      }
    }
    return this;
  }

  // DIVERGES(d3-dispatch): adapt-dispatch-fast-forms, active removal.
  void _set(String type, String name, DispatchCallback<T>? callback) {
    var storage = _types[type]!;
    var listeners = storage.items;
    for (var i = 0; i < listeners.length; i++) {
      if (listeners[i]?.name == name) {
        if (storage.active != 0) {
          // Suppress this slot in the active snapshot, then detach its storage.
          listeners[i] = null;
          final next = <_Listener<T>?>[];
          for (var j = 0; j < listeners.length; j++) {
            if (j != i) next.add(listeners[j]);
          }
          storage = _Listeners(next);
          _types[type] = storage;
          listeners = next;
        } else {
          listeners.removeAt(i);
        }
        break;
      }
    }
    // Appending preserves upstream nested-dispatch semantics; invocation pins
    // length, so this cannot extend an already-running invocation.
    if (callback != null) listeners.add(_Listener(name, callback));
  }

  DispatchCallback<T>? _get(_Listeners<T> storage, String name) {
    final listeners = storage.items;
    for (var i = 0; i < listeners.length; i++) {
      final listener = listeners[i];
      if (listener?.name == name) return listener!.callback;
    }
    return null;
  }

  /// Returns the first matching listener, or null (also for namespace-only
  /// reads).
  DispatchCallback<T>? onGet(String typename) {
    if (_plain(typename)) {
      final listeners = _types[typename];
      if (listeners == null) throw ArgumentError('unknown type: $typename');
      return _get(listeners, '');
    }
    for (final (type, name) in _parse(typename)) {
      if (type.isEmpty) continue;
      final callback = _get(_types[type]!, name);
      if (callback != null) return callback;
    }
    return null;
  }

  /// Removes the listeners selected by [typename], returning this dispatch.
  Dispatch<T> onRemove(String typename) => on(typename);

  /// Creates an isolated copy retaining the same callback identities and order.
  Dispatch<T> copy() => Dispatch<T>._({
    for (final entry in _types.entries)
      entry.key: _Listeners(List.of(entry.value.items)),
  });

  /// Invokes listeners of [type] in registration order with [event].
  ///
  /// Pending listeners removed or replaced during dispatch are suppressed.
  /// Newly added listeners wait until a subsequent (possibly nested) dispatch.
  /// Unknown types throw [ArgumentError].
  void call(String type, T event) {
    final storage = _types[type];
    if (storage == null) throw ArgumentError('unknown type: $type');
    final listeners = storage.items;
    final length = listeners.length;
    storage.active++;
    try {
      for (var i = 0; i < length; i++) {
        listeners[i]?.callback(event);
      }
    } finally {
      storage.active--;
    }
  }

  /// Typed equivalent of [call]; no JavaScript context or argument array.
  void apply(String type, T event) => call(type, event);
}

final class _Listener<T>(final String name, final DispatchCallback<T> callback);

final class _Listeners<T>(final List<_Listener<T>?> items) {
  int active = 0;
}
