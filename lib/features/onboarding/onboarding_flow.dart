import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:kadam/core/app/text_scale.dart';
import 'package:kadam/core/audio/voice_service.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/settings/app_settings.dart';
import 'package:kadam/core/settings/settings_controller.dart';
import 'package:kadam/core/sim_api/dashed_border.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/widgets/app_card.dart';
import 'package:kadam/core/widgets/feedback_banner.dart';
import 'package:kadam/core/widgets/labeled_back_button.dart';
import 'package:kadam/core/widgets/primary_button.dart';
import 'package:kadam/core/widgets/secondary_button.dart';
import 'package:kadam/core/widgets/step_indicator.dart';
import 'package:kadam/core/widgets/voice_button.dart';
import 'package:kadam/l10n/generated/app_localizations.dart';

import '../common/choice_row.dart';
import '../common/selectable_tile.dart';
import '../settings/settings_screen.dart' show textScaleName;

const _kDemoVoiceKey = 'onb.voice_demo';

/// First-run flow: language, text size, voice, theme, «Здесь можно
/// ошибаться», first tap. Every choice is saved and applied immediately; the
/// last screen sets `onboardingCompleted`, which makes `RootGate` show Home.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int _page = 0;

  void _go(int page) {
    context.read<VoiceService>().stop();
    setState(() => _page = page);
  }

  void _next() => _go(_page + 1);

  void _update(AppSettings Function(AppSettings) f) =>
      context.read<SettingsController>().update(f);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = context.watch<SettingsController>().value;
    final back = _page == 0 ? null : () => _go(_page - 1);
    final Widget page = switch (_page) {
      0 => _Scaffold(
        key: const ValueKey('onb0'),
        voiceKey: 'onb.welcome',
        title: l.onbWelcome,
        titleIcon: Icons.stairs,
        body: [
          Text(
            l.onbChooseLanguage,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSizes.s24),
          _LanguageButton(
            title: l.langKk,
            subtitle: l.langKkSub,
            onPressed: () {
              _update((v) => v.copyWith(language: AppLanguage.kk));
              _next();
            },
          ),
          const SizedBox(height: AppSizes.gap),
          _LanguageButton(
            title: l.langRu,
            subtitle: l.langRuSub,
            onPressed: () {
              _update((v) => v.copyWith(language: AppLanguage.ru));
              _next();
            },
          ),
          const SizedBox(height: AppSizes.gap),
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.people_outline, color: context.tokens.onSurface),
                const SizedBox(width: AppSizes.s12),
                Expanded(
                  child: Text(
                    l.onbHelperNote,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      1 => _Scaffold(
        key: const ValueKey('onb1'),
        onBack: back,
        voiceKey: 'onb.text',
        step: 1,
        title: l.onbTextQuestion,
        body: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.onbTextCurrent(textScaleName(l, s.textScale)),
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: context.tokens.onSurface2),
                ),
                const SizedBox(height: AppSizes.s12),
                Text(
                  l.onbTextBody,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ],
        footer: [
          PrimaryButton(label: l.onbTextYes, onPressed: _next),
          const SizedBox(height: AppSizes.gap),
          ChoiceRow(
            children: [
              SecondaryButton(
                label: l.onbTextSmaller,
                onPressed: s.textScale.index == 0
                    ? null
                    : () => _update(
                        (v) => v.copyWith(
                          textScale:
                              TextScaleStep.values[s.textScale.index - 1],
                        ),
                      ),
              ),
              SecondaryButton(
                label: l.onbTextBigger,
                onPressed: s.textScale.index == TextScaleStep.values.length - 1
                    ? null
                    : () => _update(
                        (v) => v.copyWith(
                          textScale:
                              TextScaleStep.values[s.textScale.index + 1],
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
      2 => _Scaffold(
        key: const ValueKey('onb2'),
        onBack: back,
        voiceKey: 'onb.voice',
        step: 2,
        title: l.onbVoiceQuestion,
        body: const [_VoiceDemo()],
        footer: [
          PrimaryButton(
            label: l.onbVoiceYes,
            onPressed: () {
              _update((v) => v.copyWith(voiceAutoPlay: true));
              _next();
            },
          ),
          const SizedBox(height: AppSizes.gap),
          SecondaryButton(
            label: l.onbVoiceNo,
            onPressed: () {
              _update((v) => v.copyWith(voiceAutoPlay: false));
              _next();
            },
          ),
        ],
      ),
      3 => _Scaffold(
        key: const ValueKey('onb3'),
        onBack: back,
        voiceKey: 'onb.theme',
        step: 3,
        title: l.onbThemeQuestion,
        body: [
          ChoiceRow(
            children: [
              _ThemeChoice(
                label: l.themeLight,
                mode: AppThemeMode.light,
                selected: s.theme == AppThemeMode.light,
                onTap: () =>
                    _update((v) => v.copyWith(theme: AppThemeMode.light)),
              ),
              _ThemeChoice(
                label: l.themeHighContrast,
                mode: AppThemeMode.highContrast,
                selected: s.theme == AppThemeMode.highContrast,
                onTap: () => _update(
                  (v) => v.copyWith(theme: AppThemeMode.highContrast),
                ),
              ),
            ],
          ),
        ],
        footer: [PrimaryButton(label: l.next, onPressed: _next)],
      ),
      4 => _Scaffold(
        key: const ValueKey('onb4'),
        onBack: back,
        voiceKey: 'onb.safe',
        step: 4,
        title: l.onbSafeTitle,
        titleIcon: Icons.verified_user,
        body: [
          AppCard(
            child: Text(
              l.onbSafeBody,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
        footer: [PrimaryButton(label: l.next, onPressed: _next)],
      ),
      _ => _FirstTapPage(
        key: const ValueKey('onb5'),
        onBack: back,
        onFinish: () => _update((v) => v.copyWith(onboardingCompleted: true)),
      ),
    };
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(_page - 1);
      },
      child: page,
    );
  }
}

/// Shared onboarding screen frame: top row (Назад, Озвучить), optional step
/// indicator, heading, scrolling body and a footer of actions. At large text
/// the footer scrolls with the body so nothing is cut off.
class _Scaffold extends StatelessWidget {
  const _Scaffold({
    super.key,
    required this.voiceKey,
    required this.title,
    required this.body,
    this.onBack,
    this.step,
    this.titleIcon,
    this.footer = const [],
  });

  final String voiceKey, title;
  final List<Widget> body, footer;
  final VoidCallback? onBack;
  final int? step;
  final IconData? titleIcon;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final theme = Theme.of(context).textTheme;
    final top = ChromeScale(
      child: Wrap(
        spacing: AppSizes.s12,
        runSpacing: AppSizes.s8,
        alignment: WrapAlignment.spaceBetween,
        children: [
          if (onBack != null) LabeledBackButton(onPressed: onBack),
          VoiceButton(audioKey: voiceKey),
        ],
      ),
    );
    final content = <Widget>[
      const SizedBox(height: AppSizes.s16),
      if (titleIcon != null) ...[
        DecoratedBox(
          decoration: BoxDecoration(
            color: t.primary,
            borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          ),
          child: SizedBox.square(
            dimension: 72,
            child: Icon(titleIcon, color: t.onPrimary, size: 40),
          ),
        ),
        const SizedBox(height: AppSizes.s16),
      ],
      if (step != null) ...[
        StepIndicator(current: step!, total: 4, label: l.onbSetupOf(step!, 4)),
        const SizedBox(height: AppSizes.s12),
      ],
      Semantics(header: true, child: Text(title, style: theme.headlineMedium)),
      const SizedBox(height: AppSizes.s16),
      ...body,
      const SizedBox(height: AppSizes.s16),
    ];
    const padding = EdgeInsets.all(AppSizes.s16);
    final Widget layout;
    if (isLargeText(context)) {
      layout = SingleChildScrollView(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [top, ...content, ...footer],
        ),
      );
    } else {
      layout = Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            top,
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: content,
                ),
              ),
            ),
            ...footer,
          ],
        ),
      );
    }
    return Scaffold(body: SafeArea(child: layout));
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({
    required this.title,
    required this.subtitle,
    required this.onPressed,
  });

  final String title, subtitle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      button: true,
      label: '$title. $subtitle',
      excludeSemantics: true,
      onTap: onPressed,
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.all(AppSizes.s16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.titleLarge?.copyWith(
                  color: context.tokens.onPrimary,
                ),
              ),
              Text(
                subtitle,
                style: theme.bodyMedium?.copyWith(
                  color: context.tokens.onPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.label,
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final AppThemeMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = mode == AppThemeMode.highContrast;
    return SelectableTile(
      selected: selected,
      semanticsLabel: label,
      onTap: onTap,
      padding: const EdgeInsets.all(AppSizes.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: hc ? Colors.black : AppTokens.light.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hc
                    ? AppTokens.highContrast.primary
                    : AppTokens.light.cardBorder,
                width: hc ? 3 : 2,
              ),
            ),
            child: const SizedBox(height: 36, width: double.infinity),
          ),
          const SizedBox(height: AppSizes.s12),
          Text(label, style: Theme.of(context).textTheme.labelLarge),
        ],
      ),
    );
  }
}

