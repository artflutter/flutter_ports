// Ported from d3-transition v3.0.1 src/transition/tween.js (ISC, Mike Bostock).

part of 'index.dart';

/// tween.js:3 `tweenRemove(id, name)`: copy-on-write removal of the tween
/// [name] of each schedule.
D3Transition<T> _tweenRemove<T>(D3Transition<T> transition, String name) {
  final id = transition.id;
  List<TransitionTween<T>>? tween0;
  late List<TransitionTween<T>> tween1;
  var first = true;
  for (final node in transition._group) {
    if (node == null) continue;
    final schedule = _set<T>(node, id);
    final tween = schedule.tween;

    // If this node shared tween with the previous node, just assign the
    // updated shared tween and we’re done! Otherwise, copy-on-write.
    if (first || !identical(tween, tween0)) {
      first = false;
      tween1 = tween0 = tween;
      for (var i = 0, n = tween.length; i < n; ++i) {
        if (tween[i].name == name) {
          tween1 = List<TransitionTween<T>>.unmodifiable(
            List<TransitionTween<T>>.of(tween)..removeAt(i),
          );
          break;
        }
      }
    }

    schedule.tween = tween1;
  }
  return transition;
}

/// tween.js:27 `tweenFunction(id, name, value)`: copy-on-write replacement
/// or addition of the tween [t] in each schedule.
D3Transition<T> _tweenFunction<T>(
  D3Transition<T> transition,
  TransitionTween<T> t,
) {
  final id = transition.id;
  final name = t.name;
  List<TransitionTween<T>>? tween0;
  late List<TransitionTween<T>> tween1;
  var first = true;
  for (final node in transition._group) {
    if (node == null) continue;
    final schedule = _set<T>(node, id);
    final tween = schedule.tween;

    // If this node shared tween with the previous node, just assign the
    // updated shared tween and we’re done! Otherwise, copy-on-write.
    if (first || !identical(tween, tween0)) {
      first = false;
      tween0 = tween;
      final copy = List<TransitionTween<T>>.of(tween);
      var i = 0;
      final n = copy.length;
      for (; i < n; ++i) {
        if (copy[i].name == name) {
          copy[i] = t;
          break;
        }
      }
      if (i == n) copy.add(t);
      tween1 = List<TransitionTween<T>>.unmodifiable(copy);
    }

    schedule.tween = tween1;
  }
  return transition;
}

/// tween.js:52 the default export with a value: sets or removes the tween.
D3Transition<T> _tween<T>(
  D3Transition<T> transition,
  String name,
  TweenFactory<T>? value,
) => value == null
    ? _tweenRemove(transition, name)
    : _tweenFunction(transition, TransitionTween<T>(name, value));

/// tween.js:57 the default export with no value: the factory of the tween
/// [name] of the first target.
TweenFactory<T>? _tweenGet<T>(D3Transition<T> transition, String name) {
  final tween = _get<T>(transition._first(), transition.id).tween;
  for (var i = 0, n = tween.length; i < n; ++i) {
    final t = tween[i];
    if (t.name == name) return t.value;
  }
  return null;
}

final class _Box<V>(final V value);

/// tween.js:73 `tweenValue(transition, name, value)`: the values of [value]
/// for each schedule, stored now, and their reader.
V Function(T target) _tweenValue<T, V>(
  D3Transition<T> transition,
  String name,
  TransitionValue<T, V> value,
) {
  final id = transition.id;
  final values = HashMap<_Schedule<T>, _Box<V>>.identity();
  final group = transition._group;
  for (var i = 0, n = group.length; i < n; ++i) {
    final node = group[i];
    if (node != null) values[_set<T>(node, id)] = _Box(value(node, i, group));
  }
  return (target) {
    if (target == null) throw ArgumentError.notNull('target');
    final box = values[_get<T>(target, id)];
    if (box == null) throw StateError('no value $name for the target');
    return box.value;
  };
}

/// The typed tween of `attr(name, value)` (attr.js:47-59): at the start,
/// no tween when the current value equals the end value.
D3Transition<T> _tweenOf<T, V>(
  D3Transition<T> transition,
  String name,
  V Function(T target) get,
  void Function(T target, V value) set,
  TransitionValue<T, V> to,
  V Function(double t) Function(V a, V b) interpolate,
) => _tweenFunction(
  transition,
  TransitionTween<T>(name, (target, index, targets) {
    final a = get(target);
    final b = to(target, index, targets);
    if (a == b) return null;
    final i = interpolate(a, b);
    return (t) => set(target, i(t));
  }),
);

D3Transition<T> _tweenDouble<T>(
  D3Transition<T> transition,
  String name,
  double Function(T target) get,
  void Function(T target, double value) set,
  TransitionValue<T, double> to,
) => _tweenFunction(
  transition,
  TransitionTween<T>(name, (target, index, targets) {
    final a = get(target);
    final b = to(target, index, targets);
    if (a == b) return null;
    return (t) => set(target, _number(a, b, t));
  }),
);

D3Transition<T> _tweenColor<T>(
  D3Transition<T> transition,
  String name,
  Color Function(T target) get,
  void Function(T target, Rgb value) set,
  TransitionValue<T, Color> to,
) => _tweenFunction(
  transition,
  TransitionTween<T>(name, (target, index, targets) {
    final a = get(target);
    final b = to(target, index, targets);
    if (a.formatRgb() == b.formatRgb()) return null;
    final i = _color(a, b);
    return (t) => set(target, i(t));
  }),
);

/// A tween with a flat channel (D3 ADR 0039): its factory gives the same
/// values, for `tweenGet` and for a schedule that reads it as a factory.
sealed class _FlatTween<T>(super.name, super.value) extends TransitionTween<T> {
  @override
  bool get _flat => true;
}

/// The tween of one item of a [Float64List].
final class _BufferTween<T>(
  super.name,
  super.value,
  final Float64List buffer,
  final TransitionValue<T, int> slot,
  final TransitionValue<T, double> to,
) extends _FlatTween<T>;

/// The tween of one packed ARGB item of a [Uint32List].
final class _ArgbTween<T>(
  super.name,
  super.value,
  final Uint32List buffer,
  final TransitionValue<T, int> slot,
  final TransitionValue<T, int> to,
) extends _FlatTween<T>;

D3Transition<T> _tweenBuffer<T>(
  D3Transition<T> transition,
  String name,
  Float64List buffer,
  TransitionValue<T, int> slot,
  TransitionValue<T, double> to,
) => _tweenFunction(
  transition,
  _BufferTween<T>(
    name,
    (target, index, targets) {
      final s = slot(target, index, targets);
      final a = buffer[s];
      final b = to(target, index, targets);
      if (a == b) return null;
      return (t) => buffer[s] = _number(a, b, t);
    },
    buffer,
    slot,
    to,
  ),
);

D3Transition<T> _tweenArgb<T>(
  D3Transition<T> transition,
  String name,
  Uint32List buffer,
  TransitionValue<T, int> slot,
  TransitionValue<T, int> to,
) => _tweenFunction(
  transition,
  _ArgbTween<T>(
    name,
    (target, index, targets) {
      final s = slot(target, index, targets);
      final a = buffer[s];
      final b = to(target, index, targets) & 0xFFFFFFFF;
      if (a == b) return null;
      return (t) => buffer[s] = _argb(a, b, t);
    },
    buffer,
    slot,
    to,
  ),
);
