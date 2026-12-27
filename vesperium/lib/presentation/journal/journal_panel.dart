import 'package:material_ui/material_ui.dart';
import 'package:vesperium/application/game_controller.dart';
import 'package:vesperium/domain/content/journal_content.dart';
import 'package:vesperium/domain/engine/game_engine.dart';
import 'package:vesperium/domain/journal/journal.dart';
import 'package:vesperium/domain/puzzles/puzzle.dart';
import 'package:vesperium/domain/sound/sounds.dart';
import 'package:vesperium/presentation/art/journal_art.dart';
import 'package:vesperium/presentation/common/medallion_button.dart';
import 'package:vesperium/presentation/common/ornaments.dart';
import 'package:vesperium/presentation/common/room_cover.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/common/sound_scope.dart';
import 'package:vesperium/presentation/common/vesperium_buttons.dart';
import 'package:vesperium/presentation/journal/clue_picture.dart';
import 'package:vesperium/presentation/journal/journal_pages.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

enum _Section {
  evidence('Evidence', 0xFF7A2F45),
  theories('Theories', 0xFF34507F),
  people('People', 0xFF4A3470),
  hints('Hints', 0xFF23594C);

  const _Section(this.label, this.colour);

  final String label;
  final int colour;
}

/// The detective journal: a list on the left page, and what is chosen from it
/// on the right.
class JournalPanel extends StatefulWidget {
  const JournalPanel({
    required this.game,
    required this.onClose,
    this.hintsFor,
    super.key,
  });

  final GameController game;

  /// Opens at the hints for this puzzle instead of at the evidence.
  final String? hintsFor;
  final VoidCallback onClose;

  @override
  State<JournalPanel> createState() => _JournalPanelState();
}

class _JournalPanelState extends State<JournalPanel> {
  late _Section _section = widget.hintsFor == null
      ? _Section.evidence
      : _Section.hints;

  /// What is open in each section: the ID of a clue, connection, theory,
  /// person or puzzle.
  late final Map<_Section, String> _open = {
    _Section.hints: ?widget.hintsFor,
  };

  /// The clue waiting for a partner.
  String? _joining;

  /// The last two clues that turned out to have nothing in common.
  (Clue, Clue)? _mismatch;

  GameController get _game => widget.game;

  void _turnTo(_Section section) {
    if (section != _section) playSound(context, SoundEffect.page);
    setState(() {
      _section = section;
      _joining = null;
      _mismatch = null;
    });
  }

  void _choose(String id) => setState(() {
    _open[_section] = id;
    _mismatch = null;
  });

  void _chooseClue(Clue clue) {
    final waiting = _joining;
    if (waiting == null) {
      _game.perform(ReadClue(clue.id));
      _choose(clue.id);
      return;
    }
    if (waiting == clue.id) return;
    final link = _game.perform(ConnectClues(waiting, clue.id)).link;
    playSound(
      context,
      link == null ? SoundEffect.wrong : SoundEffect.thread,
    );
    setState(() {
      _joining = null;
      _mismatch = link == null ? (_game.clue(waiting), clue) : null;
      if (link != null) _open[_Section.evidence] = link;
    });
  }

