// Ported from internmap v2.0.3 src/index.js (ISC, Mike Bostock).

/// Port of `src/index.js` of `internmap` 2.0.3 (D3 ADR 0017).
///
/// Provides statically typed [InternMap], [InternSet], and [InternValue] for
/// canonicalizing keys under a projection `I Function(K) key` (or `DateTime` /
/// `InternValue.valueOf()`) while retaining the first-inserted key and
/// preserving insertion order.
library;

import 'dart:collection';

/// Interface for value objects exposing a canonical key via [valueOf],
/// matching JavaScript's `valueOf()` protocol used by `internmap` v2.0.3.
// DIVERGES(d3-array): adapt-array-typed-api, typed InternValue<I> replaces
// dynamic JS value.valueOf() lookup.
abstract interface class InternValue<I>() {
  /// Returns the canonical key used by [InternMap.ofValues] and
  /// [InternSet.ofValues].
  I valueOf();
}

int _dateKey(DateTime value) => value.millisecondsSinceEpoch;
I _valueKey<T extends InternValue<I>, I>(T value) => value.valueOf();
T _identityKey<T>(T value) => value;

final class _InternEntry<K, V>(final K key, var V value);

final class _InternKeyIterator<K, V>(final Iterator<_InternEntry<K, V>> _inner)
    implements Iterator<K> {
  @override
  K get current => _inner.current.key;

  @override
  bool moveNext() => _inner.moveNext();
}

final class _InternKeyIterable<K, V, I>(final InternMap<K, V, I> _map)
    extends Iterable<K> {
  @override
  int get length => _map._entries.length;

  @override
  bool get isEmpty => _map._entries.isEmpty;

  @override
  bool get isNotEmpty => _map._entries.isNotEmpty;

  @override
  bool contains(Object? element) => _map.containsKey(element);

  @override
  Iterator<K> get iterator =>
      _InternKeyIterator<K, V>(_map._entries.values.iterator);

  @override
  List<K> toList({bool growable = true}) {
    final entries = _map._entries;
    final it = entries.values.iterator;
    return List<K>.generate(entries.length, (_) {
      it.moveNext();
      return it.current.key;
    }, growable: growable);
  }
}

/// A typed [Map] that canonicalizes keys using a projection `key` from `K` to
/// `I`, retaining the first `K` inserted for each canonical key `I` and
/// preserving insertion order.
// DIVERGES(d3-array): adapt-array-typed-api, generic InternMap<K, V, I> with
// typed canonicalizers replaces untyped JS Map subclass and keyof().
final class InternMap<K, V, I>({
  required I Function(K) key,
  Iterable<(K, V)>? entries,
}) extends MapBase<K, V> {
  /// Creates an [InternMap] canonicalizing keys with [key], optionally seeded
  /// with [entries].
  this {
    if (entries != null) {
      for (final (k, v) in entries) {
        this[k] = v;
      }
    }
  }

  /// Creates an [InternMap] that canonicalizes [DateTime] keys by
  /// [DateTime.millisecondsSinceEpoch] (matching JavaScript `Date.valueOf()`),
  /// so UTC and local instances representing the same instant share one entry.
  static InternMap<DateTime, V, int> dates<V>({
    Iterable<(DateTime, V)>? entries,
  }) => InternMap<DateTime, V, int>(key: _dateKey, entries: entries);

  /// Creates an [InternMap] that canonicalizes [InternValue] keys via
  /// [InternValue.valueOf].
  static InternMap<K, V, I> ofValues<K extends InternValue<I>, V, I>({
    Iterable<(K, V)>? entries,
  }) => InternMap<K, V, I>(key: _valueKey, entries: entries);

  /// Creates an [InternMap] that canonicalizes keys using the identity
  /// projection `(k) => k`.
  static InternMap<K, V, K> identity<K, V>({Iterable<(K, V)>? entries}) =>
      InternMap<K, V, K>(key: _identityKey, entries: entries);

  final I Function(K) _key = key;
  final Map<I, _InternEntry<K, V>> _entries = <I, _InternEntry<K, V>>{};

  static V _extractValue<K, V>(_InternEntry<K, V> entry) => entry.value;

  static MapEntry<K, V> _extractEntry<K, V>(_InternEntry<K, V> entry) =>
      MapEntry<K, V>(entry.key, entry.value);

  @override
  V? operator [](Object? key) {
    if (key is! K) return null;
    return _entries[_key(key)]?.value;
  }

  @override
  void operator []=(K key, V value) {
    final canonical = _key(key);
    final existing = _entries[canonical];
    if (existing != null) {
      existing.value = value;
    } else {
      _entries[canonical] = _InternEntry<K, V>(key, value);
    }
  }

  @override
  bool containsKey(Object? key) {
    if (key is! K) return false;
    return _entries.containsKey(_key(key));
  }

  @override
  bool containsValue(Object? value) {
    for (final entry in _entries.values) {
      if (entry.value == value) return true;
    }
    return false;
  }

  @override
  V? remove(Object? key) {
    if (key is! K) return null;
    return _entries.remove(_key(key))?.value;
  }

  @override
  void removeWhere(bool Function(K key, V value) test) {
    _entries.removeWhere((_, entry) => test(entry.key, entry.value));
  }

  @override
  V putIfAbsent(K key, V Function() ifAbsent) {
    final canonical = _key(key);
    final existing = _entries[canonical];
    if (existing != null) return existing.value;
    final value = ifAbsent();
    final after = _entries[canonical];
    if (after != null) {
      after.value = value;
    } else {
      _entries[canonical] = _InternEntry<K, V>(key, value);
    }
    return value;
  }

  @override
  V update(K key, V Function(V value) update, {V Function()? ifAbsent}) {
    final canonical = _key(key);
    final existing = _entries[canonical];
    if (existing != null) {
      final newValue = update(existing.value);
      existing.value = newValue;
      return newValue;
    }
    if (ifAbsent != null) {
      final newValue = ifAbsent();
      final after = _entries[canonical];
      if (after != null) {
        after.value = newValue;
      } else {
        _entries[canonical] = _InternEntry<K, V>(key, newValue);
      }
      return newValue;
    }
    throw ArgumentError.value(key, 'key', 'Key not in map.');
  }

  @override
  void updateAll(V Function(K key, V value) update) {
    for (final entry in _entries.values) {
      entry.value = update(entry.key, entry.value);
    }
  }

  @override
  void forEach(void Function(K key, V value) action) {
    for (final entry in _entries.values) {
      action(entry.key, entry.value);
    }
  }

  @override
  void clear() => _entries.clear();

  @override
  Iterable<K> get keys => _InternKeyIterable<K, V, I>(this);

  @override
  Iterable<V> get values => _entries.values.map(_extractValue);

  @override
  Iterable<MapEntry<K, V>> get entries => _entries.values.map(_extractEntry);

  @override
  int get length => _entries.length;

  @override
  bool get isEmpty => _entries.isEmpty;

  @override
  bool get isNotEmpty => _entries.isNotEmpty;
}

