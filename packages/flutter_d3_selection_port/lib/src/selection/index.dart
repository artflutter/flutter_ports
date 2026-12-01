// Ported from d3-selection v3.0.0 src/selection/index.js (ISC, Mike Bostock).
// ignore_for_file: avoid_returning_this

import 'package:flutter_d3_selection_port/src/creator.dart';
import 'package:flutter_d3_selection_port/src/namespaces.dart';
import 'package:flutter_d3_selection_port/src/scene/d3_node.dart';
import 'package:flutter_d3_selection_port/src/selection/append.dart';
import 'package:flutter_d3_selection_port/src/selection/attr.dart';
import 'package:flutter_d3_selection_port/src/selection/call.dart';
import 'package:flutter_d3_selection_port/src/selection/classed.dart';
import 'package:flutter_d3_selection_port/src/selection/clone.dart';
import 'package:flutter_d3_selection_port/src/selection/data.dart';
import 'package:flutter_d3_selection_port/src/selection/datum.dart';
import 'package:flutter_d3_selection_port/src/selection/dispatch.dart';
import 'package:flutter_d3_selection_port/src/selection/each.dart';
import 'package:flutter_d3_selection_port/src/selection/empty.dart';
import 'package:flutter_d3_selection_port/src/selection/enter.dart';
import 'package:flutter_d3_selection_port/src/selection/exit.dart';
import 'package:flutter_d3_selection_port/src/selection/filter.dart';
import 'package:flutter_d3_selection_port/src/selection/insert.dart';
import 'package:flutter_d3_selection_port/src/selection/iterator.dart';
import 'package:flutter_d3_selection_port/src/selection/join.dart';
import 'package:flutter_d3_selection_port/src/selection/lower.dart';
import 'package:flutter_d3_selection_port/src/selection/merge.dart';
import 'package:flutter_d3_selection_port/src/selection/node.dart';
import 'package:flutter_d3_selection_port/src/selection/nodes.dart';
import 'package:flutter_d3_selection_port/src/selection/on.dart';
import 'package:flutter_d3_selection_port/src/selection/order.dart';
import 'package:flutter_d3_selection_port/src/selection/property.dart';
import 'package:flutter_d3_selection_port/src/selection/raise.dart';
import 'package:flutter_d3_selection_port/src/selection/remove.dart';
import 'package:flutter_d3_selection_port/src/selection/select.dart';
import 'package:flutter_d3_selection_port/src/selection/selectAll.dart';
import 'package:flutter_d3_selection_port/src/selection/selectChild.dart';
import 'package:flutter_d3_selection_port/src/selection/selectChildren.dart';
import 'package:flutter_d3_selection_port/src/selection/size.dart';
import 'package:flutter_d3_selection_port/src/selection/sort.dart';
import 'package:flutter_d3_selection_port/src/selection/style.dart';
import 'package:flutter_d3_selection_port/src/selection/text.dart';
import 'package:flutter_d3_selection_port/src/selector.dart';

// DIVERGES(d3-selection): adapt-selection-typed-api, generic Selection & Join.

/// Shared root parent list (single `null` element) for top-level selections.
///
/// Ported from `root` in `d3-selection/src/selection/index.js:36`.
const List<D3Node?> d3RootParents = <D3Node?>[null];

final D3Node _defaultRootElement = D3Node('html', namespace: xhtml);

/// Returns a single-element root selection (selecting `root` if supplied, or a
/// default detached HTML root node).
///
/// Ported from `selection` in `d3-selection/src/selection/index.js:43-45`.
D3Selection<Null> selection([D3Node? root]) =>
    D3Selection<Null>(<List<D3Node?>>[
      <D3Node?>[root ?? _defaultRootElement],
    ], d3RootParents);

