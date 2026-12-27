import 'package:flutter/widgets.dart';
import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/engine/game_state.dart';
import 'package:vesperium/presentation/art/bindery_art.dart';
import 'package:vesperium/presentation/art/catalogue_room_art.dart';
import 'package:vesperium/presentation/art/reading_room_art.dart';
import 'package:vesperium/presentation/art/room_life_art.dart';
import 'package:vesperium/presentation/art/room_mystery_art.dart';
import 'package:vesperium/presentation/art/seventh_floor_art.dart';
import 'package:vesperium/presentation/art/study_art.dart';
import 'package:vesperium/presentation/art/vestibule_art.dart';

/// How one room is drawn: a still picture, and what lives in it.
@immutable
class RoomArt {
  const RoomArt({
    required this.paintStill,
    required this.lights,
    this.dustRise = 1,
    required this.mist,
    this.paintExtra,
    this.paintChanges,
  });

  final void Function(Canvas canvas) paintStill;
  final List<RoomLight> lights;

  /// How often dust crosses the room in one loop. Negative falls.
  final int dustRise;

  /// The colour of the mist on the floor.
  final int mist;

  /// Movement that only this room has.
  final void Function(Canvas canvas, double t)? paintExtra;

  /// What the player's actions have changed, painted over the still picture.
  final void Function(Canvas canvas, double t, GameState state)? paintChanges;

  static RoomArt of(RoomId id) => switch (id) {
    RoomId.vestibule => const RoomArt(
      paintStill: paintVestibule,
      dustRise: -1,
      mist: 0xFF8C9BE0,
      paintExtra: _vestibuleLife,
      paintChanges: _vestibuleChanges,
      lights: [
        RoomLight(1000, 122, 190, 0xFFFFB95E, 0.34, 41),
        RoomLight(1520, 480, 150, 0xFF8E63E8, 0.2, 6),
      ],
    ),
    RoomId.readingRoom => const RoomArt(
      paintStill: paintReadingRoom,
      mist: 0xFF8C9BE0,
      paintExtra: readingRoomMystery,
      paintChanges: _readingRoomChanges,
      dustRise: -1,
      lights: [
        RoomLight(1565, 500, 170, 0xFF9A6CFF, 0.32, 7),
        RoomLight(485, 566, 130, 0xFFFFD890, 0.26, 5),
      ],
    ),
    RoomId.catalogueRoom => const RoomArt(
      paintStill: paintCatalogueRoom,
      mist: 0xFF6FA898,
      paintExtra: catalogueRoomMystery,
      dustRise: -1,
      lights: [
        RoomLight(760, 122, 170, 0xFFFFB95E, 0.26, 37),
        RoomLight(1220, 122, 170, 0xFFFFB95E, 0.26, 43),
      ],
    ),
    RoomId.bindery => const RoomArt(
      paintStill: paintBindery,
      mist: 0xFFB87850,
      paintExtra: binderyMystery,
      lights: [
        RoomLight(1662, 580, 260, 0xFFFF7A2C, 0.42, 59),
        RoomLight(1120, 552, 190, 0xFFFFB95E, 0.26, 31),
      ],
    ),
    RoomId.study => const RoomArt(
      paintStill: paintStudy,
      mist: 0xFF8E6BD0,
      paintExtra: studyMystery,
      dustRise: -1,
      lights: [
        RoomLight(1130, 508, 210, 0xFFFFB95E, 0.28, 39),
        RoomLight(1718, 500, 210, 0xFF9A6CFF, 0.34, 7),
      ],
    ),
    RoomId.seventhFloor => const RoomArt(
      paintStill: paintSeventhFloor,
      mist: 0xFF9A6CFF,
      paintExtra: seventhFloorMystery,
      dustRise: 2,
      lights: [
        RoomLight(1000, 300, 330, 0xFF9A6CFF, 0.36, 6),
        RoomLight(550, 556, 170, 0xFFFFF0CC, 0.34, 5),
        RoomLight(1450, 556, 150, 0xFF8E63E8, 0.34, 9),
      ],
    ),
  };
}

void _vestibuleLife(Canvas canvas, double t) {
  vestibuleMystery(canvas, t);
  paintFanlightRain(canvas, t);
}

void _vestibuleChanges(Canvas canvas, double t, GameState state) {
  if (state.flags.contains('lamp_lit')) paintLitDeskLamp(canvas, t);
  if (state.isSolved('P02')) paintRunningClock(canvas, t);
}

void _readingRoomChanges(Canvas canvas, double t, GameState state) {
  final lamps = state.puzzles['P03'];
  if (lamps != null) paintDeskLamps(canvas, t, lamps.board);
  if (state.isSolved('P03')) paintOpenPanel(canvas, t);
}
