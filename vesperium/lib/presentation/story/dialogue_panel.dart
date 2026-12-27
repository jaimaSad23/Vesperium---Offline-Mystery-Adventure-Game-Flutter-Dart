import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:vesperium/domain/engine/game_engine.dart';
import 'package:vesperium/domain/sound/sounds.dart';
import 'package:vesperium/domain/story/scene.dart';
import 'package:vesperium/presentation/art/character_art.dart';
import 'package:vesperium/presentation/common/medallion_button.dart';
import 'package:vesperium/presentation/common/ornaments.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/common/sound_scope.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// A conversation: whoever speaks on the left, their words below, and the
/// player's answers on the right.
///
/// Touching anywhere finishes the line, and then goes on to the next.
class DialoguePanel extends StatefulWidget {
  const DialoguePanel({
    required this.moment,
    required this.onAdvance,
    required this.onAnswer,
    required this.onPause,
    required this.addressed,
    required this.clueTitle,
    required this.itemName,
    this.notedAtStart = const [],
    super.key,
  });

  final SceneMoment moment;
  final Transition Function() onAdvance;
  final Transition Function(String choiceId) onAnswer;
  final VoidCallback onPause;

  /// Writes the player's name into a line.
  final String Function(String text) addressed;

  /// The name of an item gained while talking.
  final String Function(String itemId) itemName;

  /// The title of a clue gained while talking.
  final String Function(String clueId) clueTitle;

  /// Clues gained by beginning the conversation.
  final List<String> notedAtStart;

  @override
  State<DialoguePanel> createState() => _DialoguePanelState();
}

class _DialoguePanelState extends State<DialoguePanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _speech = AnimationController(vsync: this)
    ..addStatusListener((_) => setState(() {}));

  /// Who spoke last. They stay in sight, dimmed, while the story is told.
  String? _present;

  /// Clues gained by the last step.
  late List<String> _noted = widget.notedAtStart;

  /// Items gained by the last step.
  List<String> _found = const [];

  bool get _isSaid => _speech.isCompleted;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isSaid && !_speech.isAnimating) _begin();
  }

  @override
  void didUpdateWidget(DialoguePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.moment.line, widget.moment.line)) _begin();
  }

  @override
  void dispose() {
    _speech.dispose();
    super.dispose();
  }

  void _begin() {
    final line = widget.moment.line;
    _present = line.speaker?.id ?? _present;
    if (reduceMotionOf(context) ||
        SettingsScope.of(context).value.instantText) {
      _speech.value = 1;
    } else {
      _speech
        ..duration = VesperiumMotion.letter * max(1, _words.length)
        ..forward(from: 0);
    }
  }

  void _goOn() {
    if (!_isSaid) {
      _speech.value = 1;
    } else if (widget.moment.choices.isEmpty) {
      _gain(widget.onAdvance());
    }
  }

  void _answer(String id) {
    playSound(context, SoundEffect.press);
    _gain(widget.onAnswer(id));
  }

  void _gain(Transition result) {
    _noted = result.noted;
    _found = result.found;
    if (_found.isNotEmpty) {
      playSound(context, SoundEffect.found);
    } else if (_noted.isNotEmpty) {
      playSound(context, SoundEffect.noted);
    }
  }

  String get _words => widget.addressed(widget.moment.line.text);

  @override
  Widget build(BuildContext context) {
    final moment = widget.moment;
    final choices = _isSaid ? moment.choices : const <SceneChoice>[];
    final isSpoken = moment.line.speaker != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _goOn,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              VesperiumColors.midnight.withValues(alpha: 0.5),
              VesperiumColors.midnight.withValues(alpha: 0.92),
            ],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final height = constraints.maxHeight;
            return Stack(
              fit: StackFit.expand,
              children: [
                if (_present case final id?)
                  Positioned(
                    left: constraints.maxWidth * 0.03,
                    bottom: height * 0.2,
                    width: height * 0.72,
                    height: height * 0.78,
                    child: _Speaker(id: id, isSpeaking: isSpoken),
                  ),
                SafeArea(
                  minimum: const EdgeInsets.all(VesperiumSpace.s),
                  child: Column(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomRight,
                          child: Padding(
                            padding: const EdgeInsets.only(
                              right: VesperiumSpace.l,
                              bottom: VesperiumSpace.s,
                              top: 60,
                            ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: min(
                                  480,
                                  constraints.maxWidth * 0.58,
                                ),
                              ),
                              child: _Answers(
                                choices: choices,
                                onAnswer: _answer,
                              ),
                            ),
                          ),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: 860,
                          maxHeight: height * 0.42,
                        ),
                        child: _box(context, moment),
                      ),
                    ],
                  ),
                ),
                SafeArea(
                  minimum: const EdgeInsets.symmetric(
                    horizontal: VesperiumSpace.m,
                  ),
                  child: Align(
                    alignment: Alignment.topRight,
                    child: MedallionButton(
                      icon: Icons.pause,
                      tooltip: 'Pause the scene',
                      onPressed: widget.onPause,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _box(BuildContext context, SceneMoment moment) {
    final tokens = context.tokens;
    final line = moment.line;
    final speaker = line.speaker;
    final words = speaker == null
        ? tokens.body.copyWith(
            fontStyle: FontStyle.italic,
            color: VesperiumColors.fadedParchment,
          )
        : tokens.body.copyWith(fontSize: 16.5);
    return OrnateFrame(
      padding: const EdgeInsets.fromLTRB(68, 14, 52, 14),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Semantics(
                liveRegion: true,
                label: speaker == null
                    ? _words
                    : '${speaker.name}: $_words',
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (speaker != null)
                      Text(speaker.name, style: tokens.heading),
                    // Only the words are drawn again for each letter.
                    RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _speech,
                        builder: (context, child) => _spoken(_words, words),
                      ),
                    ),
                    for (final gained in [
                      for (final id in _found)
                        'In your satchel: ${widget.itemName(id)}',
                      for (final id in _noted)
                        'In your journal: ${widget.clueTitle(id)}',
                    ])
                      Padding(
                        padding: const EdgeInsets.only(top: VesperiumSpace.xs),
                        child: Text(
                          gained,
                          style: tokens.note.copyWith(
                            color: VesperiumColors.antiqueGold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: VesperiumSpace.s),
          if (_isSaid && moment.choices.isNotEmpty)
            const SizedBox.square(dimension: VesperiumSpace.touchTarget + 4)
          else
            MedallionButton(
              icon: Icons.chevron_right,
              tooltip: 'Go on',
              onPressed: _goOn,
            ),
        ],
      ),
    );
  }

  /// The words said so far. The rest are there but clear, so that nothing
  /// moves as they appear.
  Widget _spoken(String text, TextStyle style) {
    final said = (text.length * _speech.value).round();
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: text.substring(0, said)),
          TextSpan(
            text: text.substring(said),
            style: const TextStyle(color: Colors.transparent),
          ),
        ],
      ),
    );
  }
}