/// A typed [Set] that canonicalizes values using a projection `key` from `T` to
/// `I`, retaining the first `T` inserted for each canonical key `I` and
/// preserving insertion order.
// DIVERGES(d3-array): adapt-array-typed-api, generic InternSet<T, I> with
// typed canonicalizers replaces untyped JS Set subclass and keyof().
final class InternSet<T, I>({required I Function(T) key, Iterable<T>? values})
    extends SetBase<T> {
  /// Creates an [InternSet] canonicalizing elements with [key], optionally
  /// seeded with [values].
  this {
    if (values != null) {
      addAll(values);
    }
  }

  /// Creates an [InternSet] that canonicalizes [DateTime] values by
  /// [DateTime.millisecondsSinceEpoch] (matching JavaScript `Date.valueOf()`),
  /// so UTC and local instances representing the same instant share one entry.
  static InternSet<DateTime, int> dates({Iterable<DateTime>? values}) =>
      InternSet<DateTime, int>(key: _dateKey, values: values);

  /// Creates an [InternSet] that canonicalizes [InternValue] values via
  /// [InternValue.valueOf].
  static InternSet<T, I> ofValues<T extends InternValue<I>, I>({
    Iterable<T>? values,
  }) => InternSet<T, I>(key: _valueKey, values: values);

  /// Creates an [InternSet] that canonicalizes values using the identity
  /// projection `(v) => v`.
  static InternSet<T, T> identity<T>({Iterable<T>? values}) =>
      InternSet<T, T>(key: _identityKey, values: values);

  final I Function(T) _key = key;
  final Map<I, T> _intern = <I, T>{};

  @override
  bool add(T value) {
    final canonical = _key(value);
    if (_intern.containsKey(canonical)) return false;
    _intern[canonical] = value;
    return true;
  }

  @override
  bool contains(Object? element) {
    if (element is! T) return false;
    return _intern.containsKey(_key(element));
  }

  @override
  T? lookup(Object? element) {
    if (element is! T) return null;
    return _intern[_key(element)];
  }

  @override
  bool remove(Object? value) {
    if (value is! T) return false;
    final canonical = _key(value);
    final previousLength = _intern.length;
    _intern.remove(canonical);
    return _intern.length != previousLength;
  }

  @override
  void removeWhere(bool Function(T element) test) {
    _intern.removeWhere((_, value) => test(value));
  }

  @override
  void retainWhere(bool Function(T element) test) {
    _intern.removeWhere((_, value) => !test(value));
  }

  @override
  void forEach(void Function(T element) f) => _intern.values.forEach(f);

  @override
  void clear() => _intern.clear();

  @override
  Iterator<T> get iterator => _intern.values.iterator;

  @override
  int get length => _intern.length;

  @override
  bool get isEmpty => _intern.isEmpty;

  @override
  bool get isNotEmpty => _intern.isNotEmpty;

  @override
  Set<T> toSet() {
    final copy = InternSet<T, I>(key: _key);
    copy._intern.addAll(_intern);
    return copy;
  }
}
