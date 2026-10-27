import 'package:flutter/material.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/content/module.dart';

import 'lessons/bank_login_lesson.dart';
import 'lessons/order_certificate_lesson.dart';
import 'lessons/pay_utilities_lesson.dart';

/// Module 3 «Госуслуги и банк»: fictional «Демо Банк» and «Госуслуги-Демо».
final LearningModule govBankModule = LearningModule(
  id: 'govbank',
  title: const LocalizedText(
    kk: 'Мемлекеттік қызметтер және банк',
    ru: 'Госуслуги и банк',
  ),
  shortTitle: const LocalizedText(kk: 'Банк', ru: 'Банк'),
  description: const LocalizedText(
    kk: 'Банкке кіру, коммуналдық қызметті төлеу және анықтамаға тапсырыс беру',
    ru: 'Войти в банк, оплатить коммунальные услуги и заказать справку',
  ),
  icon: Icons.account_balance,
  lessons: const [bankLoginLesson, payUtilitiesLesson, orderCertificateLesson],
);