/// «Послушать пример»: plays one sample line, or shows the calm
/// «Озвучка недоступна» state when no recording exists.
class _VoiceDemo extends StatelessWidget {
  const _VoiceDemo();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final voice = context.watch<VoiceService>();
    final state = voice.stateOf(_kDemoVoiceKey);
    if (state == VoiceState.unavailable) {
      // The top-bar voice button already shows «Озвучка недоступна».
      return const SizedBox.shrink();
    }
    final playing = state == VoiceState.playing;
    return SecondaryButton(
      label: playing ? l.voiceStop : l.onbVoiceListen,
      icon: playing ? Icons.stop : Icons.volume_up,
      onPressed: () => voice.toggle(_kDemoVoiceKey),
    );
  }
}

class _FirstTapPage extends StatefulWidget {
  const _FirstTapPage({
    super.key,
    required this.onBack,
    required this.onFinish,
  });

  final VoidCallback? onBack;
  final VoidCallback onFinish;

  @override
  State<_FirstTapPage> createState() => _FirstTapPageState();
}

class _FirstTapPageState extends State<_FirstTapPage> {
  bool _missed = false;
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    return _Scaffold(
      onBack: widget.onBack,
      voiceKey: 'onb.first_tap',
      title: l.onbFirstTapTitle,
      body: [
        // A tap anywhere in this frame is a calm miss (no sound, no cross).
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: _done ? null : () => setState(() => _missed = true),
          child: DashedBorder(
            color: t.simulatorFrame,
            child: SizedBox(
              height: 140,
              child: Center(
                child: ExcludeSemantics(
                  child: Icon(
                    Icons.arrow_downward,
                    size: 64,
                    color: t.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSizes.s16),
        if (_done)
          const FeedbackBanner.success()
        else if (_missed)
          FeedbackBanner.almost(body: l.onbFirstTapAlmost),
      ],
      footer: [
        if (_done)
          PrimaryButton(label: l.start, onPressed: widget.onFinish)
        else
          PrimaryButton(
            label: l.onbFirstTapButton,
            onPressed: () => setState(() => _done = true),
          ),
      ],
    );
  }
}
