import 'package:material_ui/material_ui.dart';
import 'package:vesperium/presentation/common/library_page.dart';
import 'package:vesperium/presentation/common/ornaments.dart';
import 'package:vesperium/presentation/common/reveal.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// The unsigned letter that opens the story, appearing line by line.
///
/// Phase 3 continues from here into the Vestibule.
class InvitationScreen extends StatelessWidget {
  const InvitationScreen({super.key});

  static const List<String> _letter = [
    'You have been appointed.',
    'Please come before the lamps go out. Bring nothing you would mind '
        'forgetting.',
    'I regret that I am unable to sign this.',
  ];

  @override
  Widget build(BuildContext context) {
    return LibraryPage(
      title: 'The Invitation',
      paper: true,
      maxWidth: 540,
      child: Reveal(
        duration: VesperiumMotion.letterReveal,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final line in _letter)
            Padding(
              padding: const EdgeInsets.only(bottom: VesperiumSpace.m),
              child: Text(line, style: context.tokens.letter),
            ),
          const Align(alignment: Alignment.centerRight, child: WaxSeal()),
        ],
      ),
    );
  }
}
