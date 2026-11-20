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

  group('voices.json', () {
    // Logs "<key> <lang> <voice env>" per template run, then writes the output.
    const logTemplate =
        r'printf "%s %s kk=%s ru=%s\n" "$KADAM_KEY" "$KADAM_LANG" '
        r'"$KADAM_TTS_VOICE_KK" "$KADAM_TTS_VOICE_RU" >> "$KADAM_OUT.log"; '
        r'printf x > "$KADAM_OUT"';

    void writeVoices(Object config) =>
        File('${root.path}/tool/audio/voices.json')
            .writeAsStringSync(jsonEncode(config));

    Future<ProcessResult> gen(
      String lang,
      String template, [
      List<String>? x,
    ]) => _tool(root.path, [
      'generate', '--engine', 'cmd', '--lang', lang, //
      '--template', template, ...?x,
    ]);

    String? callerKey() => entries
        .map((e) => e['key'] as String)
        .where((k) => k.startsWith('cyber.') && k.endsWith('.caller'))
        .firstOrNull;

    test(
      'rule voices reach the template per key, defaults elsewhere',
      () async {
        final caller = callerKey()!;
        File('tool/audio/voices.json')
            .copySync('${root.path}/tool/audio/voices.json');
        final r = await gen('ru', logTemplate, ['--only', '$caller,$firstKey']);
        expect(r.exitCode, 0, reason: '${r.stderr}');
        String log(String k) =>
            File('${root.path}/assets/audio/ru/$k.mp3.log').readAsStringSync();
        expect(log(caller), contains('ru=ru-RU-DmitryNeural'));
        expect(log(firstKey), contains('ru=ru-RU-SvetlanaNeural'));
        final k = await gen('kk', logTemplate, ['--only', caller]);
        expect(k.exitCode, 0, reason: '${k.stderr}');
        expect(
          File('${root.path}/assets/audio/kk/$caller.mp3.log')
              .readAsStringSync(),
          contains('kk=kk-KZ-DauletNeural'),
        );
      },
    );

    test('--only generates just the matching keys', () async {
      final r = await gen('ru', 'printf x > "\$KADAM_OUT"', [
        '--only',
        firstKey,
      ]);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      final files = Directory('${root.path}/assets/audio/ru').listSync();
      expect(files.map((f) => f.path.split('/').last), ['$firstKey.mp3']);
      final bad = await gen('ru', 'true', ['--only', 'no.such.*']);
      expect(bad.exitCode, 2);
      expect(bad.stderr as String, contains('matches no manifest key'));
    });

    test('invalid configs are rejected before anything is written', () async {
      final good = {
        'version': 1,
        'defaults': {'kk': 'kk-KZ-AigulNeural'},
      };
      final cases = <String, Object>{
        'unknown manifest key': {
          ...good,
          'segmented': {
            'no.such.key': {
              'pauseMs': 100,
              'segments': [
                {'lang': 'kk', 'voice': 'kk-KZ-AigulNeural', 'text': 'a'},
                {'lang': 'ru', 'voice': 'ru-RU-DmitryNeural', 'text': 'b'},
              ],
            },
          },
        },
        'non-empty string': {
          'version': 1,
          'defaults': {'kk': ''},
        },
        'must be one of kk, ru': {
          'version': 1,
          'segmented': {
            firstKey: {
              'segments': [
                {'lang': 'en', 'voice': 'en-US-AriaNeural', 'text': 'a'},
                {'lang': 'ru', 'voice': 'ru-RU-DmitryNeural', 'text': 'b'},
              ],
            },
          },
        },
        'matches no manifest key': {
          'version': 1,
          'rules': [
            {
              'match': 'nothing.*',
              'voices': {'ru': 'ru-RU-DmitryNeural'},
            },
          ],
        },
        'unsafe voice': {
          'version': 1,
          'defaults': {'ru': r'x; rm -rf /'},
        },
      };
      for (final c in cases.entries) {
        writeVoices(c.value);
        final r = await gen('ru', 'printf x > "\$KADAM_OUT"');
        expect(r.exitCode, isNot(0), reason: c.key);
        expect(r.stderr as String, contains(c.key), reason: c.key);
        expect(Directory('${root.path}/assets/audio/ru').listSync(), isEmpty);
      }
      File('${root.path}/tool/audio/voices.json').writeAsStringSync('{nope');
      final r = await gen('ru', 'true');
      expect(r.exitCode, isNot(0));
      expect(r.stderr as String, contains('not valid JSON'));
    });

    test('segmented key runs per segment and joins with ffmpeg', () async {
      if (Process.runSync('which', ['ffmpeg']).exitCode != 0 ||
          Process.runSync('which', ['ffprobe']).exitCode != 0) {
        markTestSkipped('ffmpeg/ffprobe not installed');
        return;
      }
      writeVoices({
        'version': 1,
        'defaults': {'kk': 'kk-KZ-AigulNeural', 'ru': 'ru-RU-SvetlanaNeural'},
        'segmented': {
          firstKey: {
            'pauseMs': 400,
            'segments': [
              {'lang': 'kk', 'voice': 'kk-KZ-AigulNeural', 'text': 'bir'},
              {'lang': 'ru', 'voice': 'ru-RU-DmitryNeural', 'text': 'dva'},
            ],
          },
        },
      });
      // Logs env, then makes a 0.5 s tone (stand-in for edge-tts output).
      const tpl =
          r'printf "%s|%s|%s|%s\n" "$KADAM_LANG" "$KADAM_TEXT" '
          r'"$KADAM_TTS_VOICE_KK" "$KADAM_TTS_VOICE_RU" >> "$KADAM_OUT.log"; '
          r'ffmpeg -y -loglevel error -f lavfi -i sine=frequency=440:duration=0.5 '
          r'-ar 24000 -ac 1 -b:a 48k "$KADAM_OUT"';
      // The log sits next to a part file in tmp, so point it at a fixed place.
      final logPath = '${root.path}/seg.log';
      final r = await gen(
        'kk',
        tpl.replaceAll(r'"$KADAM_OUT.log"', '"$logPath"'),
        ['--only', firstKey],
      );
      expect(r.exitCode, 0, reason: '${r.stderr}');
      final lines = File(logPath).readAsLinesSync();
      expect(lines.length, 2);
      expect(lines[0], startsWith('kk|bir|kk-KZ-AigulNeural|'));
      expect(lines[1], contains('ru|dva|'));
      expect(lines[1], endsWith('|ru-RU-DmitryNeural'));
      final out = '${root.path}/assets/audio/kk/$firstKey.mp3';
      final probe = Process.runSync('ffprobe', [
        '-v',
        'error',
        '-show_entries',
        'format=duration:stream=sample_rate,channels', //
        '-of', 'default=nw=1', out,
      ]);
      expect(probe.exitCode, 0, reason: '${probe.stderr}');
      final text = probe.stdout as String;
      final dur = double.parse(
        RegExp(r'duration=([\d.]+)').firstMatch(text)![1]!,
      );
      expect(dur, inInclusiveRange(1.3, 1.7)); // 0.5 + 0.4 pause + 0.5
      expect(text, contains('sample_rate=24000'));
      expect(text, contains('channels=1'));
      // No temp/part files left in the audio dir.
      final names = Directory('${root.path}/assets/audio/kk')
          .listSync()
          .map((f) => f.path.split('/').last);
      expect(names, ['$firstKey.mp3']);
    });

    test('segments are trimmed so the gap equals pauseMs', () async {
      if (Process.runSync('which', ['ffmpeg']).exitCode != 0) {
        markTestSkipped('ffmpeg not installed');
        return;
      }
      writeVoices({
        'version': 1,
        'segmented': {
          firstKey: {
            'pauseMs': 400,
            'segments': [
              {'lang': 'kk', 'voice': 'kk-KZ-AigulNeural', 'text': 'bir'},
              {'lang': 'ru', 'voice': 'ru-RU-DmitryNeural', 'text': 'dva'},
            ],
          },
        },
      });
      // Like edge-tts: 0.2 s lead silence, 0.5 s tone, 0.9 s trail silence.
      const tpl =
          r'ffmpeg -y -loglevel error -f lavfi '
          r'-i "anullsrc=r=24000:cl=mono:d=0.2" -f lavfi '
          r'-i "sine=frequency=440:duration=0.5:sample_rate=24000" -f lavfi '
          r'-i "anullsrc=r=24000:cl=mono:d=0.9" '
          r'-filter_complex "[0:a][1:a][2:a]concat=n=3:v=0:a=1" '
          r'-ac 1 -b:a 48k "$KADAM_OUT"';
      final r = await gen('kk', tpl, ['--only', firstKey]);
      expect(r.exitCode, 0, reason: '${r.stderr}');
      final out = '${root.path}/assets/audio/kk/$firstKey.mp3';
      final sd = Process.runSync('ffmpeg', [
        '-hide_banner', '-i', out, //
        '-af', 'silencedetect=n=-40dB:d=0.1', '-f', 'null', '-',
      ]);
      final log = sd.stderr as String;
      final starts = RegExp(r'silence_start: (-?[\d.e-]+)')
          .allMatches(log)
          .map((m) => double.parse(m[1]!))
          .toList();
      final durs = RegExp(r'silence_duration: ([\d.]+)')
          .allMatches(log)
          .map((m) => double.parse(m[1]!))
          .toList();
      expect(durs.length, 1, reason: log);
      expect(durs.single, inInclusiveRange(0.3, 0.5), reason: log);
      expect(starts.single, greaterThan(0.1), reason: log);
      final total = double.parse(
        RegExp(r'Duration: (\d+):(\d+):([\d.]+)')
            .allMatches(log)
            .map(
              (m) =>
                  int.parse(m[1]!) * 3600 +
                  int.parse(m[2]!) * 60 +
                  double.parse(m[3]!),
            )
            .first
            .toString(),
      );
      expect(total, inInclusiveRange(1.25, 1.55), reason: log);
    });

    test(
      'segment text drifting from the manifest warns; status --strict fails',
      () async {
        File('tool/audio/voices.json')
            .copySync('${root.path}/tool/audio/voices.json');
        final ok = await _tool(root.path, ['status']);
        expect(ok.stderr as String, isNot(contains('WARNING')));
        final cfg = jsonDecode(
          File('${root.path}/tool/audio/voices.json').readAsStringSync(),
        ) as Map<String, dynamic>;
        final seg = (cfg['segmented'] as Map)['onb.welcome'] as Map;
        ((seg['segments'] as List).first as Map)['text'] =
            'Совсем другой текст';
        writeVoices(cfg);
        final r = await _tool(root.path, ['status', '--strict']);
        expect(r.exitCode, 1);
        expect(r.stderr as String, contains('WARNING'));
        expect(r.stderr as String, contains('onb.welcome'));
        final g = await gen('ru', 'true', [
          '--dry-run',
          '--only',
          'onb.welcome',
        ]);
        expect(g.stderr as String, contains('WARNING'));
      },
    );
  });
}