/// A statically typed D3 selection over grouped [D3Node] elements bound to
/// data of type [D].
///
/// Ported from `Selection` in `d3-selection/src/selection/index.js:38-88`.
class D3Selection<D>(
  final List<List<D3Node?>> _groups,
  final List<D3Node?> _parents,
) {
  /// Creates a selection with [groups] and parallel [parents].
  this;

  /// The element groups backing this selection.
  List<List<D3Node?>> get groups => _groups;

  /// The parent container node for each group in [groups].
  List<D3Node?> get parents => _parents;

  /// Returns `this` (for selection/transition duck-type symmetry).
  D3Selection<D> selection() => this;

  // ---------------------------------------------------------------------------
  // Sub-selection & filtering
  // ---------------------------------------------------------------------------

  /// Selects the first descendant matching CSS [selector] for each element.
  D3Selection<D> select(String? selector) =>
      selectionSelect<D>(_groups, _parents, selector);

  /// Selects a node per element via [selector], propagating datum [D].
  D3Selection<D> selectBy(
    D3Node? Function(D3Node node, D datum, int index, List<D3Node?> group)
    selector,
  ) => selectionSelectBy<D>(_groups, _parents, selector);

  /// Selects all descendants matching CSS [selector] for each element.
  D3Selection<Null> selectAll(String? selector) =>
      selectionSelectAll<Null>(_groups, selector);

  /// Selects all descendants matching CSS [selector], typed with datum [C].
  D3Selection<C> selectAllAs<C>(String? selector) =>
      selectionSelectAll<C>(_groups, selector);

  /// Selects all nodes returned by [selector] for each element.
  D3Selection<Null> selectAllBy(
    Iterable<D3Node?>? Function(
      D3Node node,
      D datum,
      int index,
      List<D3Node?> group,
    )
    selector,
  ) => selectionSelectAllBy<D, Null>(_groups, selector);

  /// Selects all nodes returned by [selector] for each element, typed as [C].
  D3Selection<C> selectAllByAs<C>(
    Iterable<D3Node?>? Function(
      D3Node node,
      D datum,
      int index,
      List<D3Node?> group,
    )
    selector,
  ) => selectionSelectAllBy<D, C>(_groups, selector);

  /// Selects the first direct child matching optional CSS [selector].
  D3Selection<D> selectChild([String? selector]) =>
      selectionSelectChild<D>(_groups, _parents, selector);

  /// Selects the first direct child satisfying [match].
  D3Selection<D> selectChildBy(
    bool Function(D3Node child, int index, List<D3Node> children) match,
  ) => selectionSelectChildBy<D>(_groups, _parents, match);

  /// Selects all direct children matching optional CSS [selector].
  D3Selection<Null> selectChildren([String? selector]) =>
      selectionSelectChildren<D>(_groups, selector);

  /// Selects all direct children satisfying [match].
  D3Selection<Null> selectChildrenBy(
    bool Function(D3Node child, int index, List<D3Node> children) match,
  ) => selectionSelectChildrenBy<D>(_groups, match);

  /// Filters this selection to elements matching CSS [selector].
  D3Selection<D> filter(String selector) =>
      selectionFilter<D>(_groups, _parents, selector);

  /// Filters this selection to elements for which [match] returns `true`.
  D3Selection<D> filterBy(
    bool Function(D3Node node, D datum, int index, List<D3Node?> group) match,
  ) => selectionFilterBy<D>(_groups, _parents, match);

  // ---------------------------------------------------------------------------
  // Data binding & General Update Pattern
  // ---------------------------------------------------------------------------

  /// Returns all bound data of type [D] across non-null selected nodes.
  List<D> dataValues() => selectionDataValues<D>(_groups);

  /// Joins [values] with the selected elements using optional [key] (and
  /// optional [nodeKey] for existing nodes whose datum differs from [N]),
  /// returning a typed [D3DataJoin<N>].
  D3DataJoin<N> data<N>(
    List<N> values, {
    String Function(N datum, int index)? key,
    String Function(D3Node node, D datum, int index, List<D3Node?> group)?
    nodeKey,
  }) => selectionData<D, N>(
    _groups,
    _parents,
    values,
    key: key,
    nodeKey: nodeKey,
  );

  /// Joins per-group data computed from each group's parent node and parent
  /// datum [P], returning a typed [D3DataJoin<N>].
  D3DataJoin<N> dataBy<N, P>(
    List<N> Function(
      D3Node? parent,
      P? parentDatum,
      int groupIndex,
      List<D3Node?> parents,
    )
    values, {
    String Function(N datum, int index)? key,
    String Function(D3Node node, D datum, int index, List<D3Node?> group)?
    nodeKey,
  }) => selectionDataBy<D, N, P>(
    _groups,
    _parents,
    values,
    key: key,
    nodeKey: nodeKey,
  );

  /// Returns the enter selection (empty sparse placeholders unless called on a
  /// [D3DataJoin]).
  D3EnterSelection<D> enter() => selectionEnterEmpty<D>(_groups, _parents);

  /// Returns the exit selection (empty sparse slots unless called on a
  /// [D3DataJoin]).
  D3Selection<D?> exit() => selectionExitEmpty<D>(_groups, _parents);

  /// Merges this selection with [other], filling missing slots from [other].
  D3Selection<D> merge(D3Selection<D> other) =>
      selectionMerge<D>(_groups, _parents, other._groups);

  // ---------------------------------------------------------------------------
  // Ordering & tree mutations
  // ---------------------------------------------------------------------------

  /// Re-inserts elements into their parents so document order matches selection
  /// order.
  D3Selection<D> order() {
    selectionOrder(_groups);
    return this;
  }

  /// Returns a new selection sorted by [compare] (defaulting to ascending
  /// order) and reordered in the scene tree.
  D3Selection<D> sort([int Function(D a, D b)? compare]) =>
      selectionSort<D>(_groups, _parents, compare);

  /// Moves each selected element to be the last child of its parent.
  D3Selection<D> raise() {
    selectionRaise(_groups);
    return this;
  }

  /// Moves each selected element to be the first child of its parent.
  D3Selection<D> lower() {
    selectionLower(_groups);
    return this;
  }

  /// Appends a new child element of [name] to each selected element.
  D3Selection<D> append(String name) =>
      selectionAppend<D>(_groups, _parents, name);

  /// Appends the element created by [create] to each selected element.
  D3Selection<D> appendBy(
    D3Node Function(D3Node node, D datum, int index, List<D3Node?> group)
    create,
  ) => selectionAppendBy<D>(_groups, _parents, create);

  /// Inserts a new child element of [name] before optional CSS [before].
  D3Selection<D> insert(String name, [String? before]) =>
      selectionInsert<D>(_groups, _parents, name, before);

  /// Inserts the element created by [create] before optional [before].
  D3Selection<D> insertBy(
    D3Node Function(D3Node node, D datum, int index, List<D3Node?> group)
    create, [
    D3Node? Function(D3Node node, D datum, int index, List<D3Node?> group)?
    before,
  ]) => selectionInsertBy<D>(_groups, _parents, create, before);

  /// Removes every selected element from its parent container.
  D3Selection<D> remove() {
    selectionRemove(_groups);
    return this;
  }

  /// Clones each selected element (shallow or [deep]) immediately after itself.
  D3Selection<D> clone({bool deep = false}) =>
      D3Selection<D>(selectionCloneGroups(_groups, deep: deep), _parents);

  // ---------------------------------------------------------------------------
  // Attributes, styles, classes, text, properties & datum
  // ---------------------------------------------------------------------------

  /// Reads attribute [name] from the first non-null selected element.
  String? getAttr(String name) => selectionGetAttr(_groups, name);

  /// Sets (or removes if `null`) attribute [name] on all selected elements.
  D3Selection<D> attr(String name, String? value) {
    selectionSetAttr(_groups, name, value);
    return this;
  }

  /// Sets (or removes if `null`) attribute [name] per element via [value].
  D3Selection<D> attrBy(
    String name,
    String? Function(D3Node node, D datum, int index, List<D3Node?> group)
    value,
  ) {
    selectionSetAttrBy<D>(_groups, name, value);
    return this;
  }

  /// Reads inline style [name] from the first non-null selected element.
  String getStyle(String name) => selectionGetStyle(_groups, name);

  /// Sets (or removes if `null`) inline style [name] on all selected elements.
  D3Selection<D> style(String name, String? value, {String priority = ''}) {
    selectionSetStyle(_groups, name, value, priority);
    return this;
  }

  /// Sets (or removes if `null`) inline style [name] per element via [value].
  D3Selection<D> styleBy(
    String name,
    String? Function(D3Node node, D datum, int index, List<D3Node?> group)
    value, {
    String priority = '',
  }) {
    selectionSetStyleBy<D>(_groups, name, value, priority);
    return this;
  }

  /// Returns `true` iff the first selected element has all classes in [names].
  bool getClassed(String names) => selectionGetClassed(_groups, names);

  /// Adds (`value == true`) or removes (`value == false`) classes in [names].
  D3Selection<D> classed(String names, bool value) {
    selectionSetClassed(_groups, names, value);
    return this;
  }

  /// Adds or removes classes in [names] per element via [value].
  D3Selection<D> classedBy(
    String names,
    bool Function(D3Node node, D datum, int index, List<D3Node?> group) value,
  ) {
    selectionSetClassedBy<D>(_groups, names, value);
    return this;
  }

  /// Reads `textContent` from the first non-null selected element.
  String getText() => selectionGetText(_groups);

  /// Sets `textContent` on all selected elements (`''` when [value] is `null`).
  D3Selection<D> text(String? value) {
    selectionSetText(_groups, value);
    return this;
  }

  /// Sets `textContent` per element via [value].
  D3Selection<D> textBy(
    String? Function(D3Node node, D datum, int index, List<D3Node?> group)
    value,
  ) {
    selectionSetTextBy<D>(_groups, value);
    return this;
  }

  /// Reads typed property [name] from the first non-null selected element.
  T? getProperty<T>(String name) => selectionGetProperty<T>(_groups, name);

  /// Sets (or removes if `null`) typed property [name] on all selected nodes.
  D3Selection<D> property<T>(String name, T? value) {
    selectionSetProperty<T>(_groups, name, value);
    return this;
  }

  /// Sets (or removes if `null`) typed property [name] per element via [value].
  D3Selection<D> propertyBy<T>(
    String name,
    T? Function(D3Node node, D datum, int index, List<D3Node?> group) value,
  ) {
    selectionSetPropertyBy<D, T>(_groups, name, value);
    return this;
  }

  /// Reads the bound datum on the first non-null selected element.
  D? getDatum() => selectionGetDatum<D>(_groups);

  /// Sets constant datum [value] of type [N] on all selected elements.
  D3Selection<N> datum<N>(N value) {
    selectionSetDatum<N>(_groups, value);
    return D3Selection<N>(_groups, _parents);
  }

  /// Computes and sets datum of type [N] per element via [value].
  D3Selection<N> datumBy<N>(
    N Function(D3Node node, D datum, int index, List<D3Node?> group) value,
  ) {
    selectionSetDatumBy<D, N>(_groups, value);
    return D3Selection<N>(_groups, _parents);
  }

  /// Clears bound data from all selected elements.
  D3Selection<Null> clearDatum() {
    selectionClearDatum(_groups);
    return D3Selection<Null>(_groups, _parents);
  }

  // ---------------------------------------------------------------------------
  // Events
  // ---------------------------------------------------------------------------

  /// Returns the registered listener for [typename] on the first non-null node.
  D3EventListener<D, T>? getOn<T>(String typename) =>
      selectionGetOn<D, T>(_groups, typename);

  /// Adds or removes (when [listener] is `null`) event listener(s) for
  /// [typename] on all selected elements.
  D3Selection<D> on<T>(
    String typename,
    D3EventListener<D, T>? listener, {
    bool capture = false,
  }) {
    selectionSetOn<D, T>(_groups, typename, listener, capture: capture);
    return this;
  }

  /// Removes all listeners matching [typename] from all selected elements.
  D3Selection<D> off(String typename) {
    selectionSetOn<D, void>(_groups, typename, null);
    return this;
  }

  /// Dispatches a custom [D3Event<T>] of [type] to every selected element.
  D3Selection<D> dispatch<T>(
    String type, {
    bool bubbles = false,
    bool cancelable = false,
    T? detail,
  }) {
    selectionDispatch<T>(
      _groups,
      type,
      bubbles: bubbles,
      cancelable: cancelable,
      detail: detail,
    );
    return this;
  }

  /// Dispatches a custom [D3Event<T>] of [type] with per-element parameters.
  D3Selection<D> dispatchBy<T>(
    String type,
    D3EventInit<T> Function(
      D3Node node,
      D datum,
      int index,
      List<D3Node?> group,
    )
    params,
  ) {
    selectionDispatchBy<D, T>(_groups, type, params);
    return this;
  }

  // ---------------------------------------------------------------------------
  // Control flow & inspection
  // ---------------------------------------------------------------------------

  /// Invokes [callback] for every non-null selected element in order.
  D3Selection<D> each(
    void Function(D3Node node, D datum, int index, List<D3Node?> group)
    callback,
  ) {
    selectionEach<D>(_groups, callback);
    return this;
  }

  /// Invokes [callback] once with `this` and returns `this`.
  D3Selection<D> call(void Function(D3Selection<D> selection) callback) =>
      selectionCall<D3Selection<D>>(this, callback);

  /// Returns `true` if this selection contains no non-null elements.
  bool empty() => selectionEmpty(_groups);

  /// Returns the total count of non-null elements in this selection.
  int size() => selectionSize(_groups);

  /// Returns the first non-null element in this selection, or `null`.
  D3Node? node() => selectionNode(_groups);

  /// Returns a list of all non-null elements in traversal order.
  List<D3Node> nodes() => selectionNodes(_groups);

  /// Lazy iterable over all non-null elements in traversal order.
  Iterable<D3Node> get elements => selectionElements(_groups);
}

