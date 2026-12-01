// Original code, not ported from d3-selection: virtual scene tree D3Node.

import 'dart:collection';

import 'package:flutter_d3_selection_port/src/namespaces.dart';
import 'package:flutter_d3_selection_port/src/scene/css_selector.dart';

/// Optional 2D bounding rectangle for DOM-free pointer math on a [D3Node].
final class const D3Bounds({
  /// Left edge in viewport / canvas coordinates.
  required final double left,

  /// Top edge in viewport / canvas coordinates.
  required final double top,

  /// Width in logical pixels.
  required final double width,

  /// Height in logical pixels.
  required final double height,

  /// Border/inset left offset (matching DOM `clientLeft`).
  final double clientLeft = 0,

  /// Border/inset top offset (matching DOM `clientTop`).
  final double clientTop = 0,
}) {
  /// Creates a bounding box in parent / canvas coordinates.
  this;
}

/// Initialization options for dispatching a [D3Event].
final class const D3EventInit<T>({
  /// Whether the event bubbles up through ancestor [D3Node.parent] links.
  final bool bubbles = false,

  /// Whether [D3Event.preventDefault] marks the event prevented.
  final bool cancelable = false,

  /// Optional typed event payload.
  final T? detail,
}) {
  /// Creates event initialization parameters.
  this;
}

/// A typed custom event dispatched on a [D3Node].
final class D3Event<T>(
  /// The event type name (without any `.namespace` suffix).
  final String type, {

  /// Whether the event bubbles up through ancestor [D3Node.parent] links.
  final bool bubbles = false,

  /// Whether [preventDefault] can cancel this event.
  final bool cancelable = false,

  /// Optional typed event payload.
  final T? detail,

  /// The node on which the event was originally dispatched.
  var D3Node? target,

  /// The node whose listener is currently executing.
  var D3Node? currentTarget,
}) {
  /// Creates an event of [type].
  this;

  bool _defaultPrevented = false;
  bool _propagationStopped = false;

  /// Whether [preventDefault] was called on a cancelable event.
  bool get defaultPrevented => _defaultPrevented;

  /// Whether [stopPropagation] was called.
  bool get propagationStopped => _propagationStopped;

  /// Marks this event as prevented if [cancelable] is `true`.
  void preventDefault() {
    if (cancelable) _defaultPrevented = true;
  }

  /// Stops further bubbling or capture propagation of this event.
  void stopPropagation() {
    _propagationStopped = true;
  }
}

/// Typed event listener callback invoked by `D3Selection.on` and
/// `D3Node.dispatchEvent`.
typedef D3EventListener<D, T> = void Function(
  D3Node node,
  D3Event<T> event,
  D datum,
);

/// Internal stored listener entry on a [D3Node].
final class D3EventEntry({
  /// Event type (e.g. `'click'`).
  required final String type,

  /// Optional listener namespace (e.g. `'foo'` for `'click.foo'`, or `''`).
  required final String name,

  /// Whether registered for capture phase.
  required var bool capture,

  /// The original listener function for equality / `getOn` retrieval.
  required var Function original,

  /// Typed invoker closing over `<D, T>`.
  required var void Function(D3Node node, D3Event<Object?> event) invoke,
}) {
  /// Creates a listener entry.
  this;
}

/// Bit flag: nodes are in disconnected trees.
const int d3PositionDisconnected = 1;

/// Bit flag: other node precedes this node.
const int d3PositionPreceding = 2;

/// Bit flag: other node follows this node.
const int d3PositionFollowing = 4;

/// Bit flag: other node contains this node.
const int d3PositionContains = 8;

/// Bit flag: other node is contained by this node.
const int d3PositionContainedBy = 16;

