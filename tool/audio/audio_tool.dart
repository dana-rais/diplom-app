// Audio workflow helper for Қадам / Шаг. Pure dart:io, no network.
//
//   dart run tool/audio/audio_tool.dart status [--strict]   (all: [--root dir])
//   dart run tool/audio/audio_tool.dart script --lang kk [--format csv|md] [--out file] [--missing]
//   dart run tool/audio/audio_tool.dart generate --engine say|cmd --lang ru [--force] [--dry-run] [--only glob[,glob]]
//       say : macOS `say` + `ffmpeg` (placeholder voice; ru only by default)
//       cmd : --template '<shell command>' using env KADAM_TEXT, KADAM_OUT,
//             KADAM_LANG, KADAM_KEY (an external/offline TTS you provide) and,
//             from tool/audio/voices.json, KADAM_TTS_VOICE_KK / _RU.
//             Segmented keys (voices.json) run the template once per segment
//             and are joined with ffmpeg. `say` ignores voices.json.
//
// The manifest tool/audio/audio_manifest.json is generated from the app code:
//   UPDATE_AUDIO_MANIFEST=1 flutter test test/audio/manifest_test.dart
// Run all commands from the repository root.
import 'dart:convert';
import 'dart:io';

const _manifestPath = 'tool/audio/audio_manifest.json';
const _voicesPath = 'tool/audio/voices.json';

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

class _Segment {
  _Segment(this.lang, this.voice, this.text);
  final String lang, voice, text;
}

class _Rule {
  _Rule(this.match, this.voices);
  final String match;
  final Map<String, String> voices;
  late final RegExp re = _glob(match);
}

class _Segmented {
  _Segmented(this.segments, this.pauseMs);
  final List<_Segment> segments;
  final int pauseMs;
}

/// tool/audio/voices.json: which TTS voice speaks which key.
class _Voices {
  _Voices(this.defaults, this.rules, this.segmented);
  static final empty = _Voices({}, [], {});
  final Map<String, String> defaults;
  final List<_Rule> rules;
  final Map<String, _Segmented> segmented;

  /// Voice for [key] in [lang]: the last matching rule wins, then the default.
  String? voiceFor(String key, String lang) {
    String? v = defaults[lang];
    for (final r in rules) {
      if (r.voices.containsKey(lang) && r.re.hasMatch(key)) v = r.voices[lang];
    }
    return v;
  }
}

/// Glob over keys: `*` = any characters, `?` = one character.
RegExp _glob(String g) {
  final b = StringBuffer('^');
  for (final c in g.split('')) {
    b.write(switch (c) {
      '*' => '.*',
      '?' => '.',
      _ => RegExp.escape(c),
    });
  }
  return RegExp('$b\$');
}

final _safeVoice = RegExp(r'^[A-Za-z]{2,3}-[A-Za-z]{2,4}-[A-Za-z0-9]+$');
const _segLangs = ['kk', 'ru'];

