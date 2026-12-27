import 'package:material_ui/material_ui.dart';
import 'package:vesperium/presentation/common/library_page.dart';
import 'package:vesperium/presentation/common/vesperium_buttons.dart';
import 'package:vesperium/presentation/credits/about.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  static final List<(String heading, String text)> _entries = [
    if (About.creator.isNotEmpty) ('Made by', About.creator),
    (
      'Vesperium',
      'An original mystery. Its story, puzzles, artwork, music and sounds were '
          'made for this game.',
    ),
    (
      'Typefaces',
      'Cormorant Garamond by the Cormorant Project Authors, and Literata by '
          'the Literata Project Authors, under the SIL Open Font License.',
    ),
    (
      'Your privacy',
      'Vesperium collects nothing and sends nothing. It has no accounts, '
          'advertisements, purchases or tracking, and it cannot use the '
          'internet.\n\n'
          'The name you sign with, your progress and your settings are kept '
          'only on this device, where other apps cannot read them. Android may '
          'copy them if you move to a new phone. Clearing the storage of the '
          'app, or removing it, deletes them.',
    ),
    if (About.contact.isNotEmpty) ('Questions', About.contact),
  ];

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return LibraryPage(
      title: 'Credits',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (heading, text) in _entries) ...[
            Semantics(
              header: true,
              child: Text(heading, style: tokens.heading),
            ),
            const SizedBox(height: VesperiumSpace.xs),
            Text(text, style: tokens.body),
            const SizedBox(height: VesperiumSpace.m),
          ],
          GiltButton(
            label: 'Open-source licences',
            onPressed: () =>
                showLicensePage(context: context, applicationName: 'Vesperium'),
          ),
        ],
      ),
    );
  }
}
