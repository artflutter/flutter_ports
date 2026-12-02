// Original code, not ported from D3: main Observable-style gallery browser.

import 'dart:async';
import 'dart:math' as math;

import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/widgets/device_pixel_scroll.dart';
import 'package:d3_gallery/src/widgets/gallery_card.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Main gallery landing screen modeled after `observablehq.com/@d3/gallery`.
///
/// Displays a responsive category sidebar (or horizontal chips on narrow
/// viewports), live title/module search, module filter pills, and grouped
/// thumbnail card grids for all 12 Observable D3 Gallery categories.
class const GalleryHomePage({
  /// Complete list of registered gallery visualizations.
  required final List<GalleryChartEntry> entries,

  /// Callback to toggle light/dark theme.
  required final VoidCallback onToggleTheme,

  /// Callback invoked when the user opens a visualization card.
  required final ValueChanged<GalleryChartEntry> onOpenEntry,

  /// Initial category filter (or `null` for all categories).
  final GalleryCategory? initialCategory,
  super.key,
}) extends StatefulWidget {
  /// Creates a [GalleryHomePage].
  this;

  @override
  State<GalleryHomePage> createState() => _GalleryHomePageState();
}

class _GalleryHomePageState() extends State<GalleryHomePage> {
  final TextEditingController _searchController = TextEditingController();
  late GalleryCategory? _selectedCategory = widget.initialCategory;
  String? _selectedModule;
  String _query = '';

  late final List<String> _allModules = _collectModules(widget.entries);

  static List<String> _collectModules(List<GalleryChartEntry> entries) {
    final set = <String>{};
    for (final entry in entries) {
      set.addAll(entry.modules);
    }
    return set.toList()..sort();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<GalleryChartEntry> _filteredEntries() {
    return [
      for (final entry in widget.entries)
        if ((_selectedCategory == null ||
                entry.category == _selectedCategory) &&
            (_selectedModule == null ||
                entry.modules.contains(_selectedModule)) &&
            entry.matchesQuery(_query))
          entry,
    ];
  }

  int _countForCategory(GalleryCategory category) {
    var count = 0;
    for (final entry in widget.entries) {
      if (entry.category == category) count++;
    }
    return count;
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _selectedCategory = null;
      _selectedModule = null;
      _query = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredEntries();
    final hasActiveFilter =
        _selectedCategory != null ||
        _selectedModule != null ||
        _query.trim().isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 920;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: Row(
              children: [
                const _D3BrandMark(),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'D3 Gallery',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                if (wide) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Flutter',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  SizedBox(
                    width: 320,
                    height: 38,
                    child: _SearchField(
                      controller: _searchController,
                      query: _query,
                      onChanged: (value) => setState(() => _query = value),
                      onClear: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              IconButton(
                tooltip: Theme.of(context).brightness == Brightness.dark
                    ? 'Switch to light theme'
                    : 'Switch to dark theme',
                icon: Icon(
                  Theme.of(context).brightness == Brightness.dark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                ),
                onPressed: widget.onToggleTheme,
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Row(
            children: [
              if (wide) ...[
                _CategorySidebar(
                  totalCount: widget.entries.length,
                  selectedCategory: _selectedCategory,
                  countForCategory: _countForCategory,
                  onSelectCategory: (cat) =>
                      setState(() => _selectedCategory = cat),
                  modules: _allModules,
                  selectedModule: _selectedModule,
                  onSelectModule: (mod) => setState(() {
                    _selectedModule = _selectedModule == mod ? null : mod;
                  }),
                ),
                const VerticalDivider(width: 1),
              ],
              Expanded(
                child: DevicePixelScroll(
                  child: _PremountScrollView(
                    resetKey: (_selectedCategory, _selectedModule, _query),
                    warmUpEntries: widget.entries,
                    slivers: [
                      if (!wide)
                        SliverToBoxAdapter(
                          child: _CompactFilterBar(
                            searchController: _searchController,
                            query: _query,
                            selectedCategory: _selectedCategory,
                            totalCount: widget.entries.length,
                            countForCategory: _countForCategory,
                            onQueryChanged: (v) => setState(() => _query = v),
                            onClearQuery: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            onSelectCategory: (cat) =>
                                setState(() => _selectedCategory = cat),
                          ),
                        ),
                      if (!hasActiveFilter)
                        SliverToBoxAdapter(
                          child: _GalleryHero(
                            chartCount: widget.entries.length,
                            categoryCount: GalleryCategory.values.length,
                            moduleCount: _allModules.length,
                          ),
                        )
                      else
                        SliverToBoxAdapter(
                          child: _ActiveFilterBanner(
                            resultCount: filtered.length,
                            selectedCategory: _selectedCategory,
                            selectedModule: _selectedModule,
                            query: _query,
                            onClear: _clearFilters,
                          ),
                        ),
                      if (filtered.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _EmptyResults(onClear: _clearFilters),
                        )
                      else if (_selectedCategory != null ||
                          _selectedModule != null ||
                          _query.trim().isNotEmpty)
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 36),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 340,
                                  mainAxisSpacing: 16,
                                  crossAxisSpacing: 16,
                                  childAspectRatio: 0.98,
                                ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) => GalleryCard(
                                entry: filtered[index],
                                onTap: () =>
                                    widget.onOpenEntry(filtered[index]),
                              ),
                              childCount: filtered.length,
                            ),
                          ),
                        )
                      else ...[
                        for (final category in GalleryCategory.values)
                          ..._buildCategorySection(context, category, filtered),
                        const SliverToBoxAdapter(child: SizedBox(height: 40)),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildCategorySection(
    BuildContext context,
    GalleryCategory category,
    List<GalleryChartEntry> entries,
  ) {
    final items = [
      for (final entry in entries)
        if (entry.category == category) entry,
    ];
    if (items.isEmpty) return const [];

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
          child: Row(
            children: [
              Icon(category.selectedIcon, size: 20, color: scheme.primary),
              const SizedBox(width: 8),
              Text(
                category.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${items.length}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  category.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 340,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.98,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) => GalleryCard(
              entry: items[index],
              onTap: () => widget.onOpenEntry(items[index]),
            ),
            childCount: items.length,
          ),
        ),
      ),
    ];
  }
}

class const _D3BrandMark() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, primary.withValues(alpha: 0.72)],
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: const Text(
        'D3',
        style: TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.4,
        ),
      ),
    );
  }
}

class const _SearchField({
  required final TextEditingController controller,
  required final String query,
  required final ValueChanged<String> onChanged,
  required final VoidCallback onClear,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextField(
      key: const ValueKey('gallery.searchField'),
      controller: controller,
      onChanged: onChanged,
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: 'Search charts or D3 modules…',
        prefixIcon: const Icon(Icons.search, size: 18),
        suffixIcon: query.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close, size: 16),
                onPressed: onClear,
              ),
        isDense: true,
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
      ),
    );
  }
}

