// Original code, not ported from D3: Observable-style thumbnail card widget.

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/gallery_chart_frame.dart';
import 'package:material_ui/material_ui.dart';

/// Visual gallery card showing a live miniature Canvas preview of [entry],
/// its title, subtitle, and primary D3 modules.
class const GalleryCard({
  /// The gallery entry displayed by this card.
  required final GalleryChartEntry entry,

  /// Called when the user activates the card to open the detail page.
  required final VoidCallback onTap,

  /// Whether the card only warms up the renderer, out of sight: it has no
  /// key and takes no input.
  final bool warmUp = false,
  super.key,
}) extends StatefulWidget {
  /// Creates a [GalleryCard].
  this;

  @override
  State<GalleryCard> createState() => _GalleryCardState();
}

// A card stays alive after its first build: a scroll back over it builds no
// text and records no thumbnail again.
class _GalleryCardState()
    extends State<GalleryCard>
    with AutomaticKeepAliveClientMixin<GalleryCard> {
  bool _hovered = false;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final entry = widget.entry;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _hovered
                ? scheme.primary.withValues(alpha: 0.65)
                : scheme.outlineVariant,
            width: _hovered ? 1.5 : 1,
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: scheme.shadow.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : const [],
        ),
        // No anti-aliased clip: it costs render time in each frame on the
        // web. The thumbnail box rounds its own top corners, the thumbnail
        // has a hard-edge clip, the ink rounds its splash, and the text area
        // has no background.
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(13),
          child: InkWell(
            borderRadius: BorderRadius.circular(13),
            key: widget.warmUp ? null : ValueKey('gallery.card.${entry.slug}'),
            onTap: widget.onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 16:10 live miniature vector preview.
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow.withValues(alpha: 0.5),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(13),
                      ),
                    ),
                    foregroundDecoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: scheme.outlineVariant.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                    child: IgnorePointer(
                      child: RepaintBoundary(
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          // A hard-edge clip (a scissor, cheap on the web):
                          // some thumbnails, the map tiles among them, paint
                          // outside their box. The 10 px inset keeps the
                          // rectangle inside the rounded corners.
                          child: ClipRect(
                            child: entry.thumbnailBuilder(context),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 11, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.1,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        entry.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRect(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const NeverScrollableScrollPhysics(),
                          child: Row(
                            children: [
                              for (
                                var i = 0;
                                i < entry.modules.length && i < 3;
                                i++
                              ) ...[
                                if (i > 0) const SizedBox(width: 4),
                                GalleryModuleTag(
                                  module: entry.modules[i],
                                  compact: true,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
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
