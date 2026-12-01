// Ported from d3-selection v3.0.0 src/selection/join.js (ISC, Mike Bostock).

import 'package:flutter_d3_selection_port/src/selection/index.dart';

// DIVERGES(d3-selection): adapt-selection-typed-api, typed enter/update/exit.

/// Executes the General Update Pattern on [dataJoin]: appends or transforms
/// entering nodes, updates existing nodes, removes (or transforms) exiting
/// nodes, and returns the merged and reordered enter + update selection.
///
/// Ported from `selection_join` in `d3-selection/src/selection/join.js:1-15`.
D3Selection<D> selectionJoin<D>(
  D3DataJoin<D> dataJoin, {
  String? tag,
  D3Selection<D> Function(D3EnterSelection<D> enter)? enter,
  D3Selection<D>? Function(D3Selection<D> update)? update,
  void Function(D3Selection<D?> exit)? exit,
}) {
  if (enter == null && tag == null) {
    throw ArgumentError('Either `tag` or `enter` must be provided to join().');
  }
  final enterSel = dataJoin.enter();
  D3Selection<D>? updateSel = dataJoin.update();
  final exitSel = dataJoin.exit();

  final entered = enter != null ? enter(enterSel) : enterSel.append(tag!);

  if (update != null) {
    updateSel = update(updateSel);
  }

  if (exit == null) {
    exitSel.remove();
  } else {
    exit(exitSel);
  }

  return updateSel != null ? entered.merge(updateSel).order() : entered.order();
}