/// A lightweight, pure-Dart retained-mode virtual scene node (D3 ADR 0040).
///
/// Replaces browser DOM `Element` nodes so `d3-selection` data joins, CSS
/// selectors, XML namespaces, scoped `D3Local<T>`, and namespaced events run
/// natively on VM, AOT, JavaScript, and WebAssembly and render directly on
/// Flutter's `Canvas` via `D3ScenePainter`.
final class D3Node(
  String tag, {
  String? namespace,
  String? id,
  Iterable<String>? classes,
  Map<String, String>? attributes,
  Map<String, String>? styles,
  String textContent = '',

  /// Optional local bounding rect for `pointer()` coordinate calculations.
  var D3Bounds? bounds,
}) {
  /// Creates a scene node with [tag] and optional [namespace] (defaults to
  /// [xhtml], or SVG when [tag] is `'svg'` and [namespace] is omitted).
  this {
    if (id != null) setAttribute('id', id);
    if (classes != null) {
      for (final c in classes) {
        if (c.isNotEmpty) addClass(c);
      }
    }
    if (attributes != null) {
      attributes.forEach(setAttribute);
    }
    if (styles != null) {
      styles.forEach(setStyle);
    }
  }

  /// Creates an SVG-namespaced node (`http://www.w3.org/2000/svg`).
  factory svg([String tag = 'svg', Map<String, String>? attributes]) =>
      D3Node(tag, namespace: namespaces['svg'], attributes: attributes);

  /// Creates an XHTML-namespaced node (`http://www.w3.org/1999/xhtml`).
  factory html(String tag, {String? id, String? className}) {
    final node = D3Node(tag, namespace: xhtml, id: id);
    if (className != null && className.isNotEmpty) {
      node.setAttribute('class', className);
    }
    return node;
  }

  /// Local element tag name (lowercase for XHTML, preserved for SVG/custom).
  final String tag =
      (namespace ?? (tag == 'svg' ? namespaces['svg']! : xhtml)) == xhtml
      ? tag.toLowerCase()
      : tag;

  /// XML namespace URI (e.g. [xhtml] or `http://www.w3.org/2000/svg`).
  final String namespace =
      namespace ?? (tag == 'svg' ? namespaces['svg']! : xhtml);

  /// DOM-compatible `tagName` (uppercase for XHTML, exact for SVG/custom).
  String get tagName => namespace == xhtml ? tag.toUpperCase() : tag;

  /// DOM-compatible alias for [namespace].
  String get namespaceUri => namespace;

  D3Node? _parent;
  List<D3Node>? _children;
  int _indexInParent = -1;

  // Compact lazily allocated storage (DIVERGES: adapt-selection-fast-forms).
  String? _id;
  Map<String, String>? _attributes;
  Map<String, Map<String, String>>? _nsAttributes;
  Map<String, String>? _styles;
  Map<String, String>? _stylePriorities;
  List<String>? _classes;
  Map<String, Object?>? _properties;
  Map<int, Object?>? _locals;

  /// Internal listener list for `on.dart`.
  List<D3EventEntry>? rawListeners;

  String _text = textContent;
  Object? _datum;
  bool _hasDatum = false;
  bool _hasClassAttr = false;
  bool _classDirty = false;

  int _revision = 0;
  int _treeRevision = 0;

  /// Monotonically increasing revision bumped on local visual mutations
  /// (`attr`, `style`, `class`, `text`, `datum`).
  int get revision => _revision;

  /// Monotonically increasing revision bumped on any mutation inside this
  /// node's subtree (used by `D3ScenePainter.shouldRepaint`).
  int get treeRevision => _treeRevision;

  @pragma('vm:prefer-inline')
  void _bumpRevision() {
    _revision++;
    _bumpTreeRevision();
  }

  /// Marks this node's subtree revision dirty (called once per batch mutation).
  @pragma('vm:prefer-inline')
  void bumpTreeRevision() => _bumpTreeRevision();

  @pragma('vm:prefer-inline')
  void _bumpTreeRevision() {
    D3Node? cur = this;
    while (cur != null) {
      cur._treeRevision++;
      cur = cur._parent;
    }
  }

  // ---------------------------------------------------------------------------
  // Datum storage
  // ---------------------------------------------------------------------------

  /// Whether a datum has been explicitly bound to this node.
  bool get hasDatum => _hasDatum;

  /// The currently bound datum (or `null` if unbound).
  Object? get datum => _datum;

  /// Sets the bound datum on this node.
  set datum(Object? value) {
    _datum = value;
    _hasDatum = true;
    _bumpRevision();
  }

  /// Returns the bound datum typed as [D], or `null` if unbound or not of type
  /// [D].
  @pragma('vm:prefer-inline')
  D? datumAs<D>() => _hasDatum && _datum is D ? _datum as D : null;

  /// Binds [value] of type [D] onto this node.
  @pragma('vm:prefer-inline')
  void setDatum<D>(D value) {
    _datum = value;
    _hasDatum = true;
    _bumpRevision();
  }

  /// Binds [value] of type [D] without walking ancestor revisions (call
  /// [bumpTreeRevision] once on the parent after a batch join).
  @pragma('vm:prefer-inline')
  void setDatumQuiet<D>(D value) {
    _datum = value;
    _hasDatum = true;
    _revision++;
  }

  /// Removes any bound datum from this node.
  void clearDatum() {
    _datum = null;
    _hasDatum = false;
    _bumpRevision();
  }

  // ---------------------------------------------------------------------------
  // ID & Classes (synced lazily with attributes)
  // ---------------------------------------------------------------------------

  /// The node's `id` attribute, or `null` if unset.
  String? get id => _id;

  /// Sets or clears the node's `id` attribute.
  set id(String? value) {
    if (value == null) {
      removeAttribute('id');
    } else {
      setAttribute('id', value);
    }
  }

  /// Unmodifiable view of the node's CSS class names.
  Set<String> get classes => _classes == null || _classes!.isEmpty
      ? const <String>{}
      : UnmodifiableSetView<String>(LinkedHashSet<String>.of(_classes!));

  /// Returns `true` if this node has CSS class [name].
  @pragma('vm:prefer-inline')
  bool hasClass(String name) {
    final list = _classes;
    if (list == null) return false;
    for (var i = 0; i < list.length; i++) {
      if (list[i] == name) return true;
    }
    return false;
  }

  /// Adds CSS class [name] if not already present.
  void addClass(String name) {
    if (name.isEmpty) return;
    final list = _classes ??= <String>[];
    for (var i = 0; i < list.length; i++) {
      if (list[i] == name) return;
    }
    list.add(name);
    _hasClassAttr = true;
    _classDirty = true;
    _bumpRevision();
  }

  /// Removes CSS class [name] if present.
  void removeClass(String name) {
    final list = _classes;
    if (list == null) return;
    final idx = list.indexOf(name);
    if (idx < 0) return;
    list.removeAt(idx);
    _hasClassAttr = true;
    _classDirty = true;
    _bumpRevision();
  }

  void _flushClassAttr() {
    if (!_classDirty) return;
    _classDirty = false;
    final list = _classes;
    (_attributes ??= <String, String>{})['class'] = list == null || list.isEmpty
        ? ''
        : list.join(' ');
  }

  void _syncClassesFromAttribute(String? value) {
    if (value == null || value.isEmpty) {
      _classes = null;
      return;
    }
    final parsed = <String>[];
    var start = 0;
    final len = value.length;
    while (start < len) {
      while (start < len && value.codeUnitAt(start) <= 32) {
        start++;
      }
      if (start >= len) break;
      var end = start;
      while (end < len && value.codeUnitAt(end) > 32) {
        end++;
      }
      final token = value.substring(start, end);
      if (!parsed.contains(token)) parsed.add(token);
      start = end;
    }
    _classes = parsed.isEmpty ? null : parsed;
  }

  // ---------------------------------------------------------------------------
  // Attributes (standard & namespaced)
  // ---------------------------------------------------------------------------

  /// Read-only view of all non-namespaced attributes on this node.
  Map<String, String> get attributes {
    if (_classDirty) _flushClassAttr();
    return _attributes == null
        ? const <String, String>{}
        : UnmodifiableMapView<String, String>(_attributes!);
  }

  /// Returns the attribute value for [name], or `null` if absent.
  @pragma('vm:prefer-inline')
  String? getAttribute(String name) {
    if (name == 'id') return _id;
    if (name == 'class') {
      if (!_hasClassAttr) return null;
      if (_classDirty) _flushClassAttr();
    }
    return _attributes?[name];
  }

  /// Returns `true` if attribute [name] is present.
  bool hasAttribute(String name) {
    if (name == 'id') return _id != null;
    if (name == 'class') return _hasClassAttr;
    return _attributes?.containsKey(name) ?? false;
  }

  /// Sets attribute [name] to [value].
  void setAttribute(String name, String value) {
    if (name == 'class') {
      final map = _attributes ??= <String, String>{};
      if (!_classDirty && _hasClassAttr && map['class'] == value) return;
      map['class'] = value;
      _hasClassAttr = true;
      _classDirty = false;
      _syncClassesFromAttribute(value);
      _bumpRevision();
      return;
    }
    final map = _attributes ??= <String, String>{};
    if (map[name] == value) return;
    map[name] = value;
    if (name == 'id') {
      _id = value;
    }
    _bumpRevision();
  }

  /// Removes attribute [name].
  void removeAttribute(String name) {
    if (name == 'class') {
      if (!_hasClassAttr) return;
      _attributes?.remove('class');
      _classes = null;
      _hasClassAttr = false;
      _classDirty = false;
      _bumpRevision();
      return;
    }
    final map = _attributes;
    if (map == null || !map.containsKey(name)) return;
    map.remove(name);
    if (name == 'id') {
      _id = null;
    }
    _bumpRevision();
  }

  /// Returns the namespaced attribute value for ([space], [local]), or `null`.
  String? getAttributeNS(String space, String local) =>
      _nsAttributes?[space]?[local];

  /// Sets the namespaced attribute ([space], [local]) to [value].
  void setAttributeNS(String space, String local, String value) {
    final nsMap = _nsAttributes ??= <String, Map<String, String>>{};
    final inner = nsMap[space] ??= <String, String>{};
    if (inner[local] == value) return;
    inner[local] = value;
    _bumpRevision();
  }

  /// Removes the namespaced attribute ([space], [local]).
  void removeAttributeNS(String space, String local) {
    final inner = _nsAttributes?[space];
    if (inner == null || !inner.containsKey(local)) return;
    inner.remove(local);
    if (inner.isEmpty) _nsAttributes?.remove(space);
    _bumpRevision();
  }

  // ---------------------------------------------------------------------------
  // Styles
  // ---------------------------------------------------------------------------

  /// Read-only view of inline style properties on this node.
  Map<String, String> get styles => _styles == null
      ? const <String, String>{}
      : UnmodifiableMapView<String, String>(_styles!);

  /// Returns the inline style value for [name], or `''` if unset.
  @pragma('vm:prefer-inline')
  String getStyle(String name) => _styles?[name] ?? '';

  /// Returns the priority for style [name] (e.g. `'important'`), or `''`.
  String getStylePriority(String name) => _stylePriorities?[name] ?? '';

  /// Sets inline style [name] to [value] with optional [priority].
  void setStyle(String name, String value, [String priority = '']) {
    final map = _styles ??= <String, String>{};
    final prev = map[name];
    final prevPri = _stylePriorities?[name] ?? '';
    if (prev == value && prevPri == priority) return;
    map[name] = value;
    if (priority.isNotEmpty) {
      (_stylePriorities ??= <String, String>{})[name] = priority;
    } else {
      _stylePriorities?.remove(name);
    }
    _bumpRevision();
  }

  /// Removes inline style [name].
  void removeStyle(String name) {
    final map = _styles;
    if (map == null || !map.containsKey(name)) return;
    map.remove(name);
    _stylePriorities?.remove(name);
    _bumpRevision();
  }

  // ---------------------------------------------------------------------------
  // Text content
  // ---------------------------------------------------------------------------

  /// Text content of this node. When the node has child elements and no direct
  /// text, concatenates descendant text content (matching DOM `textContent`).
  String get textContent {
    final list = _children;
    if (list == null || list.isEmpty) return _text;
    if (_text.isEmpty && list.length == 1) return list[0].textContent;
    final buf = StringBuffer(_text);
    for (var i = 0; i < list.length; i++) {
      buf.write(list[i].textContent);
    }
    return buf.toString();
  }

  /// Sets text content on this node (clearing child elements, matching DOM).
  set textContent(String value) {
    final list = _children;
    if (list != null && list.isNotEmpty) {
      for (var i = 0; i < list.length; i++) {
        list[i]._parent = null;
        list[i]._indexInParent = -1;
      }
      list.clear();
    } else if (_text == value) {
      return;
    }
    _text = value;
    _bumpRevision();
  }

  // ---------------------------------------------------------------------------
  // Typed properties & D3Local storage
  // ---------------------------------------------------------------------------

  /// Reads a typed custom property [name] stored on this node.
  T? getProperty<T>(String name) {
    final val = _properties?[name];
    return val is T ? val : null;
  }

  /// Whether custom property [name] is present on this node.
  bool hasProperty(String name) => _properties?.containsKey(name) ?? false;

  /// Sets custom property [name] to [value] (removes it when `value == null`).
  void setProperty<T>(String name, T? value) {
    if (value == null) {
      _properties?.remove(name);
    } else {
      (_properties ??= <String, Object?>{})[name] = value;
    }
  }

  /// Removes custom property [name].
  void removeProperty(String name) {
    _properties?.remove(name);
  }

  /// Internal helper for `D3Local<T>`.
  bool hasLocalKey(int key) => _locals?.containsKey(key) ?? false;

  /// Internal helper for `D3Local<T>`.
  Object? getLocalRaw(int key) => _locals?[key];

  /// Internal helper for `D3Local<T>`.
  void setLocalRaw(int key, Object? value) {
    (_locals ??= <int, Object?>{})[key] = value;
  }

  /// Internal helper for `D3Local<T>`.
  bool removeLocalRaw(int key) {
    final map = _locals;
    if (map == null || !map.containsKey(key)) return false;
    map.remove(key);
    return true;
  }

  // ---------------------------------------------------------------------------
  // Tree structure (parent / children / siblings)
  // ---------------------------------------------------------------------------

  /// Parent node in the scene tree, or `null` if detached/root.
  D3Node? get parent => _parent;

  /// Direct child nodes in document order (unmodifiable view).
  List<D3Node> get children => _children == null
      ? const <D3Node>[]
      : UnmodifiableListView<D3Node>(_children!);

  /// Internal direct child list for zero-allocation selector & painter loops.
  List<D3Node>? get rawChildren => _children;

  /// Index of this node within [parent]'s children, or `-1` if detached.
  int get childIndex => _indexInParent;

  /// First child node, or `null`.
  D3Node? get firstChild {
    final list = _children;
    return list == null || list.isEmpty ? null : list[0];
  }

  /// Last child node, or `null`.
  D3Node? get lastChild {
    final list = _children;
    return list == null || list.isEmpty ? null : list[list.length - 1];
  }

  /// Next sibling under the same [parent], or `null`.
  D3Node? get nextSibling {
    final p = _parent;
    if (p == null) return null;
    final list = p._children!;
    final next = _indexInParent + 1;
    return next < list.length ? list[next] : null;
  }

  /// Previous sibling under the same [parent], or `null`.
  D3Node? get previousSibling {
    final p = _parent;
    if (p == null) return null;
    final prev = _indexInParent - 1;
    return prev >= 0 ? p._children![prev] : null;
  }

  void _reindexChildren(int from) {
    final list = _children!;
    for (var i = from; i < list.length; i++) {
      list[i]._indexInParent = i;
    }
  }

  /// Appends [child] as the last child of this node, detaching it from any
  /// previous parent first, and returns [child].
  D3Node appendChild(D3Node child) {
    if (identical(child._parent, this)) {
      final list = _children!;
      final oldIndex = child._indexInParent;
      if (oldIndex == list.length - 1) return child;
      list
        ..removeAt(oldIndex)
        ..add(child);
      _reindexChildren(oldIndex);
      _bumpTreeRevision();
      return child;
    }
    child._parent?.removeChild(child);
    final list = _children ??= <D3Node>[];
    child
      .._parent = this
      .._indexInParent = list.length;
    list.add(child);
    _bumpTreeRevision();
    return child;
  }

  /// Inserts [child] immediately before [reference] (or appends at the end if
  /// [reference] is `null`), returning [child].
  D3Node insertBefore(D3Node child, D3Node? reference) {
    if (reference == null) return appendChild(child);
    if (!identical(reference._parent, this)) {
      throw StateError(
        'The reference node is not a child of this parent node.',
      );
    }
    if (identical(child, reference)) return child;

    if (identical(child._parent, this)) {
      final list = _children!;
      final oldIndex = child._indexInParent;
      var targetIndex = reference._indexInParent;
      if (oldIndex + 1 == targetIndex) return child; // Already right before!
      list.removeAt(oldIndex);
      if (oldIndex < targetIndex) targetIndex--;
      list.insert(targetIndex, child);
      _reindexChildren(oldIndex < targetIndex ? oldIndex : targetIndex);
      _bumpTreeRevision();
      return child;
    }

    child._parent?.removeChild(child);
    final list = _children!;
    final targetIndex = reference._indexInParent;
    child._parent = this;
    list.insert(targetIndex, child);
    _reindexChildren(targetIndex);
    _bumpTreeRevision();
    return child;
  }

  /// Fast O(n) in-place child permutation used by `selection.order()` when a
  /// group reorders all direct children of this parent.
  void reorderAllChildrenInPlace(List<D3Node?> group) {
    final list = _children!;
    var write = 0;
    for (var i = 0, n = group.length; i < n; ++i) {
      final node = group[i];
      if (node != null) {
        list[write] = node;
        node._indexInParent = write;
        write++;
      }
    }
    _bumpTreeRevision();
  }

  /// Fast O(n) batch child detachment used by `selection.remove()`.
  void compactDetachedChildren() {
    final list = _children;
    if (list == null) return;
    var write = 0;
    for (var i = 0, n = list.length; i < n; ++i) {
      final child = list[i];
      if (identical(child._parent, this)) {
        if (write != i) list[write] = child;
        child._indexInParent = write;
        write++;
      }
    }
    if (write != list.length) {
      list.length = write;
      _bumpTreeRevision();
    }
  }

  /// Marks this node detached without mutating its parent's child list (caller
  /// must invoke `parent.compactDetachedChildren()`).
  @pragma('vm:prefer-inline')
  void markDetached() {
    _parent = null;
    _indexInParent = -1;
  }

  /// Removes [child] from this node's children and returns [child].
  D3Node removeChild(D3Node child) {
    if (!identical(child._parent, this)) {
      throw StateError('The node to be removed is not a child of this node.');
    }
    final list = _children!;
    final idx = child._indexInParent;
    list.removeAt(idx);
    child
      .._parent = null
      .._indexInParent = -1;
    _reindexChildren(idx);
    _bumpTreeRevision();
    return child;
  }

  /// Creates a shallow or deep clone of this node (preserving tag, namespace,
  /// attributes, styles, classes, and textContent; does NOT copy listeners or
  /// parent links, matching DOM `cloneNode`).
  D3Node cloneNode({bool deep = false}) {
    final copy = D3Node(
      tag,
      namespace: namespace,
      textContent: _text,
      bounds: bounds,
    );
    if (_classDirty) _flushClassAttr();
    if (_attributes != null) {
      copy
        .._attributes = Map<String, String>.of(_attributes!)
        .._id = _id
        .._hasClassAttr = _hasClassAttr;
    }
    if (_nsAttributes != null) {
      copy._nsAttributes = <String, Map<String, String>>{
        for (final entry in _nsAttributes!.entries)
          entry.key: Map<String, String>.of(entry.value),
      };
    }
    if (_classes != null) {
      copy._classes = List<String>.of(_classes!);
    }
    if (_styles != null) {
      copy._styles = Map<String, String>.of(_styles!);
    }
    if (_stylePriorities != null) {
      copy._stylePriorities = Map<String, String>.of(_stylePriorities!);
    }
    if (deep && _children != null) {
      for (var i = 0; i < _children!.length; i++) {
        copy.appendChild(_children![i].cloneNode(deep: true));
      }
    }
    return copy;
  }

  /// Compares document order of `this` and [other], returning DOM-compatible
  /// bitmask values (`d3PositionFollowing == 4` when [other] follows `this`).
  int compareDocumentPosition(D3Node other) {
    if (identical(this, other)) return 0;
    // Fast path: siblings under the same parent (O(1)!).
    if (identical(_parent, other._parent) && _parent != null) {
      return _indexInParent < other._indexInParent
          ? d3PositionFollowing
          : d3PositionPreceding;
    }

    // Build ancestor paths to root.
    final pathA = <D3Node>[];
    for (D3Node? cur = this; cur != null; cur = cur._parent) {
      if (identical(cur, other)) {
        return d3PositionContains | d3PositionPreceding;
      }
      pathA.add(cur);
    }
    final pathB = <D3Node>[];
    for (D3Node? cur = other; cur != null; cur = cur._parent) {
      if (identical(cur, this)) {
        return d3PositionContainedBy | d3PositionFollowing;
      }
      pathB.add(cur);
    }

    if (!identical(pathA.last, pathB.last)) {
      return d3PositionDisconnected;
    }

    var ia = pathA.length - 1;
    var ib = pathB.length - 1;
    while (ia > 0 && ib > 0 && identical(pathA[ia - 1], pathB[ib - 1])) {
      ia--;
      ib--;
    }
    return pathA[ia - 1]._indexInParent < pathB[ib - 1]._indexInParent
        ? d3PositionFollowing
        : d3PositionPreceding;
  }

  // ---------------------------------------------------------------------------
  // CSS Selector matching & queries
  // ---------------------------------------------------------------------------

  /// Returns `true` if this node matches CSS [selector].
  bool matches(String selector) =>
      D3CompiledSelector.parse(selector).matches(this);

  /// Returns the first descendant matching CSS [selector], or `null`.
  D3Node? querySelector(String selector) =>
      D3CompiledSelector.parse(selector).queryFirst(this);

  /// Returns all descendants matching CSS [selector] in pre-order.
  List<D3Node> querySelectorAll(String selector) =>
      D3CompiledSelector.parse(selector).queryAll(this);

  // ---------------------------------------------------------------------------
  // Namespaced event listeners & dispatch
  // ---------------------------------------------------------------------------

  /// Dispatches [event] on this node, supporting capture phase, target phase,
  /// and bubbling up ancestor [parent] links when `event.bubbles` is `true`.
  void dispatchEvent<T>(D3Event<T> event) {
    event.target ??= this;

    // Collect ancestor chain from root down to parent if we have ancestors.
    List<D3Node>? ancestors;
    var p = _parent;
    while (p != null) {
      (ancestors ??= <D3Node>[]).add(p);
      p = p._parent;
    }

    // 1. Capture phase (top-down along ancestors).
    if (ancestors != null) {
      for (var i = ancestors.length - 1; i >= 0; i--) {
        if (event.propagationStopped) return;
        final anc = ancestors[i];
        _invokeListeners(anc, event, captureOnly: true);
      }
    }

    // 2. Target phase (all listeners on target in registration order).
    if (!event.propagationStopped) {
      _invokeListeners(this, event);
    }

    // 3. Bubble phase (bottom-up along ancestors).
    if (event.bubbles && ancestors != null) {
      for (var i = 0; i < ancestors.length; i++) {
        if (event.propagationStopped) return;
        final anc = ancestors[i];
        _invokeListeners(anc, event, bubbleOnly: true);
      }
    }
  }

  static void _invokeListeners<T>(
    D3Node node,
    D3Event<T> event, {
    bool captureOnly = false,
    bool bubbleOnly = false,
  }) {
    final listeners = node.rawListeners;
    if (listeners == null || listeners.isEmpty) return;
    event.currentTarget = node;
    // Snapshot to allow listeners to add/remove listeners safely during dispatch.
    final snapshot = List<D3EventEntry>.of(listeners);
    for (var i = 0; i < snapshot.length; i++) {
      final entry = snapshot[i];
      if (entry.type != event.type) continue;
      if (captureOnly && !entry.capture) continue;
      if (bubbleOnly && entry.capture) continue;
      entry.invoke(node, event);
    }
  }

  /// Serializes this node's subtree into compact HTML/SVG-like markup for
  /// debugging and test assertions.
  String toMarkup() {
    if (_classDirty) _flushClassAttr();
    final buf = StringBuffer()..write('<$tag');
    final attrs = _attributes;
    if (attrs != null) {
      for (final entry in attrs.entries) {
        buf.write(' ${entry.key}="${entry.value}"');
      }
    }
    buf.write('>');
    final kids = _children;
    if (kids != null && kids.isNotEmpty) {
      for (var i = 0; i < kids.length; i++) {
        buf.write(kids[i].toMarkup());
      }
    } else if (_text.isNotEmpty) {
      buf.write(_text);
    }
    buf.write('</$tag>');
    return buf.toString();
  }

  /// Serializes only this node's children (or direct text) into markup
  /// (comparable to `innerHTML` for test assertions).
  String innerMarkup() {
    final kids = _children;
    if (kids == null || kids.isEmpty) return _text;
    final buf = StringBuffer();
    for (var i = 0; i < kids.length; i++) {
      buf.write(kids[i].toMarkup());
    }
    return buf.toString();
  }

  @override
  String toString() {
    final idPart = _id != null ? '#$_id' : '';
    final clsPart = _classes != null && _classes!.isNotEmpty
        ? '.${_classes!.join('.')}'
        : '';
    return 'D3Node(<$tag$idPart$clsPart>)';
  }
}
