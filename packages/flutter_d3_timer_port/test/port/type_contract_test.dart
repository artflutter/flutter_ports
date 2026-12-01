// Original code, not ported from d3-timer: negative callback compilation tests.
@TestOn('vm')
library;

import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('invalid callback arguments are rejected statically', () async {
    final workspace = Directory('.dart_tool')..createSync(recursive: true);
    final dir = workspace.createTempSync('timer_types_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/invalid.dart')
      ..writeAsStringSync('''
import 'package:flutter_d3_timer_port/d3_timer.dart';
void main() {
  timer();
  timer(null);
  timer('42');
  final t = D3Timer();
  t.restart();
  t.restart(null);
  t.restart('42');
}
''');
    final executable = Platform.resolvedExecutable.replaceAll(r'\', '/');
    final cache = executable.indexOf('/bin/cache/');
    final dart =
        executable.endsWith('/dart') || executable.endsWith('/dart.exe')
        ? executable
        : '${executable.substring(0, cache)}/bin/cache/dart-sdk/bin/'
              'dart${Platform.isWindows ? '.exe' : ''}';
    final result = await Process.run(dart, [
      'analyze',
      '--format=machine',
      file.path,
    ]);
    final output = '${result.stdout}';
    expect(result.exitCode, isNot(0));
    expect(
      RegExp('NOT_ENOUGH_POSITIONAL_ARGUMENTS').allMatches(output).length,
      2,
    );
    expect(RegExp('ARGUMENT_TYPE_NOT_ASSIGNABLE').allMatches(output).length, 4);
  });
}
