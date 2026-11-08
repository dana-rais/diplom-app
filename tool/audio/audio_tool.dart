// Audio workflow helper for Қадам / Шаг. Pure dart:io, no network.
//
//   dart run tool/audio/audio_tool.dart status [--strict]   (all: [--root dir])
//   dart run tool/audio/audio_tool.dart script --lang kk [--format csv|md] [--out file] [--missing]
//   dart run tool/audio/audio_tool.dart generate --engine say|cmd --lang ru [--force] [--dry-run]
//       say : macOS `say` + `ffmpeg` (placeholder voice; ru only by default)
//       cmd : --template '<shell command>' using env KADAM_TEXT, KADAM_OUT,
//             KADAM_LANG, KADAM_KEY (an external/offline TTS you provide)
//
// The manifest tool/audio/audio_manifest.json is generated from the app code:
//   UPDATE_AUDIO_MANIFEST=1 flutter test test/audio/manifest_test.dart
// Run all commands from the repository root.
import 'dart:convert';
import 'dart:io';

const _manifestPath = 'tool/audio/audio_manifest.json';

/// Repository root (`--root`, default the current directory). Paths printed
/// to the user stay relative to it.
String _root = '.';

String _abs(String rel) => '$_root/$rel';

Never _fail(String message, [int code = 2]) {
  stderr.writeln(message);
  exit(code);
}

class _Entry {
  _Entry(this.key, this.source, this.kk, this.ru);
  final String key, source, kk, ru;
  String text(String lang) => lang == 'kk' ? kk : ru;
}

class _Manifest {
  _Manifest(this.pattern, this.languages, this.sfx, this.entries);
  final String pattern;
  final List<String> languages;
  final List<String> sfx;
  final List<_Entry> entries;

  String pathOf(String lang, String key) =>
      pattern.replaceAll('{lang}', lang).replaceAll('{key}', key);
}

_Manifest _load() {
  final f = File(_abs(_manifestPath));
  if (!f.existsSync()) {
    _fail(
      'Missing $_manifestPath. Run from the repository root and generate it:\n'
      '  UPDATE_AUDIO_MANIFEST=1 flutter test test/audio/manifest_test.dart',
    );
  }
  final m = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
  final manifest = _Manifest(
    m['pathPattern'] as String,
    (m['languages'] as List).cast<String>(),
    (m['sfx'] as List).cast<String>(),
    [
      for (final e in (m['entries'] as List).cast<Map<String, dynamic>>())
        _Entry(
          e['key'] as String,
          e['source'] as String,
          (e['text'] as Map)['kk'] as String,
          (e['text'] as Map)['ru'] as String,
        ),
    ],
  );
  _validate(manifest);
  return manifest;
}

final _safeKey = RegExp(r'^[a-z0-9][a-z0-9._-]*$');
final _safeLang = RegExp(r'^[a-z]{2,3}$');

/// Rejects manifest keys/languages that could write outside assets/audio/.
void _validate(_Manifest m) {
  final base = Directory(_abs('assets/audio')).absolute.uri.normalizePath();
  for (final lang in m.languages) {
    if (!_safeLang.hasMatch(lang)) _fail('Unsafe language in manifest: $lang');
  }
  for (final e in m.entries) {
    if (!_safeKey.hasMatch(e.key) || e.key.contains('..')) {
      _fail('Unsafe key in manifest: ${e.key}');
    }
    for (final lang in m.languages) {
      final p = File(_abs(m.pathOf(lang, e.key))).absolute.uri.normalizePath();
      if (!p.path.startsWith(base.path)) {
        _fail('Output path escapes assets/audio/: ${m.pathOf(lang, e.key)}');
      }
    }
  }
}

Map<String, String> _opts(List<String> args, Set<String> flags) {
  final out = <String, String>{};
  for (var i = 0; i < args.length; i++) {
    final a = args[i];
    if (!a.startsWith('--')) _fail('Unexpected argument: $a');
    final name = a.substring(2);
    if (flags.contains(name)) {
      out[name] = 'true';
    } else {
      if (i + 1 >= args.length) _fail('Option --$name needs a value');
      out[name] = args[++i];
    }
  }
  return out;
}

String _lang(Map<String, String> o, _Manifest m) {
  final l = o['lang'];
  if (l == null || !m.languages.contains(l)) {
    _fail('--lang must be one of ${m.languages.join(', ')}');
  }
  return l;
}

