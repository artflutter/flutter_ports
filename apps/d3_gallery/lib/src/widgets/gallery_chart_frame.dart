// Original code, not ported from D3: shared chart frame for gallery examples.

import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/code_toggle.dart';
import 'package:d3_gallery/src/widgets/dartpad.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Consistent editorial layout shared by every visualization detail page.
///
/// Renders the chart title, Observable attribution pill, D3 module tags,
/// optional interactive [controls], a framed [RepaintBoundary] chart stage
/// with an optional floating [readout], and optional [notes] below.
class const GalleryChartScaffold({
  /// Catalog metadata for the visualization.
  required final GalleryChartEntry entry,

  /// The live interactive visualization widget rendered inside the stage card.
  required final Widget chart,

  /// Optional interactive control strip displayed directly above the chart.
  final Widget? controls,

  /// Optional compact readout widget shown in the chart stage header bar.
  final Widget? readout,

  /// Optional implementation or data notes shown below the chart stage.
  final String? notes,

  /// Aspect-friendly minimum height of the chart stage in logical pixels.
  final double chartHeight = 460,
  super.key,
}) extends StatelessWidget {
  /// Creates a [GalleryChartScaffold].
  this;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Editorial header: title, category, Observable notebook path,
              // subtitle, and D3 module pills.
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _CategoryPill(category: entry.category),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Text(
                      'observablehq.com/${entry.observablePath}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontFamily: 'monospace',
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                entry.title,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                entry.subtitle,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final module in entry.modules)
                    GalleryModuleTag(module: module),
                ],
              ),
              if (controls case final ctrl?) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: ctrl,
                ),
              ],
              const SizedBox(height: 16),
              // Framed chart stage with RepaintBoundary, followed by the
              // collapsible CodeToggle bar and Try in DartPad / Observable
              // links (matching apps/chartjs_docs).
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(16),
                ),
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (readout case final r?)
                      _StableReadoutBar(
                        minHeight: 48,
                        child: Container(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerLow.withValues(
                              alpha: 0.65,
                            ),
                            border: Border(
                              bottom: BorderSide(color: scheme.outlineVariant),
                            ),
                          ),
                          child: r,
                        ),
                      ),
                    SizedBox(
                      height: chartHeight,
                      child: RepaintBoundary(child: chart),
                    ),
                    CodeToggle(
                      id: entry.slug,
                      sourceFile: entry.sourceFile,
                      trailing: Wrap(
                        alignment: WrapAlignment.end,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          DartPadLink(
                            entry.sourceFile,
                            key: ValueKey('${entry.slug}.dartpad'),
                          ),
                          ExternalLinkButton(
                            key: ValueKey('${entry.slug}.observable'),
                            url: entry.observableUrl,
                            label: 'Observable',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (notes case final text?) ...[
                const SizedBox(height: 14),
                Text(
                  text,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact pill showing the D3 module name (e.g. `d3-scale`).
class const GalleryModuleTag({
  /// Module name such as `'d3-scale'` or `'d3-shape'`.
  required final String module,

  /// Whether to use the denser card-level sizing.
  final bool compact = false,
  super.key,
}) extends StatelessWidget {
  /// Creates a [GalleryModuleTag].
  this;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        module,
        style: theme.textTheme.labelSmall?.copyWith(
          fontSize: compact ? 10.5 : 11.5,
          fontFamily: 'monospace',
          color: scheme.onSecondaryContainer,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class const _CategoryPill({required final GalleryCategory category})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            category.selectedIcon,
            size: 14,
            color: scheme.onPrimaryContainer,
          ),
          const SizedBox(width: 5),
          Text(
            category.title,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Keeps the readout bar height stable across idle and hover states so the
/// chart canvas below never jumps vertically when readout text or chips change.
class const _StableReadoutBar({
  required final double minHeight,
  required super.child,
}) extends SingleChildRenderObjectWidget {
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStableReadoutBar(minHeight: minHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderStableReadoutBar renderObject,
  ) {
    renderObject.minHeight = minHeight;
  }
}

class _RenderStableReadoutBar({required double minHeight})
    extends RenderProxyBox {
  double _minHeight = minHeight;
  double _lastMaxWidth = -1;
  double _highWaterHeight = 0;

  double get minHeight => _minHeight;

  set minHeight(double value) {
    if (_minHeight == value) return;
    _minHeight = value;
    _highWaterHeight = math.max(_highWaterHeight, value);
    markNeedsLayout();
  }

  @override
  void performLayout() {
    if (constraints.maxWidth != _lastMaxWidth) {
      _lastMaxWidth = constraints.maxWidth;
      _highWaterHeight = _minHeight;
    }
    final targetMin = _highWaterHeight.clamp(
      constraints.minHeight,
      constraints.maxHeight,
    );
    final child = this.child;
    if (child == null) {
      size = constraints.constrain(Size(0, targetMin));
      return;
    }
    child.layout(
      constraints.copyWith(minHeight: targetMin),
      parentUsesSize: true,
    );
    if (child.size.height > _highWaterHeight) {
      _highWaterHeight = child.size.height;
    }
    size = constraints.constrain(
      Size(child.size.width, math.max(child.size.height, targetMin)),
    );
  }
}
