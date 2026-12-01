// Original code, not ported from D3: entry point of the D3 Gallery app.

import 'package:d3_gallery/src/gallery_catalog.dart';
import 'package:d3_gallery/src/gallery_model.dart';
import 'package:d3_gallery/src/gallery_theme.dart';
import 'package:d3_gallery/src/widgets/gallery_detail_page.dart';
import 'package:d3_gallery/src/widgets/gallery_home_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final params = Uri.base.queryParameters;
  final initialCategory = GalleryCategory.tryById(params['category']);
  final initialChart = galleryEntryBySlug(params['chart']);

  runApp(
    D3GalleryApp(initialCategory: initialCategory, initialEntry: initialChart),
  );
}

/// Interactive Flutter gallery modeled after `https://observablehq.com/@d3/gallery`.
class const D3GalleryApp({
  /// Optional initial category filter (parsed from `?category=<id>`).
  final GalleryCategory? initialCategory,

  /// Optional initial visualization to open directly
  /// (parsed from `?chart=<slug>`).
  final GalleryChartEntry? initialEntry,

  /// Optional custom entry list (defaults to [galleryCatalog]).
  final List<GalleryChartEntry>? entries,
  super.key,
}) extends StatefulWidget {
  /// Creates the [D3GalleryApp].
  this;

  @override
  State<D3GalleryApp> createState() => _D3GalleryAppState();
}

class _D3GalleryAppState() extends State<D3GalleryApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  ThemeMode _themeMode = ThemeMode.light;

  late final ThemeData _lightTheme = buildGalleryLightTheme();
  late final ThemeData _darkTheme = buildGalleryDarkTheme();

  List<GalleryChartEntry> get _entries => widget.entries ?? galleryCatalog;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
  }

  void _openEntry(GalleryChartEntry entry, {bool replace = false}) {
    final nav = _navigatorKey.currentState;
    if (nav == null) return;
    final route = MaterialPageRoute<void>(
      builder: (_) => GalleryDetailPage(
        entry: entry,
        entries: _entries,
        onToggleTheme: _toggleTheme,
        onSelectEntry: (next) => _openEntry(next, replace: true),
      ),
    );
    if (replace) {
      nav.pushReplacement(route);
    } else {
      nav.push(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final initialEntry = widget.initialEntry;

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'D3 Gallery for Flutter',
      debugShowCheckedModeBanner: false,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: _themeMode,
      // The theme switches in one frame: an animated switch rebuilds every
      // gallery card (they stay alive) on each frame of the animation.
      themeAnimationDuration: Duration.zero,
      onGenerateRoute: (settings) {
        final slug = settings.name?.startsWith('/chart/') ?? false
            ? settings.name!.substring('/chart/'.length)
            : null;
        final entry = galleryEntryBySlug(slug);
        if (entry != null) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => GalleryDetailPage(
              entry: entry,
              entries: _entries,
              onToggleTheme: _toggleTheme,
              onSelectEntry: (next) => _openEntry(next, replace: true),
            ),
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => GalleryHomePage(
            entries: _entries,
            initialCategory: widget.initialCategory,
            onToggleTheme: _toggleTheme,
            onOpenEntry: _openEntry,
          ),
        );
      },
      onGenerateInitialRoutes: (_) {
        final routes = <Route<void>>[
          MaterialPageRoute<void>(
            builder: (_) => GalleryHomePage(
              entries: _entries,
              initialCategory: widget.initialCategory,
              onToggleTheme: _toggleTheme,
              onOpenEntry: _openEntry,
            ),
          ),
          if (initialEntry != null)
            MaterialPageRoute<void>(
              builder: (_) => GalleryDetailPage(
                entry: initialEntry,
                entries: _entries,
                onToggleTheme: _toggleTheme,
                onSelectEntry: (next) => _openEntry(next, replace: true),
              ),
            ),
        ];
        return routes;
      },
    );
  }
}
