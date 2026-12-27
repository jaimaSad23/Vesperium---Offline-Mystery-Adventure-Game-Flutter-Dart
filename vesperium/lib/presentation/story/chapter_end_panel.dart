import 'package:material_ui/material_ui.dart';
import 'package:vesperium/application/game_controller.dart';
import 'package:vesperium/domain/content/journal_content.dart';
import 'package:vesperium/domain/story/scene.dart';
import 'package:vesperium/presentation/common/ornaments.dart';
import 'package:vesperium/presentation/common/reveal.dart';
import 'package:vesperium/presentation/common/room_cover.dart';
import 'package:vesperium/presentation/common/vesperium_buttons.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// The last page of the chapter: which ending this was, what was found, and
/// the way back to the last decision.
class ChapterEndPanel extends StatelessWidget {
  const ChapterEndPanel({
    required this.game,
    required this.ending,
    required this.onChooseAgain,
    required this.onLeave,
    super.key,
  });

  final GameController game;
  final Ending ending;
  final VoidCallback onChooseAgain;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theories = game.journal.theories;
    final answered = theories
        .where((it) => it.stage.certainty == Certainty.answered)
        .length;
    final seen = game.seenEndings.map((it) => it.title).join(', ');
    final note = tokens.note.copyWith(color: VesperiumColors.parchment);
    return RoomCover(
      // Only the buttons leave this page.
      onTouched: () {},
      shade: 0.9,
      child: OrnateFrame(
        child: SingleChildScrollView(
          child: Reveal(
            children: [
              Text('Chapter One: The Appointment', style: tokens.heading),
              Semantics(
                header: true,
                child: Text(
                  ending.title,
                  textAlign: TextAlign.center,
                  style: tokens.title.copyWith(fontSize: 38),
                ),
              ),
              const OrnamentDivider(width: 300),
              const SizedBox(height: VesperiumSpace.s),
              Text(
                ending.closing,
                textAlign: TextAlign.center,
                style: tokens.body.copyWith(fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: VesperiumSpace.m),
              Text(
                'Clues found: ${game.state.clues.length} of ${game.clueCount}',
                style: note,
              ),
              Text(
                'Questions answered: $answered of ${theories.length}',
                style: note,
              ),
              Text(
                'Endings seen: $seen',
                textAlign: TextAlign.center,
                style: note,
              ),
              if (game.missedAnEnding)
                Padding(
                  padding: const EdgeInsets.only(top: VesperiumSpace.s),
                  child: Text(
                    'There may have been a third way to write it.',
                    textAlign: TextAlign.center,
                    style: tokens.body.copyWith(
                      color: VesperiumColors.candlelight,
                    ),
                  ),
                ),
              const SizedBox(height: VesperiumSpace.s),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  MenuButton(
                    label: 'Return to the pen',
                    onPressed: onChooseAgain,
                  ),
                  MenuButton(label: 'Main menu', onPressed: onLeave),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