_Voices _loadVoices(_Manifest m) {
  final f = File(_abs(_voicesPath));
  if (!f.existsSync()) return _Voices.empty;
  Never bad(String why) => _fail('Invalid $_voicesPath: $why');
  final Object? raw;
  try {
    raw = jsonDecode(f.readAsStringSync());
  } on FormatException catch (e) {
    bad('not valid JSON (${e.message})');
  }
  if (raw is! Map<String, dynamic>) bad('top level must be an object');
  if (raw['version'] != 1) bad('"version" must be 1');
  const known = {'version', 'defaults', 'rules', 'segmented'};
  for (final k in raw.keys) {
    if (!known.contains(k)) bad('unknown top-level field "$k"');
  }

  String voice(Object? v, String ctx) {
    if (v is! String || v.isEmpty) {
      bad('$ctx: voice must be a non-empty string');
    }
    if (!_safeVoice.hasMatch(v)) bad('$ctx: unsafe voice name "$v"');
    return v;
  }

  Map<String, String> voiceMap(Object? v, String ctx) {
    if (v is! Map<String, dynamic> || v.isEmpty) {
      bad('$ctx must be a non-empty object {lang: voice}');
    }
    final out = <String, String>{};
    for (final e in v.entries) {
      if (!_segLangs.contains(e.key)) {
        bad('$ctx: language "${e.key}" must be one of ${_segLangs.join(', ')}');
      }
      out[e.key] = voice(e.value, '$ctx.${e.key}');
    }
    return out;
  }

  final defaults = raw['defaults'] == null
      ? <String, String>{}
      : voiceMap(raw['defaults'], 'defaults');
  final rules = <_Rule>[];
  final rawRules = raw['rules'] ?? const [];
  if (rawRules is! List) bad('"rules" must be an array');
  for (var i = 0; i < rawRules.length; i++) {
    final r = rawRules[i];
    if (r is! Map<String, dynamic>) bad('rules[$i] must be an object');
    final match = r['match'];
    if (match is! String || match.isEmpty) {
      bad('rules[$i].match must be a non-empty string');
    }
    final rule = _Rule(match, voiceMap(r['voices'], 'rules[$i].voices'));
    if (!m.entries.any((e) => rule.re.hasMatch(e.key))) {
      bad('rules[$i].match "$match" matches no manifest key');
    }
    rules.add(rule);
  }
  final segmented = <String, _Segmented>{};
  final rawSeg = raw['segmented'] ?? const {};
  if (rawSeg is! Map<String, dynamic>) bad('"segmented" must be an object');
  final keys = {for (final e in m.entries) e.key};
  for (final e in rawSeg.entries) {
    final ctx = 'segmented.${e.key}';
    if (!keys.contains(e.key)) bad('$ctx: unknown manifest key');
    final v = e.value;
    if (v is! Map<String, dynamic>) bad('$ctx must be an object');
    final pause = v['pauseMs'] ?? 0;
    if (pause is! int || pause < 0 || pause > 5000) {
      bad('$ctx.pauseMs must be an integer 0..5000');
    }
    final list = v['segments'];
    if (list is! List || list.length < 2) {
      bad('$ctx.segments must list at least 2 segments');
    }
    final segs = <_Segment>[];
    for (var i = 0; i < list.length; i++) {
      final s = list[i];
      if (s is! Map<String, dynamic>) {
        bad('$ctx.segments[$i] must be an object');
      }
      final lang = s['lang'];
      if (!_segLangs.contains(lang)) {
        bad('$ctx.segments[$i].lang must be one of ${_segLangs.join(', ')}');
      }
      final text = s['text'];
      if (text is! String || text.trim().isEmpty) {
        bad('$ctx.segments[$i].text must be a non-empty string');
      }
      segs.add(
        _Segment(lang as String, voice(s['voice'], '$ctx.segments[$i]'), text),
      );
    }
    segmented[e.key] = _Segmented(segs, pause);
  }
  return _Voices(defaults, rules, segmented);
}

List<String> _tokens(String t) =>
    t.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

/// Segmented keys whose segment text is no longer part of the manifest text
/// (words in order, whitespace and case ignored): the app text changed but
/// voices.json was not updated.
List<String> _drift(_Manifest m, _Voices voices) {
  final out = <String>[];
  for (final e in voices.segmented.entries) {
    final entry = m.entries.firstWhere((x) => x.key == e.key);
    for (final s in e.value.segments) {
      final have = _tokens(entry.text(s.lang));
      var i = 0;
      for (final w in _tokens(s.text)) {
        while (i < have.length && have[i] != w) {
          i++;
        }
        if (i == have.length) {
          out.add(e.key);
          break;
        }
        i++;
      }
      if (out.contains(e.key)) break;
    }
  }
  return out;
}

void _warnDrift(_Manifest m, _Voices voices) {
  for (final k in _drift(m, voices)) {
    stderr.writeln(
      'WARNING: segmented text of $k in $_voicesPath no longer matches its '
      'manifest text; update voices.json.',
    );
  }
}

