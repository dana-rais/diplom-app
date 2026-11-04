import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:kadam/core/settings/settings_controller.dart';

import 'onboarding/onboarding_flow.dart';
import 'shell/home_shell.dart';

/// App entry for P8: `KadamMaterialApp(home: const RootGate())`. Shows
/// onboarding until `AppSettings.onboardingCompleted`, then [HomeShell].
class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) =>
      context.select<SettingsController, bool>(
        (s) => s.value.onboardingCompleted,
      )
      ? const HomeShell()
      : const OnboardingFlow();
}
