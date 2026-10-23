import 'package:flutter/material.dart';
import 'package:kadam/core/core.dart';

import 'lessons/call_contact.dart';
import 'lessons/incoming_call.dart';
import 'lessons/send_photo.dart';
import 'lessons/send_text.dart';
import 'lessons/voice_message.dart';

/// Module 2 «Звонки и сообщения»: calls and the fictional messenger «Хабар».
/// Nothing is sent or recorded; all names and numbers are made up.
final LearningModule messengerModule = LearningModule(
  id: 'messenger',
  title: const LocalizedText(
    kk: 'Қоңыраулар мен хабарламалар',
    ru: 'Звонки и сообщения',
  ),
  shortTitle: const LocalizedText(kk: 'Қоңыраулар', ru: 'Звонки'),
  description: const LocalizedText(
    kk:
        'Жақындарыңызға қоңырау шалу, хабарлама, сурет және дауыс '
        'жіберу — оқу мессенджері «Хабар» арқылы.',
    ru:
        'Звонить близким, писать сообщения, отправлять фото и голос — '
        'в учебном мессенджере «Хабар».',
  ),
  icon: Icons.forum,
  lessons: const [
    callContactLesson,
    incomingCallLesson,
    sendTextLesson,
    sendPhotoLesson,
    voiceMessageLesson,
  ],
);
