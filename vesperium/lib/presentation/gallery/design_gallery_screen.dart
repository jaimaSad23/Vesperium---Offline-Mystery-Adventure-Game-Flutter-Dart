import 'package:material_ui/material_ui.dart';
import 'package:vesperium/presentation/common/library_page.dart';
import 'package:vesperium/presentation/common/ornaments.dart';
import 'package:vesperium/presentation/common/vesperium_buttons.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// Every part of the design system on one screen. Debug builds only.
class DesignGalleryScreen extends StatelessWidget {
  const DesignGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final styles = {
      'Title': tokens.title,
      'Menu': tokens.menu,
      'Heading': tokens.heading,
      'Body': tokens.body,
      'Note': tokens.note,
    };
    return LibraryPage(
      title: 'Design gallery',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (text, background) in VesperiumColors.textPairings)
            ColoredBox(
              color: background,
              child: Padding(
                padding: const EdgeInsets.all(VesperiumSpace.s),
                child: Text(
                  'Every book has a story',
                  style: tokens.body.copyWith(color: text),
                ),
              ),
            ),
          const SizedBox(height: VesperiumSpace.m),
          for (final MapEntry(key: name, value: style) in styles.entries)
            Text('$name: the library remembers', style: style),
          const SizedBox(height: VesperiumSpace.m),
          const Center(child: OrnamentDivider()),
          const SizedBox(height: VesperiumSpace.m),
          OrnateFrame(
            paper: true,
            child: Row(
              children: [
                Expanded(
                  child: Text('A letter, unsigned.', style: tokens.letter),
                ),
                const WaxSeal(),
              ],
            ),
          ),
          const SizedBox(height: VesperiumSpace.m),
          Wrap(
            spacing: VesperiumSpace.s,
            runSpacing: VesperiumSpace.s,
            children: [
              MenuButton(label: 'Menu button', onPressed: () {}),
              GiltButton(label: 'Button', onPressed: () {}),
              GiltButton(label: 'Chosen', selected: true, onPressed: () {}),
              GiltButton(
                label: 'Not chosen',
                selected: false,
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