class _Speaker extends StatelessWidget {
  const _Speaker({required this.id, required this.isSpeaking});

  final String id;
  final bool isSpeaking;

  @override
  Widget build(BuildContext context) {
    final duration = reduceMotionOf(context)
        ? Duration.zero
        : VesperiumMotion.lean;
    return IgnorePointer(
      child: AnimatedOpacity(
        duration: duration,
        opacity: isSpeaking ? 1 : 0.4,
        child: AnimatedSwitcher(
          duration: duration,
          child: _Breathing(
            key: ValueKey(id),
            child: SizedBox.expand(
              child: CustomPaint(painter: _BustPainter(id)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lets someone breathe: a slow rise of a few pixels, from the shoulders up.
///
/// The drawing itself is kept as it is and only moved, which costs little.
class _Breathing extends StatefulWidget {
  const _Breathing({required this.child, super.key});

  final Widget child;

  @override
  State<_Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<_Breathing>
    with SingleTickerProviderStateMixin {
  static const double _rise = 0.012;

  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: VesperiumMotion.breath,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) {
      _breath.value = 0;
    } else if (!_breath.isAnimating) {
      _breath.repeat();
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _breath,
      builder: (context, child) => Transform.scale(
        scaleY: 1 + _rise * (0.5 - 0.5 * cos(_breath.value * 2 * pi)),
        alignment: Alignment.bottomCenter,
        child: child,
      ),
      child: RepaintBoundary(child: widget.child),
    );
  }
}

class _BustPainter extends CustomPainter {
  const _BustPainter(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) => paintBust(canvas, size, id);

  @override
  bool shouldRepaint(_BustPainter oldDelegate) => oldDelegate.id != id;
}

class _Answers extends StatelessWidget {
  const _Answers({required this.choices, required this.onAnswer});

  final List<SceneChoice> choices;
  final ValueChanged<String> onAnswer;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final choice in choices)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: OutlinedButton(
                onPressed: () => onAnswer(choice.id),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, VesperiumSpace.touchTarget),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(
                    horizontal: VesperiumSpace.m,
                    vertical: VesperiumSpace.s,
                  ),
                  textStyle: context.tokens.body,
                  foregroundColor: VesperiumColors.candlelight,
                  backgroundColor: VesperiumColors.midnight.withValues(
                    alpha: 0.88,
                  ),
                  side: const BorderSide(color: VesperiumColors.antiqueGold),
                  shape: const BeveledRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(7)),
                  ),
                ),
                child: Text(choice.text),
              ),
            ),
        ],
      ),
    );
  }
}
