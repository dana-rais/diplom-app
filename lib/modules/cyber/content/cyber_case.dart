import 'package:kadam/core/content/localized_text.dart';

/// What the «situation» screen looks like.
enum CyberKind { call, sms, message }

/// A piece of the scam text; [marker] (1..3) outlines it in the breakdown.
class CasePart {
  const CasePart({required this.kk, required this.ru, this.marker});

  final String kk, ru;
  final int? marker;

  LocalizedText get text => LocalizedText(kk: kk, ru: ru);
}

/// One of three answers. Exactly the [risky] ones lead to «Так поступают
/// многие…»; the safe one to an affirming breakdown. [title] and [body] are
/// the header of the breakdown for this answer.
class CyberOption {
  const CyberOption({
    required this.label,
    required this.risky,
    required this.title,
    required this.body,
  });

  final LocalizedText label;
  final bool risky;
  final LocalizedText title, body;
}

/// A complete scam scenario: situation, three answers, breakdown, rule.
class CyberCase {
  const CyberCase({
    required this.id,
    required this.kind,
    required this.title,
    required this.intro,
    required this.sender,
    required this.senderSub,
    this.senderMarker,
    required this.parts,
    required this.choiceInstruction,
    required this.options,
    required this.notes,
    required this.rule,
  });

  /// Lesson id suffix: `cyber.<id>`.
  final String id;
  final CyberKind kind;
  final LocalizedText title, intro;

  /// Caller / sender name and the (fictional) number line under it.
  final LocalizedText sender, senderSub;

  /// Marker number put on the sender name in the breakdown, if any.
  final int? senderMarker;

  /// The scam text; concatenated it is what the caller «says».
  final List<CasePart> parts;
  final LocalizedText choiceInstruction;

  /// Exactly three options.
  final List<CyberOption> options;

  /// Explanations of markers 1..3 (index = marker - 1).
  final List<LocalizedText> notes;

  /// One-line rule.
  final LocalizedText rule;

  String get lessonId => 'cyber.$id';

  /// The caller line as plain text.
  LocalizedText get fullText => LocalizedText(
    kk: parts.map((p) => p.kk).join(),
    ru: parts.map((p) => p.ru).join(),
  );
}
