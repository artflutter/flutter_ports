// Original code, not ported from D3: syntax-highlighted Dart code panel.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const Set<String> _keywords = {
  'abstract',
  'as',
  'async',
  'await',
  'bool',
  'break',
  'case',
  'class',
  'const',
  'continue',
  'covariant',
  'default',
  'do',
  'double',
  'else',
  'enum',
  'extends',
  'false',
  'final',
  'for',
  'if',
  'implements',
  'import',
  'in',
  'int',
  'is',
  'late',
  'new',
  'null',
  'num',
  'on',
  'override',
  'required',
  'return',
  'sealed',
  'set',
  'static',
  'super',
  'switch',
  'this',
  'throw',
  'true',
  'try',
  'var',
  'void',
  'while',
  'with',
};

final RegExp _token = RegExp(
  r'(?<comment>//[^\n]*)'
  r"|(?<string>r?'(?:\\.|[^'\\\n])*'|r?"
  r'"(?:\\.|[^"\\\n])*")'
  r'|(?<number>\b\d+(?:\.\d+)?\b)'
  r'|(?<named>\b[a-z_]\w*(?=:(?!:)))'
  r'|(?<type>\b[A-Z]\w*)'
  r'|(?<word>\b[a-z_]\w*)',
);

/// Highlights [code] into styled [TextSpan] tokens for [brightness].
@visibleForTesting
List<TextSpan> highlightDart(
  String code, {
  Brightness brightness = Brightness.light,
}) {
  final dark = brightness == Brightness.dark;
  final commentColor = dark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
  final stringColor = dark ? const Color(0xFF86EFAC) : const Color(0xFF15803D);
  final numberColor = dark ? const Color(0xFFFCD34D) : const Color(0xFFB45309);
  final keywordColor = dark ? const Color(0xFFF26D4B) : const Color(0xFFD94E2A);
  final typeColor = dark ? const Color(0xFF67E8F9) : const Color(0xFF0E7490);
  final namedColor = dark ? const Color(0xFFC4B5FD) : const Color(0xFF7C3AED);

  final spans = <TextSpan>[];
  var end = 0;
  for (final match in _token.allMatches(code)) {
    final text = match[0]!;
    final color = switch (match) {
      _ when match.namedGroup('comment') != null => commentColor,
      _ when match.namedGroup('string') != null => stringColor,
      _ when match.namedGroup('number') != null => numberColor,
      _ when match.namedGroup('named') != null => namedColor,
      _ when match.namedGroup('type') != null => typeColor,
      _ when _keywords.contains(text) => keywordColor,
      _ => null,
    };
    if (color == null) continue;
    if (match.start > end) {
      spans.add(TextSpan(text: code.substring(end, match.start)));
    }
    spans.add(
      TextSpan(
        text: text,
        style: TextStyle(color: color),
      ),
    );
    end = match.end;
  }
  if (end < code.length) spans.add(TextSpan(text: code.substring(end)));
  return spans;
}

/// A syntax-highlighted Dart source panel with a copy-to-clipboard button.
class const CodeBlock({
  /// The Dart source code to display.
  required final String code,
  super.key,
}) extends StatefulWidget {
  /// Creates a [CodeBlock] displaying [code].
  this;

  @override
  State<CodeBlock> createState() => _CodeBlockState();
}

class _CodeBlockState() extends State<CodeBlock> {
  Timer? _reset;
  bool _copied = false;
  Brightness? _cachedBrightness;
  String? _cachedCode;
  List<TextSpan> _spans = const [];

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) return;
    setState(() => _copied = true);
    _reset?.cancel();
    _reset = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brightness = scheme.brightness;
    if (_cachedCode != widget.code || _cachedBrightness != brightness) {
      _cachedCode = widget.code;
      _cachedBrightness = brightness;
      _spans = highlightDart(widget.code, brightness: brightness);
    }

    final bgColor = brightness == Brightness.dark
        ? const Color(0xFF0D1117)
        : const Color(0xFFF6F8FA);

    return ColoredBox(
      color: bgColor,
      child: Stack(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 520),
            child: SingleChildScrollView(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 14, 52, 16),
                child: SelectionArea(
                  child: Text.rich(
                    TextSpan(children: _spans),
                    softWrap: false,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12.5,
                      height: 1.55,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: IconButton(
              tooltip: _copied ? 'Copied' : 'Copy the code',
              iconSize: 17,
              visualDensity: VisualDensity.compact,
              color: _copied
                  ? const Color(0xFF15803D)
                  : scheme.onSurfaceVariant,
              onPressed: _copy,
              icon: Icon(_copied ? Icons.check : Icons.content_copy),
            ),
          ),
        ],
      ),
    );
  }
}