class const _CategorySidebar({
  required final int totalCount,
  required final GalleryCategory? selectedCategory,
  required final int Function(GalleryCategory) countForCategory,
  required final ValueChanged<GalleryCategory?> onSelectCategory,
  required final List<String> modules,
  required final String? selectedModule,
  required final ValueChanged<String> onSelectModule,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SizedBox(
      width: 252,
      child: ColoredBox(
        color: scheme.surfaceContainerLowest,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
              child: Text(
                'CATEGORIES',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  letterSpacing: 0.9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _SidebarTile(
              icon: Icons.grid_view_outlined,
              selectedIcon: Icons.grid_view,
              label: 'All visualizations',
              count: totalCount,
              selected: selectedCategory == null,
              onTap: () => onSelectCategory(null),
            ),
            const SizedBox(height: 2),
            for (final category in GalleryCategory.values)
              _SidebarTile(
                icon: category.icon,
                selectedIcon: category.selectedIcon,
                label: category.title,
                count: countForCategory(category),
                selected: selectedCategory == category,
                onTap: () => onSelectCategory(category),
              ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              child: Divider(height: 1),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
              child: Text(
                'D3 MODULES',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  letterSpacing: 0.9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final module in modules)
                    FilterChip(
                      label: Text(
                        module,
                        style: const TextStyle(
                          fontSize: 11,
                          fontFamily: 'monospace',
                        ),
                      ),
                      selected: selectedModule == module,
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onSelected: (_) => onSelectModule(module),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _SidebarTile({
  required final IconData icon,
  required final IconData selectedIcon,
  required final String label,
  required final int count,
  required final bool selected,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: selected
          ? scheme.primaryContainer.withValues(alpha: 0.72)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Icon(
                selected ? selectedIcon : icon,
                size: 18,
                color: selected
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? scheme.onPrimaryContainer
                        : scheme.onSurface,
                  ),
                ),
              ),
              Text(
                '$count',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: selected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _CompactFilterBar({
  required final TextEditingController searchController,
  required final String query,
  required final GalleryCategory? selectedCategory,
  required final int totalCount,
  required final int Function(GalleryCategory) countForCategory,
  required final ValueChanged<String> onQueryChanged,
  required final VoidCallback onClearQuery,
  required final ValueChanged<GalleryCategory?> onSelectCategory,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        children: [
          _SearchField(
            controller: searchController,
            query: query,
            onChanged: onQueryChanged,
            onClear: onClearQuery,
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text('All ($totalCount)'),
                    selected: selectedCategory == null,
                    onSelected: (_) => onSelectCategory(null),
                  ),
                ),
                for (final category in GalleryCategory.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(
                        '${category.title} (${countForCategory(category)})',
                      ),
                      selected: selectedCategory == category,
                      onSelected: (_) => onSelectCategory(category),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class const _GalleryHero({
  required final int chartCount,
  required final int categoryCount,
  required final int moduleCount,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 6),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              scheme.primaryContainer.withValues(alpha: 0.45),
              scheme.surfaceContainerLowest,
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'The D3 Gallery — in native Dart & Flutter',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Interactive data visualizations inspired by '
              'observablehq.com/@d3/gallery, rendered directly on Flutter '
              'Canvas using native Dart D3 module ports with zero WebView '
              'and zero JavaScript.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                _HeroMetric(
                  icon: Icons.widgets_outlined,
                  label: '$chartCount live visualizations',
                ),
                _HeroMetric(
                  icon: Icons.category_outlined,
                  label: '$categoryCount Observable categories',
                ),
                _HeroMetric(
                  icon: Icons.extension_outlined,
                  label: '$moduleCount native D3 modules',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class const _HeroMetric({
  required final IconData icon,
  required final String label,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: scheme.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class const _ActiveFilterBanner({
  required final int resultCount,
  required final GalleryCategory? selectedCategory,
  required final String? selectedModule,
  required final String query,
  required final VoidCallback onClear,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final parts = <String>[
      if (selectedCategory case final cat?) cat.title,
      ?selectedModule,
      if (query.trim().isNotEmpty) '"${query.trim()}"',
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 8),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '$resultCount ${resultCount == 1 ? 'result' : 'results'}'
            '${parts.isEmpty ? '' : ' for ${parts.join(' · ')}'}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          TextButton.icon(
            onPressed: onClear,
            icon: const Icon(Icons.clear, size: 16),
            label: Text(
              'Clear filters',
              style: TextStyle(color: scheme.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class const _EmptyResults({required final VoidCallback onClear})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_outlined,
              size: 48,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              'No visualizations match your filter',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Try clearing the search query or selecting another category.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: onClear,
              child: const Text('Reset filters'),
            ),
          ],
        ),
      ),
    );
  }
}

/// The gallery scroll view. While the user does not scroll, it mounts the
/// cards below the view a few at a time (the cards stay alive), so that a
/// later scroll mounts no card: a card mount lays out five text paragraphs
/// and records its thumbnail, 4-8 ms on a phone.
class const _PremountScrollView({
  required final List<Widget> slivers,
  required final Object resetKey,
  required final List<GalleryChartEntry> warmUpEntries,
}) extends StatefulWidget {
  @override
  State<_PremountScrollView> createState() => _PremountScrollViewState();
}

class _PremountScrollViewState() extends State<_PremountScrollView> {
  /// The cache extent of the scroll view while no premount runs.
  static const double _baseExtent = 250;

  /// The growth of the cache extent at each premount frame: about one row
  /// of cards.
  static const double _step = 300;

  /// Whether the renderer warm-up ran in this app session.
  static bool _warmedUp = false;

  double _extent = _baseExtent;
  Timer? _timer;

  /// The index of the first card of the warm-up batch on screen, or null
  /// when no warm-up runs.
  int? _warmFrom;
  int _warmBatch = 1;
  Timer? _warmTimer;

  @override
  void initState() {
    super.initState();
    _schedule(const Duration(milliseconds: 600));
    if (!_warmedUp) {
      _warmTimer = Timer(const Duration(milliseconds: 300), _warmUpStep);
    }
  }

  @override
  void didUpdateWidget(_PremountScrollView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetKey != widget.resetKey) {
      _extent = _baseExtent;
      _schedule(const Duration(milliseconds: 600));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _warmTimer?.cancel();
    super.dispose();
  }

  // The web renderer compiles a GPU program the first time it meets a new
  // kind of draw: in a first scroll, each new thumbnail can cost a frame of
  // 60-90 ms. While the user does not scroll, the warm-up shows each card
  // once, a batch per frame, under an opaque box of the page color: the
  // renderer draws the cards and compiles their programs, and the user sees
  // nothing.
  void _warmUpStep() {
    if (!mounted) return;
    final controller = PrimaryScrollController.maybeOf(context);
    if (controller != null &&
        controller.hasClients &&
        controller.position.isScrollingNotifier.value) {
      _warmTimer = Timer(const Duration(milliseconds: 250), _warmUpStep);
      return;
    }
    final next = (_warmFrom ?? -_warmBatch) + _warmBatch;
    if (next >= widget.warmUpEntries.length) {
      _warmedUp = true;
      setState(() => _warmFrom = null);
      return;
    }
    setState(() => _warmFrom = next);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _warmTimer = Timer(Duration.zero, _warmUpStep);
    });
  }

  void _schedule(Duration delay) {
    _timer?.cancel();
    _timer = Timer(delay, _premountStep);
  }

  void _premountStep() {
    if (!mounted) return;
    final controller = PrimaryScrollController.maybeOf(context);
    if (controller == null || !controller.hasClients) {
      _schedule(const Duration(milliseconds: 200));
      return;
    }
    final position = controller.position;
    if (position.isScrollingNotifier.value) {
      _schedule(const Duration(milliseconds: 250));
      return;
    }
    if (_extent >= position.maxScrollExtent - position.pixels + _step) {
      // Each card is built and kept alive: back to the small cache extent,
      // so that a scroll frame lays out only the cards near the view.
      if (_extent != _baseExtent) setState(() => _extent = _baseExtent);
      return;
    }
    setState(() => _extent += _step);
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => _schedule(Duration.zero),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final warmFrom = _warmFrom;
      Widget warmUp = const SizedBox.shrink();
      if (warmFrom != null) {
        // The cell of the card grids: 24 px side padding, 16 px gaps, at
        // most 340 px wide, width / height 0.98.
        final gridWidth = math.max<double>(1, constraints.maxWidth - 48);
        final columns = math.max(1, (gridWidth / 356).ceil());
        final cellWidth = (gridWidth - 16 * (columns - 1)) / columns;
        final cellHeight = cellWidth / 0.98;
        _warmBatch = columns;
        final entries = widget.warmUpEntries;
        final batch = entries.sublist(
          warmFrom,
          math.min(entries.length, warmFrom + columns),
        );
        // Each card shows twice: whole, and cut through its middle as a card
        // at the edge of the view is. The cut joins the rounded clip of the
        // card, and the renderer needs other programs for that.
        Widget row(String copy) => Wrap(
          spacing: 16,
          children: [
            for (final entry in batch)
              SizedBox(
                key: ValueKey('$copy.${entry.slug}'),
                width: cellWidth,
                height: cellHeight,
                child: GalleryCard(entry: entry, onTap: () {}, warmUp: true),
              ),
          ],
        );
        warmUp = IgnorePointer(
          child: ExcludeSemantics(
            child: TickerMode(
              enabled: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    row('whole'),
                    const SizedBox(height: 16),
                    ClipRect(
                      child: Align(
                        alignment: Alignment.topLeft,
                        heightFactor: 0.5,
                        child: row('cut'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }
      return Stack(
        fit: StackFit.expand,
        children: [
          warmUp,
          ColoredBox(
            // Opaque only while the warm-up runs.
            color: warmFrom == null
                ? Colors.transparent
                : Theme.of(context).scaffoldBackgroundColor,
            child: CustomScrollView(
              scrollCacheExtent: ScrollCacheExtent.pixels(_extent),
              slivers: widget.slivers,
            ),
          ),
        ],
      );
    },
  );
}