void _status(List<String> args) {
  final o = _opts(args, {'strict'});
  final m = _load();
  var problems = 0;
  for (final lang in m.languages) {
    final expected = {for (final e in m.entries) m.pathOf(lang, e.key)};
    final dir = Directory(_abs('assets/audio/$lang'));
    final present = <String>{
      if (dir.existsSync())
        for (final f in dir.listSync(recursive: true))
          if (f is File && f.path.endsWith('.mp3'))
            f.path.replaceAll(r'\', '/').substring(_root.length + 1),
    };
    final missing = (expected.difference(present).toList()..sort());
    final extra = (present.difference(expected).toList()..sort());
    stdout.writeln(
      '[$lang] ${expected.length - missing.length}/${expected.length} present, '
      '${missing.length} missing, ${extra.length} extra',
    );
    for (final p in missing) {
      stdout.writeln('  MISSING $p');
    }
    for (final p in extra) {
      stdout.writeln('  EXTRA   $p');
    }
    problems += missing.length + extra.length;
  }
  for (final s in m.sfx) {
    final ok = File(_abs(s)).existsSync();
    stdout.writeln('[sfx] ${ok ? 'present' : 'MISSING'} $s');
    if (!ok) problems++;
  }
  if (o.containsKey('strict') && problems > 0) exit(1);
}

String _csvCell(String s) => '"${s.replaceAll('"', '""')}"';

void _script(List<String> args) {
  final o = _opts(args, {'missing'});
  final m = _load();
  final lang = _lang(o, m);
  final onlyMissing = o.containsKey('missing');
  final md = (o['format'] ?? 'csv') == 'md';
  final rows = [
    for (final e in m.entries)
      if (!onlyMissing || !File(_abs(m.pathOf(lang, e.key))).existsSync()) e,
  ];
  final b = StringBuffer();
  if (md) {
    b.writeln('| # | file | text ($lang) |');
    b.writeln('|---|------|------|');
    for (var i = 0; i < rows.length; i++) {
      final e = rows[i];
      b.writeln(
        '| ${i + 1} | `${m.pathOf(lang, e.key)}` | '
        '${e.text(lang).replaceAll('|', r'\|').replaceAll('\n', ' ')} |',
      );
    }
  } else {
    b.writeln('number,key,file,source,text');
    for (var i = 0; i < rows.length; i++) {
      final e = rows[i];
      b.writeln(
        '${i + 1},${_csvCell(e.key)},${_csvCell(m.pathOf(lang, e.key))},'
        '${_csvCell(e.source)},${_csvCell(e.text(lang))}',
      );
    }
  }
  final out = o['out'];
  if (out == null) {
    stdout.write(b);
  } else {
    File(out)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(b.toString());
    stdout.writeln('Wrote ${rows.length} rows to $out');
  }
}

Future<void> _run(
  String exe,
  List<String> args, {
  Map<String, String>? env,
}) async {
  final r = await Process.run(exe, args, environment: env);
  if (r.exitCode != 0) {
    throw ProcessException(exe, args, '${r.stderr}', r.exitCode);
  }
}

Future<bool> _has(String exe) async {
  try {
    final r = await Process.run('which', [exe]);
    return r.exitCode == 0;
  } on ProcessException {
    return false;
  }
}

Future<void> _generate(List<String> args) async {
  final o = _opts(args, {'force', 'dry-run'});
  final m = _load();
  final lang = _lang(o, m);
  final engine = o['engine'];
  final force = o.containsKey('force');
  final dry = o.containsKey('dry-run');
  if (engine != 'say' && engine != 'cmd') {
    _fail('--engine must be say or cmd');
  }
  if (engine == 'say') {
    if (lang == 'kk' && !o.containsKey('voice')) {
      _fail(
        'macOS has no Kazakh voice. Kazakh audio must be recorded by a native '
        'speaker (use `script --lang kk`) or generated with an external TTS '
        'via --engine cmd. To force a stand-in voice, pass --voice <name>.',
      );
    }
    if (!Platform.isMacOS) _fail('--engine say works on macOS only.');
    if (!dry && !await _has('say')) _fail('`say` not found.');
    if (!dry && !await _has('ffmpeg')) {
      _fail('`ffmpeg` not found. Install it (e.g. `brew install ffmpeg`).');
    }
  } else if (o['template'] == null) {
    _fail(
      '--engine cmd needs --template \'<command using \$KADAM_TEXT '
      '\$KADAM_OUT\\>\'',
    );
  }
  final voice = o['voice'] ?? 'Milena'; // ru placeholder voice on macOS
  final tmp = Directory.systemTemp.createTempSync('kadam_audio_');
  var done = 0, skipped = 0;
  try {
    for (final e in m.entries) {
      final out = m.pathOf(lang, e.key);
      if (!force && File(_abs(out)).existsSync()) {
        skipped++;
        continue;
      }
      if (dry) {
        stdout.writeln('would generate $out');
        continue;
      }
      File(_abs(out)).parent.createSync(recursive: true);
      if (engine == 'say') {
        final aiff = '${tmp.path}/${e.key}.aiff';
        await _run('say', ['-v', voice, '-o', aiff, '--', e.text(lang)]);
        await _run('ffmpeg', [
          '-y', '-loglevel', 'error', '-i', aiff,
          '-codec:a', 'libmp3lame', '-q:a', '4', _abs(out), //
        ]);
      } else {
        await _run(
          'sh',
          ['-c', o['template']!],
          env: {
            'KADAM_TEXT': e.text(lang),
            'KADAM_OUT': _abs(out),
            'KADAM_LANG': lang,
            'KADAM_KEY': e.key,
          },
        );
      }
      done++;
      stdout.writeln('generated $out');
    }
  } finally {
    tmp.deleteSync(recursive: true);
  }
  stdout.writeln('Done: $done generated, $skipped already present.');
  if (engine == 'say') {
    stdout.writeln(
      'NOTE: system TTS is a placeholder; replace with a real recording or '
      'a better TTS before release.',
    );
  }
}

Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    _fail('Usage: audio_tool.dart status|script|generate [options]');
  }
  final rest = [...args.sublist(1)];
  final r = rest.indexOf('--root');
  if (r >= 0) {
    if (r + 1 >= rest.length) _fail('Option --root needs a value');
    _root = rest[r + 1].replaceAll(RegExp(r'/+$'), '');
    rest.removeRange(r, r + 2);
  }
  switch (args.first) {
    case 'status':
      _status(rest);
    case 'script':
      _script(rest);
    case 'generate':
      await _generate(rest);
    default:
      _fail('Unknown command ${args.first}');
  }
}
