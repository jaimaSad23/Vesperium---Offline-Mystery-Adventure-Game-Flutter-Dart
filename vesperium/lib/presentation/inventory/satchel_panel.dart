import 'package:material_ui/material_ui.dart';
import 'package:vesperium/domain/content/item.dart';
import 'package:vesperium/presentation/common/ornaments.dart';
import 'package:vesperium/presentation/common/room_cover.dart';
import 'package:vesperium/presentation/common/vesperium_buttons.dart';
import 'package:vesperium/presentation/inventory/item_picture.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// Everything the player carries: the items on the left, and the chosen one
/// on the right with its description and what can be done with it.
class SatchelPanel extends StatelessWidget {
  const SatchelPanel({
    required this.items,
    required this.chosen,
    required this.description,
    required this.isCombining,
    required this.onItem,
    required this.onUse,
    required this.onCombine,
    required this.onClose,
    super.key,
  });

  final List<Item> items;
  final Item? chosen;
  final String description;

  /// While true, touching another item combines it with [chosen].
  final bool isCombining;
  final ValueChanged<Item> onItem;
  final VoidCallback onUse;
  final VoidCallback onCombine;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final item = chosen;
    return RoomCover(
      onTouched: onClose,
      shade: 0.6,
      maxWidth: 760,
      // Touches on the panel itself must not close it.
      child: GestureDetector(
        onTap: () {},
        excludeFromSemantics: true,
        child: OrnateFrame(
          padding: const EdgeInsets.fromLTRB(28, 14, 28, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text('Satchel', style: tokens.title),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close satchel',
                    color: VesperiumColors.antiqueGold,
                    constraints: const BoxConstraints(
                      minWidth: VesperiumSpace.touchTarget,
                      minHeight: VesperiumSpace.touchTarget,
                    ),
                    onPressed: onClose,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Flexible(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 4,
                      child: SingleChildScrollView(
                        child: Wrap(
                          spacing: VesperiumSpace.s,
                          runSpacing: VesperiumSpace.s,
                          children: [
                            for (final it in items)
                              _ItemTile(
                                item: it,
                                isChosen: it.id == item?.id,
                                isPartner: isCombining && it.id != item?.id,
                                onPressed: () => onItem(it),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: VesperiumSpace.m),
                    Expanded(
                      flex: 7,
                      child: item == null
                          ? Text('It is empty.', style: tokens.body)
                          : _ChosenItem(
                              item: item,
                              description: description,
                              isCombining: isCombining,
                              canCombine: items.length > 1,
                              onUse: onUse,
                              onCombine: onCombine,
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({
    required this.item,
    required this.isChosen,
    required this.isPartner,
    required this.onPressed,
  });

  static const double _size = 72;

  final Item item;
  final bool isChosen;

  /// Whether this item can be picked to combine with the chosen one.
  final bool isPartner;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isChosen,
      label: isPartner ? 'Combine with ${item.name}' : item.name,
      excludeSemantics: true,
      onTap: onPressed,
      child: Tooltip(
        message: item.name,
        child: InkWell(
          key: ValueKey('item.${item.id}'),
          onTap: onPressed,
          child: AnimatedContainer(
            duration: VesperiumMotion.press,
            width: _size,
            height: _size,
            padding: const EdgeInsets.all(VesperiumSpace.xs),
            decoration: BoxDecoration(
              color: VesperiumColors.midnight.withValues(alpha: 0.6),
              border: Border.all(
                width: isChosen || isPartner ? 2.4 : 1,
                color: isChosen
                    ? VesperiumColors.candlelight
                    : isPartner
                    ? VesperiumColors.violetLight
                    : VesperiumColors.antiqueGold.withValues(alpha: 0.5),
              ),
            ),
            child: ItemPicture(id: item.id, size: _size),
          ),
        ),
      ),
    );
  }
}

class _ChosenItem extends StatelessWidget {
  const _ChosenItem({
    required this.item,
    required this.description,
    required this.isCombining,
    required this.canCombine,
    required this.onUse,
    required this.onCombine,
  });

  final Item item;
  final String description;
  final bool isCombining;
  final bool canCombine;
  final VoidCallback onUse;
  final VoidCallback onCombine;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.name, style: tokens.heading),
          const SizedBox(height: VesperiumSpace.xs),
          Text(description, style: tokens.body),
          const SizedBox(height: VesperiumSpace.m),
          if (isCombining)
            Semantics(
              liveRegion: true,
              child: Text(
                'Choose what to combine it with.',
                style: tokens.body.copyWith(color: VesperiumColors.candlelight),
              ),
            )
          else
            Wrap(
              spacing: VesperiumSpace.s,
              runSpacing: VesperiumSpace.s,
              children: [
                GiltButton(label: 'Use in the room', onPressed: onUse),
                if (canCombine)
                  GiltButton(label: 'Combine', onPressed: onCombine),
              ],
            ),
        ],
      ),
    );
  }
}

/// Shows which item is in hand, and lets the player put it away.
class HeldItemBar extends StatelessWidget {
  const HeldItemBar({required this.item, required this.onPutAway, super.key});

  final Item item;
  final VoidCallback onPutAway;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.all(VesperiumSpace.s),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: OrnateFrame(
            padding: const EdgeInsets.symmetric(
              horizontal: VesperiumSpace.l,
              vertical: VesperiumSpace.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ItemPicture(id: item.id, size: 44),
                const SizedBox(width: VesperiumSpace.s),
                Flexible(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      '${item.name}: touch something to use it on.',
                      style: context.tokens.body,
                    ),
                  ),
                ),
                const SizedBox(width: VesperiumSpace.s),
                IconButton(
                  tooltip: 'Put away',
                  color: VesperiumColors.antiqueGold,
                  constraints: const BoxConstraints(
                    minWidth: VesperiumSpace.touchTarget,
                    minHeight: VesperiumSpace.touchTarget,
                  ),
                  onPressed: onPutAway,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
