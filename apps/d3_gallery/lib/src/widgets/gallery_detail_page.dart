// Original code, not ported from D3: detail route shell for a chart entry.

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/device_pixel_scroll.dart';
import 'package:material_ui/material_ui.dart';

/// Full-page viewer for a single [GalleryChartEntry], with previous/next
/// navigation across the gallery catalog and light/dark theme toggle.
class const GalleryDetailPage({
  /// The entry currently being viewed.
  required final GalleryChartEntry entry,

  /// Ordered entries used for previous/next navigation.
  required final List<GalleryChartEntry> entries,

  /// Callback to toggle light/dark mode.
  required final VoidCallback onToggleTheme,

  /// Callback to switch directly to another entry in [entries].
  required final ValueChanged<GalleryChartEntry> onSelectEntry,
  super.key,
}) extends StatelessWidget {
  /// Creates a [GalleryDetailPage].
  this;

  @override
  Widget build(BuildContext context) {
    final index = entries.indexWhere((e) => e.slug == entry.slug);
    final prev = index > 0 ? entries[index - 1] : null;
    final next = index >= 0 && index + 1 < entries.length
        ? entries[index + 1]
        : null;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 4,
        title: Row(
          children: [
            Text(
              entry.category.title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                '/',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.outline,
                ),
              ),
            ),
            Flexible(
              child: Text(
                entry.title,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: prev == null
                ? 'No previous chart'
                : 'Previous: ${prev.title}',
            icon: const Icon(Icons.chevron_left),
            onPressed: prev == null ? null : () => onSelectEntry(prev),
          ),
          IconButton(
            tooltip: next == null ? 'No next chart' : 'Next: ${next.title}',
            icon: const Icon(Icons.chevron_right),
            onPressed: next == null ? null : () => onSelectEntry(next),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: onToggleTheme,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: DevicePixelScroll(
        key: ValueKey('gallery.detail.${entry.slug}'),
        child: entry.pageBuilder(context),
      ),
    );
  }
}
