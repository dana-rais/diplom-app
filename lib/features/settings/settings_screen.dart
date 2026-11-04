import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:kadam/core/app/language_of.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/progress/progress_controller.dart';
import 'package:kadam/core/settings/app_settings.dart';
import 'package:kadam/core/settings/settings_controller.dart';
import 'package:kadam/core/sim_api/dashed_border.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/widgets/app_card.dart';
import 'package:kadam/core/widgets/confirm_dialog.dart';
import 'package:kadam/core/widgets/primary_button.dart';
import 'package:kadam/core/widgets/secondary_button.dart';
import 'package:kadam/l10n/generated/app_localizations.dart';

import '../common/choice_row.dart';
import '../common/page_body.dart';
import '../common/selectable_tile.dart';
import '../shell_texts.dart';

String textScaleName(AppLocalizations l, TextScaleStep s) => switch (s) {
  TextScaleStep.s100 => l.textScaleNormal,
  TextScaleStep.s125 => l.textScaleLarge,
  TextScaleStep.s150 => l.textScaleXLarge,
  TextScaleStep.s200 => l.textScaleMax,
};

/// Settings tab. Every change applies immediately (the whole app, including
/// the preview, rebuilds from `SettingsController`).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.appLanguage;
    final controller = context.read<SettingsController>();
    final s = context.watch<SettingsController>().value;
    final theme = Theme.of(context).textTheme;
    final t = context.tokens;
    void set(AppSettings Function(AppSettings) f) => controller.update(f);

    const glyphSizes = [18.0, 22.0, 28.0, 34.0];
    return PageBody(
      children: [
        Semantics(
          header: true,
          child: Text(l.settingsTitle, style: theme.headlineMedium),
        ),
        const SizedBox(height: AppSizes.s16),
        const _Preview(),
        _Header(l.languageLabel),
        ChoiceRow(
          children: [
            SelectableTile(
              selected: s.language == AppLanguage.kk,
              semanticsLabel: l.langKk,
              onTap: () => set((v) => v.copyWith(language: AppLanguage.kk)),
              child: Center(child: Text(l.langKk, style: theme.labelLarge)),
            ),
            SelectableTile(
              selected: s.language == AppLanguage.ru,
              semanticsLabel: l.langRu,
              onTap: () => set((v) => v.copyWith(language: AppLanguage.ru)),
              child: Center(child: Text(l.langRu, style: theme.labelLarge)),
            ),
          ],
        ),
        _Header(l.textSizeLabel(textScaleName(l, s.textScale))),
        ChoiceRow(
          forceRow: true,
          children: [
            for (final step in TextScaleStep.values)
              SelectableTile(
                selected: s.textScale == step,
                semanticsLabel: textScaleName(l, step),
                onTap: () => set((v) => v.copyWith(textScale: step)),
                padding: const EdgeInsets.symmetric(vertical: AppSizes.s8),
                child: Center(
                  child: Text(
                    'А',
                    textScaler: TextScaler.noScaling,
                    style: theme.labelLarge?.copyWith(
                      fontSize: glyphSizes[step.index],
                    ),
                  ),
                ),
              ),
          ],
        ),
        _Header(l.themeLabel),
        ChoiceRow(
          children: [
            _ThemeTile(
              label: l.themeLight,
              mode: AppThemeMode.light,
              selected: s.theme == AppThemeMode.light,
              onTap: () => set((v) => v.copyWith(theme: AppThemeMode.light)),
            ),
            _ThemeTile(
              label: l.themeHighContrast,
              mode: AppThemeMode.highContrast,
              selected: s.theme == AppThemeMode.highContrast,
              onTap: () =>
                  set((v) => v.copyWith(theme: AppThemeMode.highContrast)),
            ),
          ],
        ),
        _Header(l.voiceLabel),
        _ToggleRow(
          label: l.voiceAuto,
          value: s.voiceAutoPlay,
          onChanged: (v) => set((x) => x.copyWith(voiceAutoPlay: v)),
        ),
        const SizedBox(height: AppSizes.gap),
        Text(ShellTexts.voiceSpeedLabel.resolve(lang), style: theme.bodyLarge),
        const SizedBox(height: AppSizes.s8),
        ChoiceRow(
          children: [
            SelectableTile(
              selected: s.voiceSpeed == VoiceSpeed.slow,
              semanticsLabel: l.voiceSlow,
              onTap: () => set((v) => v.copyWith(voiceSpeed: VoiceSpeed.slow)),
              child: Center(child: Text(l.voiceSlow, style: theme.labelLarge)),
            ),
            SelectableTile(
              selected: s.voiceSpeed == VoiceSpeed.normal,
              semanticsLabel: l.voiceNormal,
              onTap: () =>
                  set((v) => v.copyWith(voiceSpeed: VoiceSpeed.normal)),
              child: Center(
                child: Text(l.voiceNormal, style: theme.labelLarge),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.gap),
        _ToggleRow(
          label: l.soundHaptics,
          value: s.soundAndHaptics,
          onChanged: (v) => set((x) => x.copyWith(soundAndHaptics: v)),
        ),
        _Header(l.helperSection),
        SecondaryButton(
          label: l.resetProgress,
          icon: Icons.restart_alt,
          onPressed: () async {
            final progress = context.read<ProgressController>();
            final ok = await ConfirmDialog.show(
              context,
              title: l.resetTitle,
              body: l.resetBody,
              safeLabel: l.resetCancel,
              confirmLabel: l.resetConfirm,
            );
            if (ok) await progress.resetAll();
          },
        ),
        const SizedBox(height: AppSizes.gap),
        AppCard(
          color: t.card,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.about, style: theme.labelLarge),
              const SizedBox(height: AppSizes.s8),
              Text(l.aboutBody, style: theme.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.s16),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSizes.s24, bottom: AppSizes.s12),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    ),
  );
}

/// «Так будет выглядеть урок»: a dashed frame with a sample instruction and
/// button, drawn with the live theme and text scale. Not interactive.
class _Preview extends StatelessWidget {
  const _Preview();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final theme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: '${l.previewLabel}. ${l.previewText}',
      child: ExcludeSemantics(
        child: DashedBorder(
          color: t.simulatorFrame,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.previewLabel,
                  style: theme.bodySmall?.copyWith(
                    color: t.onSurface2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSizes.s8),
                Text(l.previewText, style: theme.bodyLarge),
                const SizedBox(height: AppSizes.s12),
                IgnorePointer(
                  child: PrimaryButton(label: l.next, onPressed: () {}),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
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
    final swatch = DecoratedBox(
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
      child: const SizedBox(height: 28, width: double.infinity),
    );
    return SelectableTile(
      selected: selected,
      semanticsLabel: label,
      onTap: onTap,
      padding: const EdgeInsets.all(AppSizes.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          swatch,
          const SizedBox(height: AppSizes.s8),
          Text(label, style: Theme.of(context).textTheme.labelLarge),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final theme = Theme.of(context).textTheme;
    final state = value ? l.on : l.off;
    final radius = BorderRadius.circular(AppSizes.cardRadius);
    return Semantics(
      container: true,
      toggled: value,
      label: label,
      value: state,
      excludeSemantics: true,
      onTap: () => onChanged(!value),
      child: Material(
        color: t.card,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: t.cardBorder, width: AppSizes.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(!value),
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.tapMain),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.s16),
              child: Row(
                children: [
                  Expanded(child: Text(label, style: theme.labelLarge)),
                  const SizedBox(width: AppSizes.s12),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: value ? t.primary : t.card,
                      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                      border: Border.all(
                        color: value ? t.primary : t.onSurface2,
                        width: AppSizes.outline,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.s16,
                        vertical: AppSizes.s8,
                      ),
                      child: Text(
                        state,
                        style: theme.labelLarge?.copyWith(
                          color: value ? t.onPrimary : t.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
