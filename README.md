# Қадам / Шаг

Offline Flutter trainer that teaches people 60+ to use a smartphone and digital
services. The learner practises in **safe simulators**, not in real apps: a
mistake costs nothing, the app shows the next step and explains what went
wrong. Interface and lessons are in Kazakh (kk) and Russian (ru).

Modules (21 lessons in total):

| Module | Lessons |
|---|---|
| Basic gestures | tap, double tap, long press, swipe, scroll, pinch zoom, drag |
| Calls and messenger «Хабар» | send text, call a contact, incoming call, voice message, send a photo |
| «Госуслуги-Демо» and «Демо Банк» | bank login (SMS + PIN), pay utilities with confirmation, order a certificate |
| Cybersecurity | six scam scenarios: situation, choice, breakdown; memo; «what to do if I already gave the code» |

Plus onboarding, Home (continue, module cards, repeat difficult), Progress with
achievements, and Settings (language, text size, theme, voice) with live preview.

All names, numbers and amounts inside the simulators are fictional. There are
no real brands or logos. The app needs no network: there is no INTERNET
permission in the main Android manifest.

## Run

Requirements: Flutter (Dart `^3.13.5`, see `pubspec.yaml`).

```sh
flutter pub get
flutter run                      # on a connected device or emulator
flutter run -d Pixel_7           # Android emulator named Pixel_7
flutter run -d chrome            # quick look in the browser
```

- Android: Android SDK and an emulator (e.g. AVD `Pixel_7`), or a device.
  `flutter build apk --debug` builds the APK.
- iOS: needs Xcode and **CocoaPods** (`sudo gem install cocoapods` or
  `brew install cocoapods`), then `flutter run -d <ios simulator>`.
- Web is only used as a cheap compile check (`flutter build web --release`).

The app locks to portrait. Localization sources are `lib/l10n/app_kk.arb` and
`app_ru.arb`; `flutter pub get` / `flutter gen-l10n` regenerate
`lib/l10n/generated/`.

## Tests and checks

```sh
flutter analyze
flutter test
dart format --output=none --set-exit-if-changed lib test tool
flutter build web --release
```

`flutter test` covers:

- `test/core`, `test/engine`, `test/modules/*`, `test/features`: unit and
  widget tests of each package (lesson rules R1-R7, scenes, screens).
- `test/integration`: whole-app checks.
  - `catalog_test.dart`: all modules pass `validateModule`; lesson ids, voice
    keys and achievement ids are consistent.
  - `sweep_test.dart`: every step of every lesson, through the real engine, at
    320x640 @2.0 text scale (kk, high contrast) and 360x800 @1.0 (ru, light),
    at help level 1 and 3: no layout errors, no truncated text, tap-target,
    label and contrast guidelines, unique targets.
  - `e2e_test.dart`, `gestures_e2e_test.dart`: onboarding, Home, open a lesson,
    finish it with real pointer gestures, progress persisted, resume.
  - `boot_test.dart`: zero audio files, PIN pad with spotlight.
  - `policy_test.dart`: offline policy (no INTERNET permission, no network
    packages, no URLs) and brand policy (no real brand names).
- `test/audio`: the audio manifest is up to date, the audio tool works.

## Project structure

```
lib/main.dart          composition root (AppServices, AppScope, RootGate)
lib/app/               module registry (modules.dart), audio manifest builder
lib/core/              content model, sim API for scenes, settings, progress,
                       audio, theme tokens, shared widgets
lib/engine/            lesson engine: LessonScreen, rules R1-R7, spotlight
lib/modules/           gestures, messenger, govbank, cyber (scenes + lessons)
lib/features/          onboarding, Home, module list, progress, settings
lib/l10n/              ARB files (kk, ru) + generated localizations
assets/audio/{kk,ru}/  recorded voice lines (mp3), assets/audio/sfx/
assets/fonts/          bundled Noto Sans (supports Kazakh)
tool/audio/            audio manifest, voices.json, audio_tool.dart, edge_tts.sh, setup_tts.sh, make_sfx.sh
test/                  see above
```