/// Result of `selection.data(...)`, extending [D3Selection<D>] (the update
/// selection) and exposing typed [enter], [update], [exit], and [join].
final class D3DataJoin<D>({
  required List<List<D3Node?>> groups,
  required List<D3Node?> parents,
  required final List<List<D3EnterNode<D>?>> _enterGroups,
  required final List<List<D3Node?>> _exitGroups,
}) extends D3Selection<D> {
  /// Creates a data join with update [groups], [parents], [enterGroups], and
  /// [exitGroups].
  this : super(groups, parents);

  /// Raw enter placeholder groups.
  List<List<D3EnterNode<D>?>> get enterGroups => _enterGroups;

  /// Raw exit node groups.
  List<List<D3Node?>> get exitGroups => _exitGroups;

  /// Returns the update selection (matched nodes with bound datum [D]).
  D3Selection<D> update() => D3Selection<D>(groups, parents);

  @override
  D3EnterSelection<D> enter() => D3EnterSelection<D>(_enterGroups, parents);

  @override
  D3Selection<D?> exit() => D3Selection<D?>(_exitGroups, parents);

  /// Executes the General Update Pattern, returning the merged and reordered
  /// enter + update selection.
  ///
  /// Provide either [tag] (e.g. `join(tag: 'rect')`) or an [enter] callback
  /// (`join(enter: (e) => e.append('rect'), update: ..., exit: ...)`).
  /// When [exit] is omitted, exiting elements are automatically removed.
  D3Selection<D> join({
    String? tag,
    D3Selection<D> Function(D3EnterSelection<D> enter)? enter,
    D3Selection<D>? Function(D3Selection<D> update)? update,
    void Function(D3Selection<D?> exit)? exit,
  }) => selectionJoin<D>(
    this,
    tag: tag,
    enter: enter,
    update: update,
    exit: exit,
  );

  /// Shorthand for `join(tag: tag)`.
  D3Selection<D> joinTag(String tag) => join(tag: tag);
}

