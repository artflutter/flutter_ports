// Original code, not ported from D3: DartPad archive generator for D3 Gallery.

/// Writes one standalone DartPad `.tar.gz` archive for every chart file in
/// `lib/src/charts/*.dart`, matching `apps/chartjs_docs/tool/dartpad_archives.dart`.
///
/// `lib/src/charts/<name>.dart` becomes `<out_dir>/src/charts/<name>.tar.gz`
/// containing two files:
/// - `pubspec.yaml`: Flutter + `material_ui` + the exact `flutter_d3_*_port`
///   packages imported by that chart (with versions read from the workspace).
/// - `lib/main.dart`: the chart source with `package:d3_gallery/...` imports
///   replaced by a lightweight standalone `main()` + `GalleryChartScaffold`
///   wrapper so the chart compiles and runs directly on `dartpad.dev`.
///
/// Usage, from `apps/d3_gallery`:
/// `dart tool/dartpad_archives.dart <out_dir>`
library;

import 'dart:io';

Future<void> main(List<String> args) async {
  if (args.length != 1) {
    stderr.writeln('usage: dart tool/dartpad_archives.dart <out_dir>');
    exit(2);
  }
  final appDir = File.fromUri(Platform.script).parent.parent;
  final outDir = Directory(args.single)..createSync(recursive: true);
  final versions = _readPackageVersions(appDir);
  final charts = chartPaths(appDir);
  if (charts.isEmpty) {
    throw StateError('No chart files found under lib/src/charts/.');
  }

  final work = Directory.systemTemp.createTempSync('d3_gallery_dartpad');
  try {
    for (final relPath in charts) {
      final relNoExt = relPath.substring(
        'lib/'.length,
        relPath.length - '.dart'.length,
      );
      final raw = File('${appDir.path}/$relPath').readAsStringSync();
      final bundled = bundleStandaloneChart(raw, relPath, appDir: appDir);
      final spec = buildPubspec(bundled, versions);

      final projectDir = Directory('${work.path}/$relNoExt');
      final mainFile = File('${projectDir.path}/lib/main.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync(bundled);
      File('${projectDir.path}/pubspec.yaml').writeAsStringSync(spec);

      await _run(Platform.resolvedExecutable, ['format', mainFile.path]);

      final archive = File('${outDir.path}/$relNoExt.tar.gz')
        ..parent.createSync(recursive: true);
      await _run(
        'tar',
        [
          '-czf',
          archive.absolute.path,
          '-C',
          projectDir.path,
          'pubspec.yaml',
          'lib/main.dart',
        ],
        // Prevent macOS tar from adding AppleDouble `._*` entries.
        environment: const {'COPYFILE_DISABLE': '1'},
      );
    }
    stdout.writeln('Packed ${charts.length} D3 Gallery DartPad archives.');
  } finally {
    work.deleteSync(recursive: true);
  }
}

/// Returns sorted relative paths (`lib/src/charts/.../*.dart`) for every
/// chart file in [appDir].
List<String> chartPaths(Directory appDir) {
  final dir = Directory('${appDir.path}/lib/src/charts');
  if (!dir.existsSync()) return const [];
  final files =
      dir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  return [
    for (final file in files)
      file.path.substring(appDir.path.length + 1).replaceAll(r'\', '/'),
  ];
}

/// Reads version constraints for all workspace `flutter_d3_*_port` packages
/// and `material_ui`.
Map<String, String> _readPackageVersions(Directory appDir) {
  final versions = <String, String>{};
  final appPubspec = File('${appDir.path}/pubspec.yaml').readAsStringSync();
  final materialUiMatch = RegExp(
    r'^  material_ui: \^(\S+)$',
    multiLine: true,
  ).firstMatch(appPubspec);
  if (materialUiMatch != null) {
    versions['material_ui'] = materialUiMatch[1]!;
  }

  final packagesDir = Directory('${appDir.path}/../../packages');
  if (packagesDir.existsSync()) {
    for (final entry in packagesDir.listSync().whereType<Directory>()) {
      final pubspecFile = File('${entry.path}/pubspec.yaml');
      if (!pubspecFile.existsSync()) continue;
      final content = pubspecFile.readAsStringSync();
      final nameMatch = RegExp(
        r'^name: (\S+)$',
        multiLine: true,
      ).firstMatch(content);
      final verMatch = RegExp(
        r'^version: (\S+)$',
        multiLine: true,
      ).firstMatch(content);
      if (nameMatch != null && verMatch != null) {
        versions[nameMatch[1]!] = verMatch[1]!;
      }
    }
  }
  return versions;
}

/// Builds a standalone `pubspec.yaml` listing Flutter and every package
/// imported by [source].
String buildPubspec(String source, Map<String, String> versions) {
  final imported = {
    for (final m in RegExp(
      r"^import 'package:(\w+)/",
      multiLine: true,
    ).allMatches(source))
      m[1]!,
  }..remove('flutter');

  final deps = <String>[
    for (final pkg in imported.toList()..sort())
      '  $pkg: ^${versions[pkg] ?? (throw StateError('No version for $pkg'))}',
  ];

  return [
    'name: d3_gallery_sample',
    'publish_to: none',
    '',
    'environment:',
    '  sdk: ^3.13.0',
    '  flutter: ">=3.47.0"',
    '',
    'dependencies:',
    '  flutter:',
    '    sdk: flutter',
    ...deps,
    '',
  ].join('\n');
}

/// Converts a gallery chart source file [raw] into a standalone runnable
/// DartPad `lib/main.dart`, optionally inlining any
/// `package:d3_gallery/src/data/` files imported by the chart when [appDir]
/// is supplied.
String bundleStandaloneChart(String raw, String relPath, {Directory? appDir}) {
  final pageMatch = RegExp(r'class const (\w+Page)\(\{').firstMatch(raw);
  if (pageMatch == null) {
    throw StateError('$relPath: could not locate public `*Page` widget class.');
  }
  final pageClass = pageMatch[1]!;
  final title = _titleFromFile(relPath);

  final inlinedData = StringBuffer();
  final extraImports = <String>{};
  final rawLines = raw.split('\n');
  final filteredLines = <String>[];

  for (final line in rawLines) {
    final dataMatch = RegExp(r"^import 'package:d3_gallery/(src/data/[^']+)';$")
        .firstMatch(line);
    if (dataMatch != null && appDir != null) {
      final dataFile = File('${appDir.path}/lib/${dataMatch[1]!}');
      if (dataFile.existsSync()) {
        final dataLines = dataFile.readAsStringSync().split('\n');
        inlinedData.writeln();
        for (final dl in dataLines) {
          if (dl.startsWith('import ')) {
            if (!dl.startsWith("import 'package:d3_gallery/")) {
              extraImports.add(dl);
            }
          } else if (!dl.startsWith('// Original code')) {
            inlinedData.writeln(dl);
          }
        }
      }
      continue;
    }
    if (line.startsWith("import 'package:d3_gallery/")) {
      continue;
    }
    filteredLines.add(line);
  }

  final existingImports = filteredLines
      .where((l) => l.startsWith('import '))
      .toSet();
  final missingImports = extraImports.difference(existingImports).toList()
    ..sort();
  if (missingImports.isNotEmpty) {
    final insertAt = filteredLines.indexWhere((l) => l.startsWith('import '));
    filteredLines.insertAll(insertAt < 0 ? 0 : insertAt, missingImports);
  }

  // Keep original imports and code, then append a minimal standalone
  // entrypoint and scaffold shim so the chart runs cleanly in DartPad.
  final buffer = StringBuffer()..writeln(filteredLines.join('\n').trimRight());
  if (inlinedData.isNotEmpty) {
    buffer
      ..writeln()
      ..writeln(inlinedData.toString().trimRight());
  }
  buffer
    ..writeln()
    ..writeln()
    ..writeln('void main() {')
    ..writeln('  runApp(')
    ..writeln('    MaterialApp(')
    ..writeln('      debugShowCheckedModeBanner: false,')
    ..writeln("      title: '$title',")
    ..writeln('      theme: ThemeData(')
    ..writeln('        useMaterial3: true,')
    ..writeln(
      '        colorScheme: ColorScheme.fromSeed(\n'
      '          seedColor: const Color(0xFFD94E2A),\n'
      '        ),',
    )
    ..writeln('      ),')
    ..writeln('      home: const Scaffold(')
    ..writeln(
      "        body: $pageClass(entry: GalleryChartEntry(title: '$title')),",
    )
    ..writeln('      ),')
    ..writeln('    ),')
    ..writeln('  );')
    ..writeln('}')
    ..writeln()
    ..writeln('/// Lightweight standalone entry metadata for DartPad.')
    ..writeln(
      'final class const GalleryChartEntry({required final String title});',
    )
    ..writeln()
    ..writeln('/// Lightweight standalone chart frame for DartPad.')
    ..writeln('class const GalleryChartScaffold({')
    ..writeln('  required final GalleryChartEntry entry,')
    ..writeln('  required final Widget chart,')
    ..writeln('  final Widget? controls,')
    ..writeln('  final Widget? readout,')
    ..writeln('  final String? notes,')
    ..writeln('  final double chartHeight = 460,')
    ..writeln('  super.key,')
    ..writeln('}) extends StatelessWidget {')
    ..writeln('  this;')
    ..writeln()
    ..writeln('  @override')
    ..writeln('  Widget build(BuildContext context) {')
    ..writeln('    final theme = Theme.of(context);')
    ..writeln('    final scheme = theme.colorScheme;')
    ..writeln('    return SingleChildScrollView(')
    ..writeln('      padding: const EdgeInsets.all(20),')
    ..writeln('      child: Center(')
    ..writeln('        child: ConstrainedBox(')
    ..writeln('          constraints: const BoxConstraints(maxWidth: 960),')
    ..writeln('          child: Column(')
    ..writeln('            crossAxisAlignment: CrossAxisAlignment.stretch,')
    ..writeln('            children: [')
    ..writeln('              Text(')
    ..writeln('                entry.title,')
    ..writeln('                style: theme.textTheme.headlineSmall?.copyWith(')
    ..writeln('                  fontWeight: FontWeight.w700,')
    ..writeln('                ),')
    ..writeln('              ),')
    ..writeln('              if (controls case final ctrl?) ...[')
    ..writeln('                const SizedBox(height: 12),')
    ..writeln('                ctrl,')
    ..writeln('              ],')
    ..writeln('              const SizedBox(height: 14),')
    ..writeln('              Container(')
    ..writeln('                clipBehavior: Clip.antiAlias,')
    ..writeln('                decoration: BoxDecoration(')
    ..writeln('                  color: scheme.surfaceContainerLowest,')
    ..writeln('                  borderRadius: BorderRadius.circular(14),')
    ..writeln(
      '                  border: Border.all(color: scheme.outlineVariant),',
    )
    ..writeln('                ),')
    ..writeln('                child: Column(')
    ..writeln(
      '                  crossAxisAlignment: CrossAxisAlignment.stretch,',
    )
    ..writeln('                  children: [')
    ..writeln('                    if (readout case final r?)')
    ..writeln('                      Container(')
    ..writeln('                        constraints: const BoxConstraints(')
    ..writeln('                          minHeight: 48,')
    ..writeln('                        ),')
    ..writeln('                        alignment: Alignment.centerLeft,')
    ..writeln('                        padding: const EdgeInsets.symmetric(')
    ..writeln('                          horizontal: 16,')
    ..writeln('                          vertical: 8,')
    ..writeln('                        ),')
    ..writeln('                        child: r,')
    ..writeln('                      ),')
    ..writeln('                    SizedBox(')
    ..writeln('                      height: chartHeight,')
    ..writeln('                      child: RepaintBoundary(child: chart),')
    ..writeln('                    ),')
    ..writeln('                  ],')
    ..writeln('                ),')
    ..writeln('              ),')
    ..writeln('              if (notes case final text?) ...[')
    ..writeln('                const SizedBox(height: 10),')
    ..writeln('                Text(')
    ..writeln('                  text,')
    ..writeln('                  style: theme.textTheme.bodySmall?.copyWith(')
    ..writeln('                    color: scheme.onSurfaceVariant,')
    ..writeln('                  ),')
    ..writeln('                ),')
    ..writeln('              ],')
    ..writeln('            ],')
    ..writeln('          ),')
    ..writeln('        ),')
    ..writeln('      ),')
    ..writeln('    );')
    ..writeln('  }')
    ..writeln('}');

  return buffer.toString();
}

String _titleFromFile(String relPath) {
  final base = relPath
      .split('/')
      .last
      .replaceFirst(RegExp(r'_chart\.dart$'), '')
      .replaceFirst(RegExp(r'\.dart$'), '');
  final words = base.split('_');
  return [
    for (final w in words)
      if (w.isNotEmpty) '${w[0].toUpperCase()}${w.substring(1)}',
  ].join(' ');
}

Future<void> _run(
  String executable,
  List<String> arguments, {
  Map<String, String>? environment,
}) async {
  final result = await Process.run(
    executable,
    arguments,
    environment: environment,
  );
  if (result.exitCode != 0) {
    throw ProcessException(
      executable,
      arguments,
      '${result.stdout}${result.stderr}',
      result.exitCode,
    );
  }
}
