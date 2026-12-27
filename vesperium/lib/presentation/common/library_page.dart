import 'package:material_ui/material_ui.dart';
import 'package:vesperium/presentation/common/library_backdrop.dart';
import 'package:vesperium/presentation/common/ornaments.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// The frame shared by every screen opened from the menu: a dimmed library, a
/// title with a Back button, and one panel that scrolls when it must.
class LibraryPage extends StatelessWidget {
  const LibraryPage({
    required this.title,
    required this.child,
    this.paper = false,
    this.maxWidth = 720,
    super.key,
  });

  final String title;
  final Widget child;
  final bool paper;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LibraryBackdrop(dim: 0.62),
          SafeArea(
            minimum: const EdgeInsets.symmetric(horizontal: VesperiumSpace.m),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: VesperiumSpace.xs,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Back',
                        color: VesperiumColors.antiqueGold,
                        constraints: const BoxConstraints(
                          minWidth: VesperiumSpace.touchTarget,
                          minHeight: VesperiumSpace.touchTarget,
                        ),
                        onPressed: () => Navigator.maybePop(context),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      const SizedBox(width: VesperiumSpace.s),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(title, style: context.tokens.title),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: VesperiumSpace.m),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxWidth),
                        child: OrnateFrame(paper: paper, child: child),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
