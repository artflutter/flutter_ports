// Original code, not ported from d3-dispatch: frozen pre-optimization twin.
// The upstream fluent API returns this dispatcher.
// ignore_for_file: avoid_returning_this

/// A listener receiving one statically typed event payload.
typedef BaselineDispatchCallback<T> = void Function(T event);

/// Creates a dispatcher with distinct, non-empty [types].
BaselineDispatch<T> baselineDispatch<T>(Iterable<String> types) =>
    BaselineDispatch<T>(types);

/// Synchronous, ordered, namespaced event dispatch with typed payloads.
///
/// Use a record or a class for multiple arguments and `BaselineDispatch<void>`
/// with
/// `call('type', null)` for an event without a payload. Listener exceptions
/// propagate immediately and stop the current dispatch.
final class BaselineDispatch<T> {
  /// Creates a dispatcher. Invalid or duplicate types throw [ArgumentError].
  new(Iterable<String> types) : _types = {} {
    for (final type in types) {
      if (type.isEmpty ||
          _reserved.contains(type) ||
          _illegal.hasMatch(type) ||
          _types.containsKey(type)) {
        throw ArgumentError('illegal type: $type');
      }
      _types[type] = [];
    }
  }

  new _(this._types);

  final Map<String, List<_Listener<T>?>> _types;
  static final _illegal = RegExp(r'[\s.]');
  static final _spaces = RegExp(r'\s+');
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

  List<(String, String)> _parse(String typenames) {
    return [
      for (final token in typenames.trim().split(_spaces)) _parseOne(token),
    ];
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
  BaselineDispatch<T> on(
    String typename, [
    BaselineDispatchCallback<T>? callback,
  ]) {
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

  void _set(String type, String name, BaselineDispatchCallback<T>? callback) {
    var listeners = _types[type]!;
    for (var i = 0; i < listeners.length; i++) {
      if (listeners[i]?.name == name) {
        listeners[i] = null;
        listeners = [...listeners.take(i), ...listeners.skip(i + 1)];
        break;
      }
    }
    if (callback != null) listeners.add(_Listener(name, callback));
    _types[type] = listeners;
  }

  /// Returns the first matching listener, or null (also for namespace-only
  /// reads).
  BaselineDispatchCallback<T>? onGet(String typename) {
    for (final (type, name) in _parse(typename)) {
      if (type.isEmpty) continue;
      for (final listener in _types[type]!) {
        if (listener?.name == name) return listener!.callback;
      }
    }
    return null;
  }

  /// Removes the listeners selected by [typename], returning this dispatch.
  BaselineDispatch<T> onRemove(String typename) => on(typename);

  /// Creates an isolated copy retaining the same callback identities and order.
  BaselineDispatch<T> copy() => BaselineDispatch<T>._({
    for (final entry in _types.entries) entry.key: [...entry.value],
  });

  /// Invokes listeners of [type] in registration order with [event].
  ///
  /// Pending listeners removed or replaced during dispatch are suppressed.
  /// Newly added listeners wait until a subsequent (possibly nested) dispatch.
  /// Unknown types throw [ArgumentError].
  void call(String type, T event) {
    final listeners = _types[type];
    if (listeners == null) throw ArgumentError('unknown type: $type');
    final length = listeners.length;
    for (var i = 0; i < length; i++) {
      listeners[i]?.callback(event);
    }
  }

  /// Typed equivalent of [call]; no JavaScript context or argument array.
  void apply(String type, T event) => call(type, event);
}

final class _Listener<T>(
  final String name,
  final BaselineDispatchCallback<T> callback,
);
