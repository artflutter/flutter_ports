// Original code, not ported from D3: DartPad and external reference links.

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/link.dart';

/// Base URL of the DartPad archives deployed alongside the D3 Gallery site.
///
/// The `pages` workflow runs `tool/dartpad_archives.dart` so each chart file
/// `lib/<path>.dart` becomes `<path>.tar.gz` containing a standalone
/// `lib/main.dart` and `pubspec.yaml`.
const String dartPadArchives =
    'https://artflutter.github.io/flutter_ports/d3-gallery/dartpad';

/// Builds the DartPad URL that opens and runs [sourceFile] (relative to
/// `apps/d3_gallery`, e.g. `'lib/src/charts/bar_chart.dart'`).
///
/// Collapses the file tree (`panels=-filetree`) so DartPad opens directly on
/// the chart code and live preview, matching `apps/chartjs_docs`.
Uri dartPadUri(String sourceFile) {
  if (!sourceFile.startsWith('lib/') || !sourceFile.endsWith('.dart')) {
    throw ArgumentError.value(
      sourceFile,
      'sourceFile',
      'not a Dart file of lib/',
    );
  }
  final path = sourceFile.substring(
    'lib/'.length,
    sourceFile.length - '.dart'.length,
  );
  return Uri.https('dartpad.dev', '/', {
    'url': '$dartPadArchives/$path.tar.gz',
    'panels': '-filetree',
  });
}

/// A **Try in DartPad** button that opens [sourceFile] in DartPad in a new tab.
class const DartPadLink(
  /// Path to the chart source file, relative to `apps/d3_gallery`.
  final String sourceFile, {
  super.key,
}) extends StatelessWidget {
  /// Creates a [DartPadLink] for [sourceFile].
  this;

  @override
  Widget build(BuildContext context) => Link(
    uri: dartPadUri(sourceFile),
    target: LinkTarget.blank,
    builder: (context, open) => TextButton.icon(
      onPressed: open,
      icon: const Icon(Icons.open_in_new, size: 16),
      label: const Text('Try in DartPad'),
    ),
  );
}

/// A compact link button that opens an external [url] in a new browser tab.
class const ExternalLinkButton({
  /// Destination URL.
  required final String url,

  /// Button label text.
  required final String label,
  super.key,
}) extends StatelessWidget {
  /// Creates an [ExternalLinkButton].
  this;

  @override
  Widget build(BuildContext context) => Link(
    uri: Uri.parse(url),
    target: LinkTarget.blank,
    builder: (context, open) => TextButton.icon(
      onPressed: open,
      icon: const Icon(Icons.open_in_new, size: 16),
      label: Text(label),
    ),
  );
}
