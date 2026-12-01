// Original code, not ported from d3-selection: pure-Dart scene test harness.

import 'package:flutter_d3_selection_port/d3_selection.dart';
import 'package:test/test.dart';

/// Asserts a list of `(node, datum, index, group)` callback records using deep
/// list equality for the `group` field.
void expectCallbackRecords<D>(
  List<(D3Node?, D, int, List<D3Node?>)> actual,
  List<(D3Node?, D, int, List<D3Node?>)> expected,
) {
  expect(actual.length, expected.length);
  for (var i = 0; i < expected.length; i++) {
    expect(actual[i].$1, expected[i].$1);
    expect(actual[i].$2, expected[i].$2);
    expect(actual[i].$3, expected[i].$3);
    expect(actual[i].$4, equals(expected[i].$4));
  }
}

/// A lightweight virtual document harness replacing jsdom in tests.
final class TestDocument._(
  /// Root document node (`#document`).
  final D3Node document,

  /// Root `<html>` element (`document.documentElement`).
  final D3Node documentElement,

  /// The `<body>` element (`document.body`).
  final D3Node body,
) {
  /// Creates a document with `html` root and `body` child.
  this;

  /// Parses an upstream HTML snippet (e.g. `<div id='one'></div>` or
  /// `<body class='foo'><svg></svg>`) into a pure-Dart [D3Node] tree.
  factory parse([String snippet = '']) {
    final doc = D3Node('#document', namespace: xhtml);
    final html = D3Node('html', namespace: xhtml);
    doc.appendChild(html);

    final trimmed = snippet.trim();
    if (trimmed.startsWith('<body')) {
      _parseInto(html, trimmed);
      final body =
          html.querySelector('body') ?? D3Node('body', namespace: xhtml);
      if (body.parent == null) html.appendChild(body);
      return TestDocument._(doc, html, body);
    }

    final body = D3Node('body', namespace: xhtml);
    html.appendChild(body);
    if (trimmed.isNotEmpty) {
      _parseInto(body, trimmed);
    }
    return TestDocument._(doc, html, body);
  }

  /// Queries the first matching descendant under [document].
  D3Node? querySelector(String sel) => document.querySelector(sel);

  /// Queries all matching descendants under [document].
  List<D3Node> querySelectorAll(String sel) => document.querySelectorAll(sel);
}

const Set<String> _voidTags = <String>{'hr', 'br', 'img', 'input', 'meta'};

void _parseInto(D3Node root, String input) {
  final stack = <D3Node>[root];
  final len = input.length;
  var i = 0;

  while (i < len) {
    final lt = input.indexOf('<', i);
    if (lt < 0) {
      final text = input.substring(i);
      if (text.isNotEmpty && stack.isNotEmpty) {
        final top = stack.last;
        if (top.children.isEmpty) {
          top.textContent = '${top.textContent}$text';
        }
      }
      break;
    }

    if (lt > i) {
      final text = input.substring(i, lt);
      if (text.isNotEmpty && stack.isNotEmpty) {
        final top = stack.last;
        if (top.children.isEmpty) {
          top.textContent = '${top.textContent}$text';
        }
      }
    }

    final gt = input.indexOf('>', lt + 1);
    if (gt < 0) break;
    final tagBody = input.substring(lt + 1, gt).trim();
    i = gt + 1;

    if (tagBody.isEmpty) continue;
    if (tagBody.startsWith('/')) {
      final closing = tagBody.substring(1).trim().toLowerCase();
      for (var k = stack.length - 1; k >= 1; k--) {
        if (stack[k].tag.toLowerCase() == closing) {
          stack.length = k;
          break;
        }
      }
      continue;
    }

    final selfClosing = tagBody.endsWith('/');
    final content = selfClosing
        ? tagBody.substring(0, tagBody.length - 1).trim()
        : tagBody;

    var pos = 0;
    while (pos < content.length && content.codeUnitAt(pos) > 32) {
      pos++;
    }
    final rawTag = content.substring(0, pos);
    final lowerTag = rawTag.toLowerCase();
    final parent = stack.last;
    final ns = lowerTag == 'svg' ? namespaces['svg']! : parent.namespace;
    final node = D3Node(rawTag, namespace: ns);

    // Parse attributes inside tag.
    while (pos < content.length) {
      while (pos < content.length && content.codeUnitAt(pos) <= 32) {
        pos++;
      }
      if (pos >= content.length) break;
      final nameStart = pos;
      while (pos < content.length &&
          content.codeUnitAt(pos) != 0x3D &&
          content.codeUnitAt(pos) > 32) {
        pos++;
      }
      final attrName = content.substring(nameStart, pos);
      while (pos < content.length && content.codeUnitAt(pos) <= 32) {
        pos++;
      }
      var attrVal = '';
      if (pos < content.length && content.codeUnitAt(pos) == 0x3D) {
        pos++;
        while (pos < content.length && content.codeUnitAt(pos) <= 32) {
          pos++;
        }
        if (pos < content.length &&
            (content.codeUnitAt(pos) == 0x22 ||
                content.codeUnitAt(pos) == 0x27)) {
          final q = content.codeUnitAt(pos++);
          final valStart = pos;
          while (pos < content.length && content.codeUnitAt(pos) != q) {
            pos++;
          }
          attrVal = content.substring(valStart, pos);
          if (pos < content.length) pos++;
        } else {
          final valStart = pos;
          while (pos < content.length && content.codeUnitAt(pos) > 32) {
            pos++;
          }
          attrVal = content.substring(valStart, pos);
        }
      }
      if (attrName.isNotEmpty) {
        if (attrName == 'style') {
          _applyInlineStyle(node, attrVal);
        } else {
          node.setAttribute(attrName, attrVal);
        }
      }
    }

    parent.appendChild(node);
    if (!selfClosing && !_voidTags.contains(lowerTag)) {
      stack.add(node);
    }
  }
}

void _applyInlineStyle(D3Node node, String styleText) {
  for (final part in styleText.split(';')) {
    final colon = part.indexOf(':');
    if (colon < 0) continue;
    final name = part.substring(0, colon).trim();
    var value = part.substring(colon + 1).trim();
    var priority = '';
    if (value.endsWith('!important')) {
      priority = 'important';
      value = value.substring(0, value.length - '!important'.length).trim();
    }
    if (name.isNotEmpty && value.isNotEmpty) {
      node.setStyle(name, value, priority);
    }
  }
}
