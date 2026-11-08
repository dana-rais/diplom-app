import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/modules.dart';
import 'core/app/app_scope.dart';
import 'core/app/app_services.dart';
import 'core/app/kadam_app.dart';
import 'engine/engine_lesson_launcher.dart';
import 'features/root_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  final services = await AppServices.create();
  runApp(
    AppScope(
      services: services,
      modules: buildCatalog(),
      launcher: const EngineLessonLauncher(),
      child: const KadamMaterialApp(home: RootGate()),
    ),
  );
}
