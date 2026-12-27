import 'package:material_ui/material_ui.dart';
import 'package:vesperium/presentation/art/journal_art.dart';
import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/common/ornaments.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// The parts that the journal's pages are made of.

const Color _ink = VesperiumColors.darkWood;

/// A silk ribbon that opens a section.
class JournalRibbon extends StatelessWidget {
  const JournalRibbon({
    required this.label,
    required this.colour,
    required this.isOpen,
    required this.onPressed,
    super.key,
  });

  final String label;
  final int colour;
  final bool isOpen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isOpen,
      label: label,
      excludeSemantics: true,
      onTap: onPressed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: VesperiumSpace.touchTarget,
          ),
          child: Align(
            alignment: Alignment.topLeft,
            heightFactor: 1,
            widthFactor: 1,
            child: AnimatedContainer(
              duration: VesperiumMotion.press,
              margin: const EdgeInsets.only(right: VesperiumSpace.s),
              height: isOpen ? 48 : 38,
              child: CustomPaint(
                painter: _RibbonPainter(colour),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: context.tokens.heading.copyWith(
                        color: isOpen
                            ? VesperiumColors.gleam
                            : VesperiumColors.parchment,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  const _RibbonPainter(this.colour);

  final int colour;

  @override
  void paint(Canvas canvas, Size size) => paintRibbon(canvas, size, colour);

  @override
  bool shouldRepaint(_RibbonPainter oldDelegate) =>
      oldDelegate.colour != colour;
}

/// The left page: entries under one another.
class JournalList extends StatelessWidget {
  const JournalList({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class JournalHeading extends StatelessWidget {
  const JournalHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Semantics(
        header: true,
        child: Text(text, style: context.tokens.heading.copyWith(color: _ink)),
      ),
    );
  }
}

/// One line of a list. New entries carry a star and say so.
class JournalEntry extends StatelessWidget {
  const JournalEntry({
    required this.title,
    required this.isOpen,
    required this.onPressed,
    this.note,
    this.picture,
    this.isNew = false,
    super.key,
  });

  final String title;
  final String? note;
  final Widget? picture;
  final bool isNew;
  final bool isOpen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final note = this.note;
    return Semantics(
      button: true,
      selected: isOpen,
      label: [title, ?note, if (isNew) 'new'].join(', '),
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        onTap: onPressed,
        child: AnimatedContainer(
          duration: VesperiumMotion.press,
          constraints: const BoxConstraints(
            minHeight: VesperiumSpace.touchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: _ink.withValues(alpha: isOpen ? 0.14 : 0),
            border: Border(
              left: BorderSide(
                width: 3,
                color: _ink.withValues(alpha: isOpen ? 0.8 : 0),
              ),
              bottom: BorderSide(color: _ink.withValues(alpha: 0.16)),
            ),
          ),
          child: Row(
            children: [
              if (picture case final picture?) ...[
                picture,
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: tokens.body.copyWith(color: _ink)),
                    if (note != null)
                      Text(
                        note,
                        style: tokens.note.copyWith(
                          color: _ink,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),
              if (isNew)
                const Padding(
                  padding: EdgeInsets.only(left: 6),
                  child: CustomPaint(
                    size: Size.square(20),
                    painter: ArtPainter(_paintNew),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

void _paintNew(Canvas canvas, Size size) {
  final centre = size.center(Offset.zero);
  canvas
    ..drawCircle(centre, 10, glow(centre, 10, 0xFF8E63E8, 0.8))
    ..drawPath(starPath(centre, 9), solid(0xFF553A80));
}

/// The right page: a title, perhaps a picture, and some writing.
class JournalText extends StatelessWidget {
  const JournalText({
    required this.title,
    required this.paragraphs,
    this.note,
    this.picture,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String? note;
  final Widget? picture;
  final List<String> paragraphs;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              title,
              style: tokens.title.copyWith(color: _ink, fontSize: 25),
            ),
          ),
          if (note case final note?)
            Text(
              note,
              style: tokens.note.copyWith(
                color: _ink,
                fontStyle: FontStyle.italic,
              ),
            ),
          const SizedBox(height: VesperiumSpace.s),
          if (picture case final picture?) ...[
            Center(child: picture),
            const SizedBox(height: 12),
          ],
          for (final paragraph in paragraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                paragraph,
                style: tokens.letter.copyWith(fontSize: 15.5),
              ),
            ),
          Wrap(
            spacing: VesperiumSpace.s,
            runSpacing: VesperiumSpace.s,
            children: actions,
          ),
        ],
      ),
    );
  }
}
