import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kadam/core/core.dart';

import '../messenger_texts.dart';
import '../widgets/msg_ui.dart';

/// How long the mic must be held before the recording counts (no real mic).
const kVoiceMinHold = Duration(seconds: 1);

/// Horizontal drag (dp) to the left that turns the recording into «cancel».
const kVoiceCancelDrag = 60.0;

/// Chat with a big microphone (`mic`). Simulated recording, nothing is
/// recorded. Reports:
/// - pointer down: `progress`;
/// - release after >= 1 s: `holdToRecord`;
/// - release after sliding left >= 60 dp: `swipeLeft` (cancel);
/// - release too early: `tap` (a soft miss).
/// The semantic long-press action reports `holdToRecord` directly.
class VoiceRecordScene extends SceneSpec {
  const VoiceRecordScene({this.cancelPractice = false});

  /// The step practises the cancel gesture (hint line mentions it).
  final bool cancelPractice;

  @override
  Widget build(BuildContext context, SceneContext ctx) =>
      _RecordView(ctx: ctx, cancelPractice: cancelPractice);
}

class _RecordView extends StatefulWidget {
  const _RecordView({required this.ctx, required this.cancelPractice});

  final SceneContext ctx;
  final bool cancelPractice;

  @override
  State<_RecordView> createState() => _RecordViewState();
}

enum _Result { none, sent, cancelled, tooShort }

class _RecordViewState extends State<_RecordView> {
  static const _idle = LocalizedText(
    kk: 'Микрофонды ұстап тұрыңыз',
    ru: 'Держите микрофон',
  );
  static const _idleCancel = LocalizedText(
    kk: 'Ұстап, солға сырғытыңыз',
    ru: 'Держите и смахните влево',
  );
  static const _recording = LocalizedText(
    kk: 'Жазылып жатыр…',
    ru: 'Идёт запись…',
  );
  static const _ready = LocalizedText(
    kk: 'Жіберу үшін босатыңыз',
    ru: 'Отпустите — отправится',
  );
  static const _cancelling = LocalizedText(
    kk: 'Босатыңыз — болдырмау',
    ru: 'Отпустите — отмена',
  );
  static const _sent = LocalizedText(kk: 'Жіберілді', ru: 'Отправлено');
  static const _cancelled = LocalizedText(
    kk: 'Жазба болдырылмады',
    ru: 'Запись отменена',
  );
  static const _tooShort = LocalizedText(
    kk: 'Ұзағырақ ұстаңыз',
    ru: 'Держите дольше',
  );

  Timer? _timer;
  bool _down = false;
  bool _holdReady = false;
  bool _cancel = false;
  double _dx = 0;
  _Result _result = _Result.none;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onDown(PointerDownEvent e) {
    _timer?.cancel();
    _timer = Timer(kVoiceMinHold, () {
      if (mounted && _down) setState(() => _holdReady = true);
    });
    setState(() {
      _down = true;
      _holdReady = false;
      _cancel = false;
      _dx = 0;
      _result = _Result.none;
    });
    widget.ctx.report(const UserAction('mic', GestureKind.progress));
  }

  void _onMove(PointerMoveEvent e) {
    if (!_down) return;
    _dx += e.delta.dx;
    final cancel = _dx <= -kVoiceCancelDrag;
    if (cancel != _cancel) setState(() => _cancel = cancel);
  }

  void _onUp(PointerUpEvent e) {
    if (!_down) return;
    _timer?.cancel();
    final cancelled = _cancel;
    final ready = _holdReady;
    setState(() {
      _down = false;
      _holdReady = false;
      _cancel = false;
      _result = cancelled
          ? _Result.cancelled
          : ready
          ? _Result.sent
          : _Result.tooShort;
    });
    final ctx = widget.ctx;
    if (cancelled) {
      ctx.report(const UserAction('mic', GestureKind.swipeLeft));
    } else if (ready) {
      ctx.report(const UserAction('mic', GestureKind.holdToRecord));
    } else {
      ctx.report(const UserAction('mic', GestureKind.tap));
    }
  }

  void _onCancelEvent(PointerCancelEvent e) {
    _timer?.cancel();
    setState(() {
      _down = false;
      _holdReady = false;
      _cancel = false;
    });
  }

  LocalizedText get _status {
    if (_down) {
      if (_cancel) return _cancelling;
      return _holdReady ? _ready : _recording;
    }
    return switch (_result) {
      _Result.sent => _sent,
      _Result.cancelled => _cancelled,
      _Result.tooShort => _tooShort,
      _Result.none => widget.cancelPractice ? _idleCancel : _idle,
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = MsgColors.of(context);
    final ctx = widget.ctx;
    final active = _down;
    final bg = _cancel
        ? c.red
        : active
        ? c.green
        : c.accent;
    final fg = _cancel
        ? c.onRed
        : active
        ? c.onGreen
        : c.onAccent;
    return SceneBody(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            ctx.t(_status),
            textAlign: TextAlign.center,
            style: AppTypography.badge.copyWith(color: c.text),
          ),
          const SizedBox(height: AppSizes.s8),
          Center(
            child: SimTarget(
              id: 'mic',
              shape: TargetShape.circle,
              child: Semantics(
                button: true,
                label: ctx.t(kLabelMic),
                excludeSemantics: true,
                onLongPress: () => ctx.report(
                  const UserAction('mic', GestureKind.holdToRecord),
                ),
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: _onDown,
                  onPointerMove: _onMove,
                  onPointerUp: _onUp,
                  onPointerCancel: _onCancelEvent,
                  child: Container(
                    width: AppSizes.pinKey,
                    height: AppSizes.pinKey,
                    decoration: BoxDecoration(
                      color: bg,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: c.hc ? c.text : bg,
                        width: AppSizes.outline,
                      ),
                    ),
                    child: Icon(Icons.mic, color: fg, size: 40),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A sent voice message with a play button (`play`, tap).
class VoicePlayScene extends SceneSpec {
  const VoicePlayScene();

  @override
  Widget build(BuildContext context, SceneContext ctx) => _PlayView(ctx: ctx);
}

class _PlayView extends StatefulWidget {
  const _PlayView({required this.ctx});

  final SceneContext ctx;

  @override
  State<_PlayView> createState() => _PlayViewState();
}

class _PlayViewState extends State<_PlayView> {
  static const _title = LocalizedText(
    kk: 'Дыбыстық хабарлама',
    ru: 'Голосовое сообщение',
  );
  static const _listen = LocalizedText(kk: 'Тыңдау', ru: 'Слушать');
  static const _stop = LocalizedText(kk: 'Тоқтату', ru: 'Остановить');

  bool _playing = false;

  @override
  Widget build(BuildContext context) {
    final c = MsgColors.of(context);
    final ctx = widget.ctx;
    return SceneBody(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChatHeader(ctx.t(kNameAigerim)),
          const SizedBox(height: AppSizes.s8),
          Bubble(
            mine: true,
            child: Row(
              children: [
                MsgIconButton(
                  id: 'play',
                  icon: _playing ? Icons.stop : Icons.play_arrow,
                  semanticsLabel: ctx.t(_playing ? _stop : _listen),
                  background: c.accent,
                  foreground: c.onAccent,
                  onTap: () {
                    setState(() => _playing = !_playing);
                    ctx.report(const UserAction('play', GestureKind.tap));
                  },
                ),
                const SizedBox(width: AppSizes.s8),
                Expanded(
                  child: Text(
                    ctx.t(_title),
                    style: AppTypography.small.copyWith(color: c.onOutBubble),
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
