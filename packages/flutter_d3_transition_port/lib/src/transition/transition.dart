// Ported from d3-transition v3.0.1 src/transition/transition.js (ISC, Mike Bostock).

part of 'index.dart';

/// transition.js:4 the default export: each target gets a schedule that
/// starts at the end of its schedule of [transition], with its duration and
/// its easing and no delay.
D3Transition<T> _transitionTransition<T>(D3Transition<T> transition) {
  final name = transition.name;
  final id0 = transition.id;
  final id1 = _newId();
  final group = transition._group;

  for (var i = 0, n = group.length; i < n; ++i) {
    final node = group[i];
    if (node != null) {
      final inherit = _get<T>(node, id0);
      _schedule(node, node, name, id1, i, group, (
        time: inherit.time + inherit.delay + inherit.duration,
        delay: 0,
        duration: inherit.duration,
        ease: inherit.ease,
      ));
    }
  }

  return D3Transition<T>._(group, name, id1);
}