  @override
  Widget build(BuildContext context) {
    final journal = _game.journal;
    final still = reduceMotionOf(context);
    return RoomCover(
      onTouched: widget.onClose,
      shade: 0.72,
      maxWidth: 980,
      child: GestureDetector(
        onTap: () {},
        excludeFromSemantics: true,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: CustomPaint(
                painter: const ArtPainter(paintJournal),
                child: Material(
                  type: MaterialType.transparency,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      journalMargin + 14,
                      48,
                      journalMargin + 14,
                      journalMargin + 10,
                    ),
                    child: AnimatedSwitcher(
                      duration: still
                          ? Duration.zero
                          : VesperiumMotion.turnPage,
                      transitionBuilder: turnPage,
                      child: Row(
                        key: ValueKey(_section),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _leftPage(journal)),
                          const SizedBox(width: journalGutter * 2),
                          Expanded(child: _rightPage(journal)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: journalMargin + 14,
              top: 4,
              right: 80,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final section in _Section.values)
                    Flexible(
                      child: JournalRibbon(
                        label: section.label,
                        colour: section.colour,
                        isOpen: section == _section,
                        onPressed: () => _turnTo(section),
                      ),
                    ),
                ],
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              child: MedallionButton(
                icon: Icons.close,
                tooltip: 'Close journal',
                onPressed: widget.onClose,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _leftPage(Journal journal) => switch (_section) {
    _Section.evidence => _evidenceList(journal),
    _Section.theories => JournalList(
      children: [
        for (final (:theory, :stage) in journal.theories)
          JournalEntry(
            title: theory.question,
            note: stage.certainty.label,
            isOpen: _open[_section] == theory.id,
            onPressed: () => _choose(theory.id),
          ),
      ],
    ),
    _Section.people => JournalList(
      children: [
        for (final (:person, :notes) in journal.people)
          JournalEntry(
            title: person.name,
            note: notes.length == 1 ? '1 note' : '${notes.length} notes',
            isOpen: _open[_section] == person.id,
            onPressed: () => _choose(person.id),
          ),
      ],
    ),
    _Section.hints => JournalList(
      children: [
        for (final puzzle in _game.puzzles)
          JournalEntry(
            title: puzzle.title,
            note: _hintNote(puzzle),
            isOpen: _open[_section] == puzzle.id,
            onPressed: () => _choose(puzzle.id),
          ),
      ],
    ),
  };

  String _hintNote(Puzzle puzzle) {
    final progress = _game.state.puzzles[puzzle.id]!;
    if (progress.isSolved) return 'Solved';
    return progress.hintsRead == 0
        ? 'No hints read'
        : '${progress.hintsRead} of ${puzzle.hints.length} hints read';
  }

  Widget _evidenceList(Journal journal) => JournalList(
    children: [
      if (journal.connections.isNotEmpty && _joining == null) ...[
        const JournalHeading('Connections'),
        for (final connection in journal.connections)
          JournalEntry(
            title: connection.title,
            isOpen: _open[_section] == connection.id,
            onPressed: () => _choose(connection.id),
          ),
      ],
      for (final (:room, :clues) in journal.evidence) ...[
        JournalHeading(_game.roomTitle(room)),
        for (final clue in clues)
          JournalEntry(
            key: ValueKey('clue.${clue.id}'),
            title: clue.title,
            picture: CluePicture(clue: clue, width: 58),
            isNew: journal.isUnread(clue.id),
            isOpen: _joining == null
                ? _open[_section] == clue.id
                : _joining == clue.id,
            onPressed: () => _chooseClue(clue),
          ),
      ],
    ],
  );

  Widget _rightPage(Journal journal) {
    final open = _open[_section];
    switch (_section) {
      case _Section.evidence:
        return _evidencePage(journal, open);
      case _Section.theories:
        for (final (:theory, :stage) in journal.theories) {
          if (theory.id != open) continue;
          return JournalText(
            title: theory.question,
            note: stage.certainty.label,
            paragraphs: [stage.text],
          );
        }
        return const JournalText(
          title: 'What I do not know yet',
          paragraphs: ['Choose a question.'],
        );
      case _Section.people:
        for (final (:person, :notes) in journal.people) {
          if (person.id != open) continue;
          return JournalText(title: person.name, paragraphs: notes);
        }
        return const JournalText(
          title: 'Who is in this',
          paragraphs: ['Choose a name.'],
        );
      case _Section.hints:
        for (final puzzle in _game.puzzles) {
          if (puzzle.id == open) return _hintsPage(puzzle);
        }
        return const JournalText(
          title: 'If I am stuck',
          paragraphs: ['Choose a problem. Asking costs nothing.'],
        );
    }
  }

  Widget _hintsPage(Puzzle puzzle) {
    final progress = _game.state.puzzles[puzzle.id]!;
    final read = progress.hintsRead;
    return JournalText(
      key: ValueKey(puzzle.id),
      title: puzzle.title,
      note: progress.isSolved ? 'Solved' : null,
      paragraphs: [puzzle.objective, ...puzzle.hints.take(read)],
      actions: [
        if (!progress.isSolved && read < puzzle.hints.length)
          PaperButton(
            label: read == 0 ? 'Give me a hint' : 'Another hint',
            onPressed: () {
              _game.perform(AskHint(puzzle.id));
              setState(() {});
            },
          ),
      ],
    );
  }

  Widget _evidencePage(Journal journal, String? open) {
    final joining = _joining;
    if (joining != null) {
      final clue = _game.clue(joining);
      return JournalText(
        key: const ValueKey('joining'),
        title: clue.title,
        picture: CluePicture(clue: clue, width: 150),
        paragraphs: const ['What does it belong with? Choose from the left.'],
        actions: [
          PaperButton(
            label: 'Never mind',
            onPressed: () => setState(() => _joining = null),
          ),
        ],
      );
    }

    if (_mismatch case (final first, final second)) {
      return JournalText(
        key: const ValueKey('mismatch'),
        title: 'Nothing holds',
        picture: CluePair(first: first, second: second, isJoined: false),
        paragraphs: const [
          'You hold the two against each other for a while. If a thread runs '
              'between them, you cannot find it.',
        ],
        actions: [_joinButton(first.id, 'Try another')],
      );
    }

    for (final connection in journal.connections) {
      if (connection.id != open) continue;
      return JournalText(
        key: ValueKey(connection.id),
        title: connection.title,
        picture: CluePair(
          first: _game.clue(connection.first),
          second: _game.clue(connection.second),
          isJoined: true,
        ),
        paragraphs: [connection.insight],
      );
    }

    if (open != null) {
      final clue = _game.clue(open);
      return JournalText(
        key: ValueKey(open),
        title: clue.title,
        picture: CluePicture(clue: clue, width: 210),
        paragraphs: [clue.text],
        actions: [_joinButton(open, 'Connect with')],
      );
    }

    return JournalText(
      title: 'Evidence',
      paragraphs: [
        'Everything I have seen that will not lie still.',
        if (journal.hasUnseenConnection)
          'Two of these belong together. I am sure of it.',
      ],
    );
  }

  Widget _joinButton(String clueId, String label) => PaperButton(
    label: label,
    onPressed: () => setState(() {
      _joining = clueId;
      _mismatch = null;
    }),
  );
}

/// Turns a page: the new one swings in from the binding.
Widget turnPage(Widget child, Animation<double> animation) {
  return AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final folded = 1 - Curves.easeInOutCubic.transform(animation.value);
      return Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0008)
          ..rotateY(folded * 1.3),
        child: Opacity(opacity: 1 - folded, child: child),
      );
    },
  );
}

/// Two clues side by side. When they belong together, a thread is drawn
/// between them.
class CluePair extends StatefulWidget {
  const CluePair({
    required this.first,
    required this.second,
    required this.isJoined,
    super.key,
  });

  final Clue first;
  final Clue second;
  final bool isJoined;

  @override
  State<CluePair> createState() => _CluePairState();
}

class _CluePairState extends State<CluePair>
    with SingleTickerProviderStateMixin {
  late final AnimationController _thread = AnimationController(
    vsync: this,
    duration: VesperiumMotion.thread,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) {
      _thread.value = 1;
    } else if (_thread.value == 0) {
      _thread.forward();
    }
  }

  @override
  void dispose() {
    _thread.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: CustomPaint(
        foregroundPainter: widget.isJoined ? _ThreadPainter(_thread) : null,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 36),
          child: Row(
            children: [
              CluePicture(clue: widget.first, width: 132),
              const SizedBox(width: 36),
              CluePicture(clue: widget.second, width: 132),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThreadPainter extends CustomPainter {
  _ThreadPainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) => paintThread(
    canvas,
    size,
    Curves.easeInOut.transform(progress.value),
  );

  @override
  bool shouldRepaint(_ThreadPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
