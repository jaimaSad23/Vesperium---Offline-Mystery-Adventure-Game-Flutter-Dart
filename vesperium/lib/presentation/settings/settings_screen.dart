import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vesperium/domain/settings/game_settings.dart';
import 'package:vesperium/domain/sound/sounds.dart';
import 'package:vesperium/presentation/common/library_page.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/common/sound_scope.dart';
import 'package:vesperium/presentation/common/vesperium_buttons.dart';
import 'package:vesperium/presentation/navigation/app_routes.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// Sound, reading and comfort settings. Every change applies at once.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SettingsScope.of(context);
    final settings = controller.value;
    void save(GameSettings next) => unawaited(controller.update(next));

    return LibraryPage(
      title: 'Settings',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Heading('Sound'),
          _VolumeRow(
            label: 'Ambience',
            value: settings.ambienceVolume,
            onChanged: (volume) => controller.preview(
              controller.value.copyWith(ambienceVolume: volume),
            ),
            onChangeEnd: (volume) =>
                save(controller.value.copyWith(ambienceVolume: volume)),
          ),
          _VolumeRow(
            label: 'Effects',
            value: settings.effectsVolume,
            onChanged: (volume) => controller.preview(
              controller.value.copyWith(effectsVolume: volume),
            ),
            onChangeEnd: (volume) {
              save(controller.value.copyWith(effectsVolume: volume));
              playSound(context, SoundEffect.found);
            },
          ),
          _SwitchRow(
            label: 'Mute all sound',
            note:
                'No puzzle needs sound. Your own music is left playing if it '
                'was on before the game.',
            value: settings.muted,
            onChanged: (on) => save(settings.copyWith(muted: on)),
          ),
          const _Heading('Reading'),
          Text('Text size', style: context.tokens.body),
          const SizedBox(height: VesperiumSpace.s),
          Wrap(
            spacing: VesperiumSpace.s,
            runSpacing: VesperiumSpace.s,
            children: [
              for (final size in TextSize.values)
                GiltButton(
                  label: _nameOf(size),
                  selected: size == settings.textSize,
                  onPressed: () => save(settings.copyWith(textSize: size)),
                ),
            ],
          ),
          const SizedBox(height: VesperiumSpace.s),
          _SwitchRow(
            label: 'High contrast',
            note: 'Brightens words and darkens what is behind them.',
            value: settings.highContrast,
            onChanged: (on) => save(settings.copyWith(highContrast: on)),
          ),
          _SwitchRow(
            label: 'Speech at once',
            note: 'Shows whole lines instead of letter by letter.',
            value: settings.instantText,
            onChanged: (on) => save(settings.copyWith(instantText: on)),
          ),
          const _Heading('Comfort'),
          _SwitchRow(
            label: 'Reduce motion',
            note: 'Stills the dust and lamplight and shortens fades.',
            value: settings.reduceMotion,
            onChanged: (on) => save(settings.copyWith(reduceMotion: on)),
          ),
          _SwitchRow(
            label: 'Show objects',
            note: 'Marks everything in a room that you can examine.',
            value: settings.showObjects,
            onChanged: (on) => save(settings.copyWith(showObjects: on)),
          ),
          _SwitchRow(
            label: 'Vibration',
            note: 'A light touch when something in a puzzle moves.',
            value: settings.vibration,
            onChanged: (on) => save(settings.copyWith(vibration: on)),
          ),
          if (kDebugMode) ...[
            const _Heading('Development'),
            Align(
              alignment: Alignment.centerLeft,
              child: GiltButton(
                label: 'Design gallery',
                onPressed: () => openScreen(context, AppScreen.gallery),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _nameOf(TextSize size) => switch (size) {
    TextSize.standard => 'Standard',
    TextSize.large => 'Large',
    TextSize.extraLarge => 'Extra large',
  };
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: VesperiumSpace.s),
      child: Semantics(
        header: true,
        child: Text(text, style: context.tokens.heading),
      ),
    );
  }
}

class _VolumeRow extends StatelessWidget {
  const _VolumeRow({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final style = context.tokens.body;
    return MergeSemantics(
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(label, style: style)),
          Expanded(
            flex: 6,
            child: Slider(
              value: value,
              divisions: 20,
              onChanged: onChanged,
              onChangeEnd: onChangeEnd,
            ),
          ),
          Expanded(
            flex: 2,
            child: ExcludeSemantics(
              child: Text(
                '${(value * 100).round()}%',
                textAlign: TextAlign.end,
                style: style,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.note,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String note;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: context.tokens.body),
      subtitle: Text(note, style: context.tokens.note),
      value: value,
      onChanged: (on) {
        playSound(context, SoundEffect.press);
        onChanged(on);
      },
    );
  }
}
