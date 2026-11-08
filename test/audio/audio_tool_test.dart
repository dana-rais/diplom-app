import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Runs the tool against a scratch repository root (copy of the manifest, an
/// empty audio dir), so the tests do not depend on the real recordings.
Future<ProcessResult> _tool(String root, List<String> args) =>
    Process.run('dart', [
      '${Directory.current.path}/tool/audio/audio_tool.dart',
      args.first,
      '--root',
      root,
      ...args.skip(1),
    ]);

void main() {
  final manifest = jsonDecode(
    File('tool/audio/audio_manifest.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final entries = (manifest['entries'] as List).cast<Map<String, dynamic>>();
  final count = entries.length;
  final firstKey = entries.first['key'] as String;
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('kadam_tool_test_');
    Directory('${root.path}/tool/audio').createSync(recursive: true);
    File('tool/audio/audio_manifest.json')
        .copySync('${root.path}/tool/audio/audio_manifest.json');
    for (final d in ['kk', 'ru', 'sfx']) {
      Directory('${root.path}/assets/audio/$d').createSync(recursive: true);
    }
  });
  tearDown(() => root.deleteSync(recursive: true));

  test('status lists missing files; --strict fails on them', () async {
    final r = await _tool(root.path, ['status', '--strict']);
    expect(r.exitCode, 1);
    final out = r.stdout as String;
    expect(out, contains('[kk] 0/$count present, $count missing, 0 extra'));
    expect(out, contains('MISSING assets/audio/ru/$firstKey.mp3'));
    expect(out, contains('[sfx] MISSING assets/audio/sfx/success.mp3'));
  });

  test('status reports present and extra files', () async {
    File('${root.path}/assets/audio/kk/$firstKey.mp3').writeAsStringSync('x');
    File('${root.path}/assets/audio/kk/not_a_key.mp3').writeAsStringSync('x');
    final r = await _tool(root.path, ['status']);
    expect(r.exitCode, 0);
    final out = r.stdout as String;
    expect(out, contains('[kk] 1/$count present'));
    expect(out, contains('1 extra'));
    expect(out, contains('EXTRA   assets/audio/kk/not_a_key.mp3'));
    expect(out, isNot(contains('MISSING assets/audio/kk/$firstKey.mp3')));
  });

  test('script prints one CSV row per key for a voice actor', () async {
    final r = await _tool(root.path, ['script', '--lang', 'kk']);
    expect(r.exitCode, 0);
    final lines = const LineSplitter().convert(r.stdout as String);
    expect(lines.first, 'number,key,file,source,text');
    expect(lines[1], contains('assets/audio/kk/$firstKey.mp3'));
    final md = await _tool(root.path, [
      'script',
      '--lang',
      'ru',
      '--format',
      'md',
    ]);
    expect(
      md.stdout as String,
      contains('| 1 | `assets/audio/ru/$firstKey.mp3`'),
    );
  });

  test('generate --engine cmd runs the template per missing key', () async {
    final r = await _tool(root.path, [
      'generate',
      '--engine',
      'cmd',
      '--lang',
      'ru',
      '--template',
      r'printf "%s" "$KADAM_TEXT" > "$KADAM_OUT"',
    ]);
    expect(r.exitCode, 0, reason: '${r.stderr}');
    final f = File('${root.path}/assets/audio/ru/$firstKey.mp3');
    expect(f.readAsStringSync(), entries.first['text']['ru']);
    final status = await _tool(root.path, ['status']);
    expect(status.stdout as String, contains('[ru] $count/$count present'));
  });

  test(
    'generate --engine say refuses Kazakh without an explicit voice',
    () async {
      final r = await _tool(root.path, [
        'generate',
        '--engine',
        'say',
        '--lang',
        'kk',
      ]);
      expect(r.exitCode, 2);
      expect(r.stderr as String, contains('Kazakh'));
    },
  );

  test('generate --dry-run writes nothing', () async {
    final r = await _tool(root.path, [
      'generate',
      '--engine',
      'cmd',
      '--lang',
      'ru',
      '--template',
      'false',
      '--dry-run',
    ]);
    expect(r.exitCode, 0, reason: '${r.stderr}');
    expect(r.stdout as String, contains('would generate'));
    expect(Directory('${root.path}/assets/audio/ru').listSync(), isEmpty);
  });

  test(
    'manifest key escaping assets/audio/ is rejected, nothing written',
    () async {
      final evil = jsonDecode(jsonEncode(manifest)) as Map<String, dynamic>;
      (evil['entries'] as List).first['key'] = '../evil';
      File('${root.path}/tool/audio/audio_manifest.json')
          .writeAsStringSync(jsonEncode(evil));
      final r = await _tool(root.path, [
        'generate',
        '--engine',
        'cmd',
        '--lang',
        'ru',
        '--template',
        'printf x > "\$KADAM_OUT"',
      ]);
      expect(r.exitCode, isNot(0));
      expect(r.stderr as String, contains('Unsafe key'));
      expect(Directory('${root.path}/assets/audio/ru').listSync(), isEmpty);
      expect(File('${root.path}/assets/evil.mp3').existsSync(), isFalse);
    },
  );
}
