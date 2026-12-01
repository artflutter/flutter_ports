// Ported from d3-transition v3.0.1 src/transition/filter.js (ISC, Mike Bostock).

part of 'index.dart';

/// filter.js:4 the default export. A selector string has no Dart form: the
/// match is a function.
D3Transition<T> _filter<T>(
  D3Transition<T> transition,
  TransitionValue<T, bool> match,
) {
  final group = transition._group;
  final subgroup = <T>[];
  for (var i = 0, n = group.length; i < n; ++i) {
    final node = group[i];
    if (node != null && match(node, i, group)) subgroup.add(node);
  }
  return D3Transition<T>._(
    List<T>.unmodifiable(subgroup),
    transition.name,
    transition.id,
  );
}