Modules never import the engine; the engine is reached through the
`LessonLauncher` interface. Lessons are data (`Lesson`, `LessonStep`) plus a
scene per step.

## Audio: record, check, ship

Voice is **pre-recorded**. The app plays `assets/audio/<lang>/<key>.mp3` and
shows «Озвучка недоступна» for any key whose file is missing, so the app works
with no audio at all. The success sound is `assets/audio/sfx/success.mp3`
(optional).

The list of required keys comes from the same code the engine uses
(`introKey`, `stepKey`, `hintKey`, `summaryKey`, `extraVoice`, core and shell UI
lines). It is stored in `tool/audio/audio_manifest.json` and a test fails if it
is stale.

1. **Regenerate the manifest** after any lesson/text change:
   `UPDATE_AUDIO_MANIFEST=1 flutter test test/audio/manifest_test.dart`
2. **Get the script** for the voice actor:
   `dart run tool/audio/audio_tool.dart script --lang kk --out build/script_kk.csv`
   (`--format md` for a Markdown table, `--missing` for files not yet recorded).
3. **Record** one mp3 per row. Save it as the path in the `file` column, e.g.
   `assets/audio/kk/gestures.tap.intro.mp3`.
4. **Check** what is missing or unexpected:
   `dart run tool/audio/audio_tool.dart status` (add `--strict` for a non-zero
   exit code when anything is missing or extra).

