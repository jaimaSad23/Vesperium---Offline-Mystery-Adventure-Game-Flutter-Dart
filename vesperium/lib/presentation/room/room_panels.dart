import 'package:material_ui/material_ui.dart';
import 'package:vesperium/application/game_ui_controller.dart';
import 'package:vesperium/domain/content/item.dart';
import 'package:vesperium/domain/content/journal_content.dart';
import 'package:vesperium/presentation/common/ornaments.dart';
import 'package:vesperium/presentation/common/room_cover.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/common/vesperium_buttons.dart';
import 'package:vesperium/presentation/inventory/item_picture.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// What the player sees or has just done. Touching anywhere closes it.
class MessagePanel extends StatelessWidget {
  const MessagePanel({
    required this.message,
    required this.found,
    required this.noted,
    required this.onClose,
    super.key,
  });

  final Message message;

  /// The items named in [Message.found].
  final List<Item> found;

  /// The clues named in [Message.noted].
  final List<Clue> noted;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return RoomCover(
      onTouched: onClose,
      alignment: Alignment.bottomCenter,
      child: Rise(
        child: OrnateFrame(
          padding: const EdgeInsets.fromLTRB(36, 20, 36, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message.title, style: tokens.heading),
              const SizedBox(height: VesperiumSpace.xs),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(message.text, style: tokens.body),
                      for (final item in found) _FoundItem(item: item),
                      for (final clue in noted) _NotedClue(clue: clue),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: MenuButton(label: 'Step back', onPressed: onClose),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FoundItem extends StatelessWidget {
  const _FoundItem({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: VesperiumSpace.s),
      child: Row(
        children: [
          _Appear(child: ItemPicture(id: item.id, size: 48)),
          const SizedBox(width: VesperiumSpace.s),
          Expanded(
            child: Text(
              'In your satchel: ${item.name}',
              style: context.tokens.body.copyWith(
                color: VesperiumColors.candlelight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotedClue extends StatelessWidget {
  const _NotedClue({required this.clue});

  final Clue clue;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: VesperiumSpace.s),
      child: Row(
        children: [
          const _Appear(child: MenuStar(lit: true)),
          const SizedBox(width: VesperiumSpace.s),
          Expanded(
            child: Text(
              'In your journal: ${clue.title}',
              style: context.tokens.note.copyWith(
                color: VesperiumColors.antiqueGold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lets something new swell into sight.
class _Appear extends StatelessWidget {
  const _Appear({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final still = reduceMotionOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? 1 : 0.2, end: 1),
      duration: still ? Duration.zero : VesperiumMotion.notice,
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: child,
    );
  }
}

/// Lets a panel rise into place, and has it read aloud.
class Rise extends StatelessWidget {
  const Rise({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reduceMotionOf(context) ? 1 : 0, end: 1),
        duration: reduceMotionOf(context)
            ? Duration.zero
            : VesperiumMotion.lean,
        curve: Curves.easeOutCubic,
        builder: (context, value, child) => Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 36),
            child: child,
          ),
        ),
        child: child,
      ),
    );
  }
}

class PausePanel extends StatelessWidget {
  const PausePanel({
    required this.onResume,
    required this.onSettings,
    required this.onLeave,
    this.isUnsaved = false,
    super.key,
  });

  final VoidCallback onResume;
  final VoidCallback onSettings;
  final VoidCallback onLeave;

  /// Whether progress is not being kept.
  final bool isUnsaved;

  @override
  Widget build(BuildContext context) {
    return RoomCover(
      onTouched: onResume,
      shade: 0.7,
      child: OrnateFrame(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                header: true,
                child: Text('The lamps wait', style: context.tokens.title),
              ),
              const OrnamentDivider(),
              Padding(
                padding: const EdgeInsets.only(bottom: VesperiumSpace.xs),
                child: Text(
                  isUnsaved
                      ? 'Your progress is not being saved. The storage of this '
                            'phone may be full or out of reach.'
                      : 'Your place is kept. You can leave at any time.',
                  textAlign: TextAlign.center,
                  style: context.tokens.note.copyWith(
                    color: isUnsaved ? VesperiumColors.candlelight : null,
                  ),
                ),
              ),
              MenuButton(label: 'Resume', onPressed: onResume),
              MenuButton(label: 'Settings', onPressed: onSettings),
              MenuButton(label: 'Main menu', onPressed: onLeave),
            ],
          ),
        ),
      ),
    );
  }
}