/// `--only` filter: comma-separated key globs.
List<RegExp> _onlyFilter(String? only, _Manifest m) {
  if (only == null) return const [];
  final globs = only.split(',').map((g) => g.trim()).toList();
  if (globs.any((g) => g.isEmpty)) _fail('--only has an empty pattern');
  final res = <RegExp>[];
  for (final g in globs) {
    final re = _glob(g);
    if (!m.entries.any((e) => re.hasMatch(e.key))) {
      _fail('--only "$g" matches no manifest key');
    }
    res.add(re);
  }
  return res;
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
  final voices = _loadVoices(m);
  final drift = _drift(m, voices);
  _warnDrift(m, voices);
  var problems = drift.length;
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

Map<String, String> _cmdEnv(
  _Voices voices,
  _Entry e,
  String lang,
  String text,
  String out, {
  String? voice,
}) {
  final v = voice ?? voices.voiceFor(e.key, lang);
  return {
    'KADAM_TEXT': text,
    'KADAM_OUT': out,
    'KADAM_LANG': lang,
    'KADAM_KEY': e.key,
    'KADAM_TTS_VOICE_${lang.toUpperCase()}': ?v,
  };
}

/// Output format of joined files; matches the edge-tts mp3 files.
const _joinRate = '24000', _joinBitrate = '48k';

/// Trims the lead/trail silence edge-tts pads around each clip, so the gap
/// between segments is exactly `pauseMs`. No stop_periods: that would also cut
/// pauses inside a segment.
const _trimSilence =
    'silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.02,'
    'areverse,'
    'silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.02,'
    'areverse';

/// Runs the template once per segment (temp files, KADAM_LANG = segment
/// language), then joins the parts with [pauseMs] of silence into [out]
/// (a mono mp3) with ffmpeg. [out] appears atomically.
Future<void> _generateSegmented(
  String template,
  _Entry e,
  _Segmented seg,
  _Voices voices,
  String out,
  Directory tmp,
) async {
  if (!await _has('ffmpeg')) {
    _fail('`ffmpeg` not found (needed to join segments of ${e.key}).');
  }
  final parts = <String>[];
  for (var i = 0; i < seg.segments.length; i++) {
    final s = seg.segments[i];
    final part = '${tmp.path}/${e.key}.$i.mp3';
    await _run('sh', [
      '-c',
      template,
    ], env: _cmdEnv(voices, e, s.lang, s.text, part, voice: s.voice));
    if (!File(part).existsSync() || File(part).lengthSync() == 0) {
      throw ProcessException('sh', [
        '-c',
        template,
      ], 'segment $i of ${e.key} produced no output');
    }
    parts.add(part);
  }
  final pause = seg.pauseMs / 1000;
  final inputs = <String>[];
  final chain = StringBuffer();
  var n = 0;
  for (var i = 0; i < parts.length; i++) {
    if (i > 0 && seg.pauseMs > 0) {
      inputs.addAll([
        '-f', 'lavfi', '-t', '$pause', //
        '-i', 'anullsrc=r=$_joinRate:cl=mono',
      ]);
      n++;
    }
    inputs.addAll(['-f', 'mp3', '-protocol_whitelist', 'file', '-i', parts[i]]);
    chain.write(
      '[$n:a]aresample=$_joinRate,aformat=channel_layouts=mono,'
      '$_trimSilence[s$i];',
    );
    n++;
  }
  // Concat order: part, silence, part ... (silence input precedes its part).
  final order = StringBuffer();
  var idx = 0;
  for (var i = 0; i < parts.length; i++) {
    if (i > 0 && seg.pauseMs > 0) {
      order.write('[$idx:a]');
      idx++;
    }
    order.write('[s$i]');
    idx++;
  }
  final filter = '$chain${order}concat=n=$n:v=0:a=1[o]';
  final dir = File(out).parent.path;
  final base = out.substring(out.lastIndexOf('/') + 1);
  final partOut = '$dir/.$base.part.$pid';
  try {
    if (File(partOut).existsSync()) File(partOut).deleteSync();
    await _run('ffmpeg', [
      '-y', '-loglevel', 'error', ...inputs, //
      '-filter_complex', filter, '-map', '[o]',
      '-ac', '1', '-ar', _joinRate, '-codec:a', 'libmp3lame',
      '-b:a', _joinBitrate, '-f', 'mp3', partOut, //
    ]);
    File(partOut).renameSync(out);
  } finally {
    final p = File(partOut);
    if (p.existsSync()) p.deleteSync();
  }
}

Future<void> _generate(List<String> args) async {
  final o = _opts(args, {'force', 'dry-run'});
  final m = _load();
  final lang = _lang(o, m);
  final voices = _loadVoices(m);
  final only = _onlyFilter(o['only'], m);
  _warnDrift(m, voices);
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
      if (only.isNotEmpty && !only.any((re) => re.hasMatch(e.key))) continue;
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
      } else if (voices.segmented[e.key] case final seg?) {
        await _generateSegmented(
          o['template']!,
          e,
          seg,
          voices,
          _abs(out),
          tmp,
        );
      } else {
        await _run('sh', [
          '-c',
          o['template']!,
        ], env: _cmdEnv(voices, e, lang, e.text(lang), _abs(out)));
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
