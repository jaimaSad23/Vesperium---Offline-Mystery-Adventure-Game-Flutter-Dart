import 'package:material_ui/material_ui.dart';
import 'package:vesperium/presentation/common/library_page.dart';
import 'package:vesperium/presentation/common/vesperium_buttons.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  static const List<(String heading, String text)> _entries = [
    (
      'Vesperium',
      'An original mystery. Its story, puzzles and artwork were made for this '
          'game.',
    ),
    (
      'Typefaces',
      'Cormorant Garamond by the Cormorant Project Authors, and Literata by '
          'the Literata Project Authors, under the SIL Open Font License.',
    ),
    (
      'Your privacy',
      'There are no accounts, advertisements or tracking. Your settings stay '
          'on this device.',
    ),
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