/// Typed enter selection holding [D3EnterNode] placeholders for unbound data.
final class D3EnterSelection<D>(
  final List<List<D3EnterNode<D>?>> _groups,
  final List<D3Node?> _parents,
) {
  /// Creates an enter selection with [groups] and parallel [parents].
  this;

  /// The placeholder groups backing this enter selection.
  List<List<D3EnterNode<D>?>> get groups => _groups;

  /// The parent container node for each group in [groups].
  List<D3Node?> get parents => _parents;

  /// Materializes each enter placeholder by creating an element of [name],
  /// binding its datum [D], and inserting it into its parent before `next`.
  D3Selection<D> append(String name) {
    final createFn = creator(name);
    return selectBy((enterNode, _, _, _) {
      final created = createFn(enterNode.parent);
      return enterNode.appendChild(created);
    });
  }

  /// Materializes each enter placeholder using [create] and inserting before
  /// `next`.
  D3Selection<D> appendBy(
    D3Node Function(
      D3EnterNode<D> enterNode,
      D datum,
      int index,
      List<D3EnterNode<D>?> group,
    )
    create,
  ) => selectBy(
    (enterNode, d, i, group) =>
        enterNode.appendChild(create(enterNode, d, i, group)),
  );

  /// Materializes each enter placeholder by inserting an element of [name]
  /// before the first child matching [before] (or at the end if `null`).
  D3Selection<D> insert(String name, [String? before]) {
    final createFn = creator(name);
    final selectBefore = before == null ? null : selector(before);
    return selectBy((enterNode, _, _, _) {
      final created = createFn(enterNode.parent);
      final ref = selectBefore != null && enterNode.parent != null
          ? selectBefore(enterNode.parent!)
          : null;
      return enterNode.insertBefore(created, ref);
    });
  }

  /// Materializes each enter placeholder using [create] and optional [before].
  D3Selection<D> insertBy(
    D3Node Function(
      D3EnterNode<D> enterNode,
      D datum,
      int index,
      List<D3EnterNode<D>?> group,
    )
    create, [
    D3Node? Function(
      D3EnterNode<D> enterNode,
      D datum,
      int index,
      List<D3EnterNode<D>?> group,
    )?
    before,
  ]) => selectBy(
    (enterNode, d, i, group) => enterNode.insertBefore(
      create(enterNode, d, i, group),
      before?.call(enterNode, d, i, group),
    ),
  );

  /// Maps each enter placeholder to a materialized [D3Node], copying its datum.
  D3Selection<D> selectBy(
    D3Node? Function(
      D3EnterNode<D> enterNode,
      D datum,
      int index,
      List<D3EnterNode<D>?> group,
    )
    selector,
  ) {
    final m = _groups.length;
    final subgroups = List<List<D3Node?>>.generate(m, (j) {
      final group = _groups[j];
      final n = group.length;
      final subgroup = List<D3Node?>.filled(n, null);
      for (var i = 0; i < n; ++i) {
        final enterNode = group[i];
        if (enterNode == null) continue;
        final subnode = selector(enterNode, enterNode.datum, i, group);
        if (subnode != null) {
          subnode.setDatum<D>(enterNode.datum);
          subgroup[i] = subnode;
        }
      }
      return subgroup;
    });
    return D3Selection<D>(subgroups, _parents);
  }

  /// Filters entering placeholders by [match].
  D3EnterSelection<D> filterBy(
    bool Function(
      D3EnterNode<D> enterNode,
      D datum,
      int index,
      List<D3EnterNode<D>?> group,
    )
    match,
  ) {
    final m = _groups.length;
    final subgroups = List<List<D3EnterNode<D>?>>.generate(m, (j) {
      final group = _groups[j];
      final subgroup = <D3EnterNode<D>?>[];
      for (var i = 0, n = group.length; i < n; ++i) {
        final enterNode = group[i];
        if (enterNode != null && match(enterNode, enterNode.datum, i, group)) {
          subgroup.add(enterNode);
        }
      }
      return subgroup;
    });
    return D3EnterSelection<D>(subgroups, _parents);
  }

  /// Invokes [callback] for each entering placeholder in order.
  D3EnterSelection<D> each(
    void Function(
      D3EnterNode<D> enterNode,
      D datum,
      int index,
      List<D3EnterNode<D>?> group,
    )
    callback,
  ) {
    for (var j = 0, m = _groups.length; j < m; ++j) {
      final group = _groups[j];
      for (var i = 0, n = group.length; i < n; ++i) {
        final enterNode = group[i];
        if (enterNode != null) {
          callback(enterNode, enterNode.datum, i, group);
        }
      }
    }
    return this;
  }

  /// Invokes [callback] once with `this` and returns `this`.
  D3EnterSelection<D> call(
    void Function(D3EnterSelection<D> selection) callback,
  ) => selectionCall<D3EnterSelection<D>>(this, callback);

  /// Returns `true` if there are no entering placeholders.
  bool empty() => selectionEmpty(_groups);

  /// Returns the count of entering placeholders.
  int size() => selectionSize(_groups);

  /// Returns the first entering placeholder, or `null`.
  D3EnterNode<D>? node() => selectionNode(_groups);

  /// Returns all entering placeholders in order.
  List<D3EnterNode<D>> nodes() => selectionNodes(_groups);

  /// Returns all entering data values in order.
  List<D> dataValues() => [for (final e in elements) e.datum];

  /// Lazy iterable over all entering placeholders.
  Iterable<D3EnterNode<D>> get elements => selectionElements(_groups);
}
