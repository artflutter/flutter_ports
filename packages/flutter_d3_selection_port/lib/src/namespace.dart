// Ported from d3-selection v3.0.0 src/namespace.js (ISC, Mike Bostock).
// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

import 'package:flutter_d3_selection_port/src/namespaces.dart';

// DIVERGES(d3-selection): adapt-selection-typed-api, sealed namespace result.

/// Result of [namespace]: either a [D3QualifiedName] (prefix matched in
/// [namespaces]) or a [D3LocalName] (plain unqualified name).
sealed class const D3NamespaceName() {
  /// The local name (after any recognized namespace prefix).
  String get local;

  /// The resolved namespace URI, or `null` for an unqualified [D3LocalName].
  String? get space;
}

/// A namespace-qualified name returned by [namespace] when a known prefix was
/// resolved against [namespaces].
final class const D3QualifiedName({
  @override required final String space,
  @override required final String local,
}) extends D3NamespaceName {
  /// Creates a qualified name with [space] and [local].
  this;

  @override
  bool operator ==(Object other) =>
      other is D3QualifiedName && other.space == space && other.local == local;

  @override
  int get hashCode => Object.hash(space, local);

  @override
  String toString() => 'D3QualifiedName(space: $space, local: $local)';
}

/// An unqualified name returned by [namespace] when no registered prefix
/// matched.
final class const D3LocalName(@override final String local)
    extends D3NamespaceName {
  /// Creates a local name.
  this;

  @override
  String? get space => null;

  @override
  bool operator ==(Object other) =>
      other is D3LocalName && other.local == local;

  @override
  int get hashCode => local.hashCode;

  @override
  String toString() => local;
}

/// Qualifies [name], which may have a namespace prefix such as `svg:text` or
/// `xlink:href`.
///
/// Ported from `namespace` in `d3-selection/src/namespace.js:3-7`.
D3NamespaceName namespace(String name) {
  var prefix = name;
  final i = prefix.indexOf(':');
  var local = name;
  if (i >= 0) {
    prefix = name.substring(0, i);
    if (prefix != 'xmlns') {
      local = name.substring(i + 1);
    }
  }
  final uri = namespaces[prefix];
  if (uri != null) {
    return D3QualifiedName(space: uri, local: local);
  }
  return D3LocalName(local);
}
