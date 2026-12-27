import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:vesperium/application/game_controller.dart';
import 'package:vesperium/application/game_ui_controller.dart';
import 'package:vesperium/application/sound_controller.dart';
import 'package:vesperium/domain/content/item.dart';
import 'package:vesperium/domain/content/room.dart';
import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/engine/game_engine.dart';
import 'package:vesperium/domain/sound/sounds.dart';
import 'package:vesperium/presentation/common/game_scope.dart';
import 'package:vesperium/presentation/common/medallion_button.dart';
import 'package:vesperium/presentation/common/panel_slot.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/common/sound_scope.dart';
import 'package:vesperium/presentation/inventory/satchel_panel.dart';
import 'package:vesperium/presentation/journal/journal_panel.dart';
import 'package:vesperium/presentation/navigation/app_routes.dart';
import 'package:vesperium/presentation/puzzles/puzzle_panel.dart';
import 'package:vesperium/presentation/room/room_art.dart';
import 'package:vesperium/presentation/room/room_panels.dart';
import 'package:vesperium/presentation/room/room_stage.dart';
import 'package:vesperium/presentation/room/room_title_card.dart';
import 'package:vesperium/presentation/room/scene_transform.dart';
import 'package:vesperium/presentation/story/chapter_end_panel.dart';
import 'package:vesperium/presentation/story/dialogue_panel.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// Where the game is played: the current room, and any panel over it.
class RoomScreen extends StatefulWidget {
  const RoomScreen({super.key});

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen>
    with SingleTickerProviderStateMixin {
  final GameUiController _ui = GameUiController();
  late SoundController _sound;

  /// Saves once more when the app is put away, in case the last time failed.
  late final AppLifecycleListener _lifecycle;

  /// 0 in the light, 1 in the dark between two rooms.
  late final AnimationController _dark = AnimationController(
    vsync: this,
    duration: VesperiumMotion.walk,
    value: 1,
  );

  /// The door being walked through, until the next room appears.
  RoomExit? _leaving;
  bool _isWalking = true;

  /// Whether a solved puzzle is shining. It must have its last word before
  /// anything else happens, so nothing can be opened or closed meanwhile.
  bool _isShining = false;

  /// What was open when the panels were last listened to.
  bool _hadSatchel = false;
  bool _hadJournal = false;
  bool _hadPuzzle = false;
  bool _hadEnding = false;

  /// Clues gained by beginning the present conversation.
  List<String> _notedAtStart = const [];

  @override
  void initState() {
    super.initState();
    _ui.addListener(_hearPanels);
    _lifecycle = AppLifecycleListener(
      onHide: () => GameScope.of(context).save(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_arrive()));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _dark.duration = reduceMotionOf(context)
        ? VesperiumMotion.walkReduced
        : VesperiumMotion.walk;
    _sound = SoundScope.of(context);
    final game = GameScope.of(context);
    final hasEnding = game.ending != null;
    _sound.surround(hasEnding ? Ambience.ending : _ambienceOf(game.room.id));
    if (hasEnding && !_hadEnding) _sound.play(SoundEffect.bell);
    _hadEnding = hasEnding;
  }

  static Ambience _ambienceOf(RoomId room) => switch (room) {
    RoomId.vestibule => Ambience.vestibule,
    RoomId.readingRoom => Ambience.readingRoom,
    RoomId.catalogueRoom => Ambience.catalogueRoom,
    RoomId.bindery => Ambience.bindery,
    RoomId.study => Ambience.study,
    RoomId.seventhFloor => Ambience.seventhFloor,
  };

  /// Lets panels be heard as they open and close, however that came about.
  void _hearPanels() {
    void change(bool had, bool has, SoundEffect opening) {
      if (had != has) _sound.play(has ? opening : SoundEffect.close);
    }

    final hasPuzzle = _ui.puzzle != null;
    change(_hadSatchel, _ui.isSatchelOpen, SoundEffect.satchel);
    change(_hadJournal, _ui.isJournalOpen, SoundEffect.page);
    change(_hadPuzzle, hasPuzzle, SoundEffect.step);
    _hadSatchel = _ui.isSatchelOpen;
    _hadJournal = _ui.isJournalOpen;
    _hadPuzzle = hasPuzzle;
  }

  /// Plays what [result] brought, or [otherwise] when it brought nothing.
  void _hear(Transition result, {SoundEffect? otherwise}) {
    final effect = result.found.isNotEmpty
        ? SoundEffect.found
        : result.noted.isNotEmpty
        ? SoundEffect.noted
        : otherwise;
    if (effect != null) _sound.play(effect);
  }

  @override
  void dispose() {
    _sound.surround(Ambience.title);
    _lifecycle.dispose();
    _dark.dispose();
    _ui.dispose();
    super.dispose();
  }

  /// Finishes the room's picture in the dark, then brings up the light.
  Future<void> _arrive() async {
    if (!mounted) return;
    final room = GameScope.of(context).room;
    await GameScope.artOf(
      context,
    ).prepare(pictureName(room), RoomArt.of(room.id).paintStill);
    if (!mounted) return;
    await _dark.reverse();
    if (mounted) setState(() => _isWalking = false);
  }

  Future<void> _walkThrough(RoomExit exit) async {
    _sound.play(SoundEffect.door);
    setState(() {
      _isWalking = true;
      _leaving = exit;
    });
    await _dark.forward();
    if (!mounted) return;
    _notedAtStart = GameScope.of(context).perform(Touch(exit.id)).noted;
    setState(() => _leaving = null);
    await _arrive();
  }

  /// Tries a door: through it if it opens, or what is found if it does not.
  void _tryDoor(RoomExit exit) {
    if (exit.opens.isMet(GameScope.of(context).state)) {
      unawaited(_walkThrough(exit));
    } else {
      _tell(
        exit.label,
        Touch(exit.id),
        about: exit,
        otherwise: SoundEffect.locked,
      );
    }
  }

  /// Lets the solved puzzle shine for a moment before saying what follows.
  Future<void> _finishPuzzle(Transition result) async {
    final title = GameScope.of(context).puzzle(result.solved!).title;
    if (!reduceMotionOf(context)) {
      _isShining = true;
      await Future<void>.delayed(VesperiumMotion.solved);
      _isShining = false;
    }
    if (!mounted) return;
    _notedAtStart = const [];
    _ui.finishPuzzle(
      Message(
        title: title,
        text: GameScope.of(context).addressed(result.text ?? ''),
        found: result.found,
        noted: result.noted,
      ),
    );
  }

  /// Whether the story, not the player, has the stage.
  bool get _isTelling {
    final state = GameScope.of(context).state;
    return state.scene != null || state.ending != null;
  }

  void _touch(RoomObject object) {
    if (_isWalking || _isTelling || !_ui.isExploring) return;
    final held = _ui.heldItem;
    if (held != null) {
      _tell(object.label, UseItemOnObject(held, object.id), about: object);
      return;
    }
    switch (object) {
      case ExaminableObject():
        _tell(object.label, Touch(object.id), about: object);
      case RoomExit():
        _tryDoor(object);
    }
  }

  /// Does [action] and tells the player what came of it.
  void _tell(
    String title,
    GameAction action, {
    RoomObject? about,
    SoundEffect otherwise = SoundEffect.step,
  }) {
    final result = GameScope.of(context).perform(action);
    if (result.state.scene != null) {
      _notedAtStart = result.noted;
      _hear(result, otherwise: SoundEffect.step);
      return;
    }
    if (result.opened case final puzzle?) {
      _ui.openPuzzle(puzzle);
      return;
    }
    final text = result.text;
    if (text == null) return;
    _hear(result, otherwise: otherwise);
    _ui.tell(
      Message(
        title: title,
        text: GameScope.of(context).addressed(text),
        found: result.found,
        noted: result.noted,
        about: about,
      ),
    );
  }

  void _openSatchel() {
    if (_isWalking || _isTelling) return;
    final items = GameScope.of(context).state.items;
    _ui.openSatchel(items.isEmpty ? null : items.last);
  }

  void _openJournal() {
    if (!_isWalking && !_isTelling) _ui.openJournal();
  }

  void _touchItem(Item item) {
    final chosen = _ui.chosenItem;
    if (_ui.isCombining && chosen != null && chosen != item.id) {
      _tell(
        '${GameScope.of(context).item(chosen).name} and '
        '${_lowerFirst(item.name)}',
        CombineItems(chosen, item.id),
      );
    } else {
      _ui.choose(item.id);
    }
  }

  static String _lowerFirst(String text) =>
      text.substring(0, 1).toLowerCase() + text.substring(1);

  void _back() {
    if (!_isWalking && !_isShining) _ui.back();
  }

  void _lookInJournal({String? hintsFor}) {
    if (!_isShining) _ui.openJournal(hintsFor: hintsFor);
  }

  void _pause() {
    if (!_isWalking) _ui.pause();
  }

  Widget _satchel(GameController game) {
    final chosen = _ui.chosenItem;
    return SatchelPanel(
      items: game.items,
      chosen: chosen == null ? null : game.item(chosen),
      description: chosen == null ? '' : game.describe(chosen),
      isCombining: _ui.isCombining,
      onItem: _touchItem,
      onUse: _ui.holdChosen,
      onCombine: _ui.startCombining,
      onClose: _ui.back,
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context);
    final room = game.room;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: VesperiumColors.midnight,
        body: ListenableBuilder(
          listenable: _ui,
          builder: (context, child) {
            final message = _ui.message;
            final held = _ui.heldItem;
            final puzzle = _ui.puzzle;
            // The last word on a puzzle comes before what follows from it.
            final moment = _isWalking || message != null || puzzle != null
                ? null
                : game.moment;
            final ending = _isWalking ? null : game.ending;
            final isBusy =
                !_ui.isExploring || moment != null || ending != null;
            // Behind a dark panel nobody sees the room move.
            final isHidden =
                puzzle != null ||
                _ui.isJournalOpen ||
                _ui.isPaused ||
                ending != null;
            return Stack(
              fit: StackFit.expand,
              children: [
                ExcludeSemantics(
                  excluding: !_ui.isExploring || _isTelling,
                  child: ExcludeFocus(
                    excluding: isBusy,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _Walk(
                          dark: _dark,
                          towards: _leaving,
                          child: TickerMode(
                            enabled: !isHidden,
                            child: RoomStage(
                              room: room,
                              state: game.state,
                              focus: message?.about,
                              onTouched: _touch,
                            ),
                          ),
                        ),
                        _TopBar(
                          title: room.title,
                          isUnsaved: game.isUnsaved,
                          unread: game.journal.unreadCount,
                          onJournal: _openJournal,
                          onSatchel: _openSatchel,
                          onPause: _pause,
                        ),
                        if (!_isWalking)
                          RoomTitleCard(
                            key: ValueKey(room.id),
                            title: room.title,
                          ),
                        if (held != null)
                          HeldItemBar(item: game.item(held), onPutAway: _back),
                      ],
                    ),
                  ),
                ),
                PanelSlot(
                  child: !_ui.isSatchelOpen
                      ? null
                      : ExcludeSemantics(
                          excluding: message != null,
                          child: _satchel(game),
                        ),
                ),
                PanelSlot(
                  child: puzzle == null
                      ? null
                      : ExcludeSemantics(
                          excluding: message != null || _ui.isJournalOpen,
                          child: ExcludeFocus(
                            excluding: message != null || _ui.isJournalOpen,
                            child: PuzzlePanel(
                              game: game,
                              puzzle: game.puzzle(puzzle),
                              onSolved: (result) =>
                                  unawaited(_finishPuzzle(result)),
                              onJournal: _lookInJournal,
                              onHints: () => _lookInJournal(hintsFor: puzzle),
                              onClose: _back,
                            ),
                          ),
                        ),
                ),
                PanelSlot(
                  child: !_ui.isJournalOpen
                      ? null
                      : JournalPanel(
                          game: game,
                          hintsFor: _ui.hintsFor,
                          onClose: _ui.back,
                        ),
                ),
                PanelSlot(
                  child: message == null
                      ? null
                      : MessagePanel(
                          message: message,
                          found: [
                            for (final id in message.found) game.item(id),
                          ],
                          noted: [
                            for (final id in message.noted) game.clue(id),
                          ],
                          onClose: _ui.back,
                        ),
                ),
                PanelSlot(
                  child: moment == null
                      ? null
                      : ExcludeSemantics(
                          excluding: _ui.isPaused,
                          child: DialoguePanel(
                            moment: moment,
                            onAdvance: () => game.perform(const AdvanceScene()),
                            onAnswer: (id) => game.perform(ChooseAnswer(id)),
                            onPause: _pause,
                            addressed: game.addressed,
                            clueTitle: (id) => game.clue(id).title,
                            itemName: (id) => game.item(id).name,
                            notedAtStart: _notedAtStart,
                          ),
                        ),
                ),
                PanelSlot(
                  child: ending == null
                      ? null
                      : ExcludeSemantics(
                          excluding: _ui.isPaused,
                          child: ChapterEndPanel(
                            game: game,
                            ending: ending,
                            onChooseAgain: () =>
                                game.perform(const ChooseAgain()),
                            onLeave: () => Navigator.of(context).pop(),
                          ),
                        ),
                ),
                PanelSlot(
                  child: !_ui.isPaused
                      ? null
                      : PausePanel(
                          onResume: _ui.back,
                          onSettings: () =>
                              openScreen(context, AppScreen.settings),
                          onLeave: () => Navigator.of(context).pop(),
                          isUnsaved: game.isUnsaved,
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Steps toward a door while the light goes, or out of the dark on arrival.
class _Walk extends StatelessWidget {
  const _Walk({required this.dark, required this.towards, required this.child});

  static const double _approach = 0.6;
  static const double _emerge = 0.07;

  final Animation<double> dark;
  final RoomExit? towards;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final still = reduceMotionOf(context);
    final door = towards?.area;
    return LayoutBuilder(
      builder: (context, constraints) {
        final screen = constraints.biggest;
        final middle = screen.center(Offset.zero);
        final target = door == null
            ? middle
            : SceneTransform.fit(
                screen,
              ).toScreen(Offset(door.centreX, door.centreY));
        return AnimatedBuilder(
          animation: dark,
          child: child,
          builder: (context, child) {
            final amount = Curves.easeIn.transform(dark.value);
            final reach = door == null ? _emerge : _approach;
            return Stack(
              fit: StackFit.expand,
              children: [
                ClipRect(
                  child: Transform.scale(
                    scale: still ? 1 : 1 + reach * amount,
                    origin: target - middle,
                    child: child,
                  ),
                ),
                IgnorePointer(
                  child: ColoredBox(
                    color: VesperiumColors.midnight.withValues(alpha: amount),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.isUnsaved,
    required this.unread,
    required this.onJournal,
    required this.onSatchel,
    required this.onPause,
  });

  final String title;

  /// Whether to warn that progress is not being kept.
  final bool isUnsaved;

  /// Clues not yet opened in the journal.
  final int unread;
  final VoidCallback onJournal;
  final VoidCallback onSatchel;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    const shadow = Shadow(color: VesperiumColors.midnight, blurRadius: 8);
    return SafeArea(
      minimum: const EdgeInsets.symmetric(horizontal: VesperiumSpace.m),
      child: Align(
        alignment: Alignment.topCenter,
        child: Row(
          children: [
            Expanded(
              child: IgnorePointer(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.tokens.heading.copyWith(
                          shadows: const [shadow, shadow],
                        ),
                      ),
                    ),
                    if (isUnsaved)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          'Not being saved',
                          style: context.tokens.note.copyWith(
                            color: VesperiumColors.candlelight,
                            shadows: const [shadow, shadow],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            MedallionButton(
              icon: Icons.menu_book,
              tooltip: 'Journal',
              count: unread,
              onPressed: onJournal,
            ),
            const SizedBox(width: VesperiumSpace.s),
            MedallionButton(
              icon: Icons.work_outline,
              tooltip: 'Satchel',
              onPressed: onSatchel,
            ),
            const SizedBox(width: VesperiumSpace.s),
            MedallionButton(
              icon: Icons.pause,
              tooltip: 'Pause',
              onPressed: onPause,
            ),
          ],
        ),
      ),
    );
  }
}