Placeholders and TTS (only `say` is fully offline; `--engine cmd` with edge-tts below
sends the text to Microsoft's online service):

- `dart run tool/audio/audio_tool.dart generate --engine say --lang ru`
  uses macOS `say` (voice Milena, change with `--voice`) and `ffmpeg`
  (`brew install ffmpeg`) to make placeholder Russian files. Existing files are
  kept unless `--force`; `--dry-run` only lists.
- **Kazakh has no macOS voice.** `kk` must be recorded by a native speaker, or
  produced by a TTS through `generate --engine cmd --lang kk --template '<command>'`.
  The command runs through `sh -c` per file (in the current directory, so run
  from the repository root) and receives `KADAM_TEXT`, `KADAM_OUT`,
  `KADAM_LANG`, `KADAM_KEY` as environment variables. The `--template` is
  executed as a shell command: treat it as trusted input (never paste one from
  an untrusted source). Kazakh copy and recordings should be reviewed by a
  native speaker.

### Generated voice with edge-tts (build-time only)

`tool/audio/edge_tts.sh` makes the mp3 files with the free
[`edge-tts`](https://pypi.org/project/edge-tts/) Python package. Voices:
**kk-KZ-AigulNeural** (kk) and **ru-RU-SvetlanaNeural** (ru), speech rate -10 %
(override with `KADAM_TTS_VOICE_KK`, `KADAM_TTS_VOICE_RU`, `KADAM_TTS_RATE`;
`KADAM_EDGE_TTS` points to another edge-tts binary and must be executable,
otherwise the script fails instead of falling back). No key or account needed.

The install is pinned: `tool/audio/requirements-tts.txt` lists edge-tts and all
dependencies with sha256 hashes (wheels only, `--require-hashes`). `setup_tts.sh`
prefers Python 3.12 (`/opt/homebrew/bin/python3.12`); the hashes cover macOS
arm64 and pure-python wheels for CPython 3.12-3.14. Interrupted runs may leave a
hidden `assets/audio/<lang>/.<name>.mp3.part.<pid>` file (git-ignored; delete it,
it would be bundled into the app).

**Note:** edge-tts is an unofficial client of Microsoft's Edge read-aloud
service, not a supported API. It may change or stop working, and its terms of
use are Microsoft's; check them before shipping the app publicly. Generated
files should still be reviewed by a native speaker.

From the repository root:

```
sh tool/audio/setup_tts.sh        # creates .venv-tts (git-ignored), installs edge-tts
dart run tool/audio/audio_tool.dart generate --engine cmd --lang kk --template 'sh tool/audio/edge_tts.sh'
dart run tool/audio/audio_tool.dart generate --engine cmd --lang ru --template 'sh tool/audio/edge_tts.sh'
dart run tool/audio/audio_tool.dart status --strict
sh tool/audio/make_sfx.sh         # success chime, ffmpeg only
```

#### Voices per line: `tool/audio/voices.json`

`generate --engine cmd` reads this versioned file and passes the voice to the
template as `KADAM_TTS_VOICE_KK` / `KADAM_TTS_VOICE_RU` for every key:

- `defaults`: voice per language (Aigul kk, Svetlana ru).
- `rules`: `match` is a glob on the key (`*` any characters, `?` one), `voices`
  gives a voice per language; the last matching rule wins. Currently
  `cyber.*.caller` (the scam caller lines) are read by **kk-KZ-DauletNeural** and
  **ru-RU-DmitryNeural**.
- `segmented`: a key spoken as several pieces. Each segment is `{lang, voice,
  text}` (`lang` is `kk` or `ru`); the template runs once per segment (to temp
  files, `KADAM_LANG` = the segment language), then ffmpeg joins them with
  `pauseMs` of silence into one mono 24 kHz / 48 kb/s mp3, written atomically.
  The same file is used for both languages. Only `onb.welcome` is bilingual:
  Kazakh «Сәлеметсіз бе! Тілді таңдаңыз.» (Aigul), 0.4 s pause, Russian
  «Здравствуйте! Выберите язык.» (Svetlana). Keep it in sync with the manifest
  text of `onb.welcome` by hand.

The file is validated before anything is generated: unknown keys, rules that
match nothing, empty or unsafe voice names and languages other than kk/ru are
errors. If it is absent the template's own voice defaults apply. `--engine say`
ignores `voices.json` and speaks the manifest text.

`generate` and `status` warn when a segment's text is no longer contained in the
manifest text of its key (`status --strict` then fails). Custom `--template`
commands should read the text from a file, as `edge_tts.sh` does, not pass
`$KADAM_TEXT` as an argv value (it could be parsed as an option).

`--only <glob>[,<glob>]` limits `generate` to matching keys (an unmatched glob is
an error), e.g. redo just the changed lines:

```
dart run tool/audio/audio_tool.dart generate --engine cmd --lang kk --template 'sh tool/audio/edge_tts.sh' --force --only 'onb.welcome,cyber.*.caller'
```

Existing files are skipped (`--force` to redo, `--dry-run` to list). Each file
is written only after a non-empty result; failures are retried up to 5 times
with backoff (the service sometimes returns no audio).

The network is used only by this build-time script on the developer machine.
The app itself stays offline (no INTERNET permission, policy test); the
generated mp3 files are bundled as assets.

All tool commands accept `--root <dir>` to work on another checkout (used by
the tests). After adding files, `flutter pub get` is not needed:
`assets/audio/kk/`, `ru/` and `sfx/` are declared as asset directories.

## Accessibility notes

- Text size steps 100 / 125 / 150 / 200 %; layouts are tested at 200 %
  (320x640). Scene content is clamped to 150 %, chrome never truncates text.
- High-contrast theme; scene text contrast is at least 4.5:1.
- Tap targets: at least 48 dp, main buttons 56 dp, primary 64 dp.
- Every icon has a text label or a semantics label; scenes expose semantic
  actions (e.g. long press, drag) for TalkBack / VoiceOver.
- No visible timers, lives or penalties; a miss is a calm hint
  («Почти получилось»), never a red cross. Help escalates by itself after two
  misses or 15 s of inactivity (text, then highlight, then a pointing finger).
- Reduce-motion is respected; audio and haptics can be switched off.
- Manual TalkBack / VoiceOver walkthrough on a device is still recommended.
