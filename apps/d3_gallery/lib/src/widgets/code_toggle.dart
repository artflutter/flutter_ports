// Original code, not ported from D3: collapsible source code toggle panel.

import 'dart:async';

import 'package:d3_gallery/src/widgets/code_block.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

/// In-memory cache of loaded chart source files so reopening a chart's code
/// panel is instant.
final Map<String, String> _sourceCache = <String, String>{};

/// Loads [sourceFile] from the Flutter asset bundle (cached after first read).
Future<String> loadGallerySource(String sourceFile) async {
  final cached = _sourceCache[sourceFile];
  if (cached != null) return cached;
  final raw = await rootBundle.loadString(sourceFile);
  final trimmed = raw.trimRight();
  _sourceCache[sourceFile] = trimmed;
  return trimmed;
}

enum _CodeLoadState() {
  loading,
  loaded,
  failed,
}

const List<(double, double)> _skeletonLines = [
  (0, 0.46),
  (1, 0.62),
  (1, 0.38),
  (0, 0.22),
];

/// A **Code** / **Hide code** toggle row with an animated collapsible
/// syntax-highlighted [CodeBlock] below it, matching `apps/chartjs_docs`.
class const CodeToggle({
  /// Asset path of the Dart source file (e.g. `'lib/src/charts/bar_chart.dart'`).
  required final String sourceFile,

  /// Stable identifier prefix for widget test keys (`'<id>.code'`).
  required final String id,

  /// Optional trailing action widgets (e.g. **Try in DartPad** and
  /// **Observable** links).
  final Widget? trailing,
  super.key,
}) extends StatefulWidget {
  /// Creates a [CodeToggle] for [sourceFile].
  this;

  /// Minimum skeleton display duration on first load so the transition does
  /// not flash.
  static const Duration minLoading = Duration(milliseconds: 220);

  @override
  State<CodeToggle> createState() => _CodeToggleState();
}

class _CodeToggleState()
    extends State<CodeToggle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _expand = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    reverseDuration: const Duration(milliseconds: 220),
  )..addStatusListener(_onStatus);

  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _expand,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  bool _open = false;
  _CodeLoadState _state = _CodeLoadState.loading;
  String? _code;
  int _request = 0;

  @override
  void didUpdateWidget(CodeToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_open && oldWidget.sourceFile != widget.sourceFile) {
      _load();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _expand.dispose();
    super.dispose();
  }

  void _onStatus(AnimationStatus status) {
    if (status.isDismissed && mounted) {
      setState(() {});
    }
  }

  void _toggle() {
    _request++;
    if (_open) {
      setState(() => _open = false);
      _expand.reverse();
      return;
    }
    setState(() {
      _open = true;
      _load();
    });
    _expand.forward();
  }

  void _load() {
    final cached = _sourceCache[widget.sourceFile];
    if (cached != null) {
      _code = cached;
      _state = _CodeLoadState.loaded;
      return;
    }
    _state = _CodeLoadState.loading;
    final request = ++_request;
    unawaited(
      Future.wait<Object?>([
        loadGallerySource(widget.sourceFile),
        Future<void>.delayed(CodeToggle.minLoading),
      ]).then<void>(
        (results) {
          if (!mounted || request != _request) return;
          setState(() {
            _code = results.first! as String;
            _state = _CodeLoadState.loaded;
          });
        },
        onError: (Object _) {
          if (!mounted || request != _request) return;
          setState(() => _state = _CodeLoadState.failed);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final panel = switch (_state) {
      _CodeLoadState.loading => const _CodeSkeleton(),
      _CodeLoadState.failed => _CodeMessage(
        'Could not load ${widget.sourceFile}.',
      ),
      _CodeLoadState.loaded => CodeBlock(
        key: ValueKey(widget.sourceFile),
        code: _code ?? '',
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 1, color: scheme.outlineVariant),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              TextButton.icon(
                key: ValueKey('${widget.id}.code'),
                onPressed: _toggle,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: Icon(
                    _open ? Icons.expand_less : Icons.code,
                    key: ValueKey(_open),
                    size: 18,
                  ),
                ),
                label: Text(_open ? 'Hide code' : 'Code'),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: widget.trailing,
                ),
              ),
            ],
          ),
        ),
        if (_open || !_expand.isDismissed)
          SizeTransition(
            sizeFactor: _curve,
            alignment: Alignment.topCenter,
            child: FadeTransition(
              opacity: _curve,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Divider(height: 1, color: scheme.outlineVariant),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.topCenter,
                        fit: StackFit.passthrough,
                        children: [...previous, ?current],
                      ),
                      child: panel,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class const _CodeMessage(final String text) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Text(
          text,
          style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12.5),
        ),
      ),
    );
  }
}

class const _CodeSkeleton() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      label: 'Loading source code',
      child: ColoredBox(
        color: scheme.surfaceContainerLow,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: LayoutBuilder(
            builder: (context, constraints) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (indent, width) in _skeletonLines)
                  Padding(
                    padding: EdgeInsets.only(left: indent * 18, bottom: 10),
                    child: Container(
                      width: constraints.maxWidth * width,
                      height: 9,
                      decoration: BoxDecoration(
                        color: scheme.outlineVariant,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
