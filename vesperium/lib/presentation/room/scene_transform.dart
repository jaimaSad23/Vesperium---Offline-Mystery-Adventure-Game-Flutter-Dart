import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:vesperium/domain/content/room.dart';
import 'package:vesperium/domain/content/room_map.dart';
import 'package:vesperium/presentation/common/art_cache.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// Fits the 2000 x 900 scene to any screen, and converts between the two.
///
/// The middle 1600 x 900 is always visible. Phones fill the height and show
/// more or less of the sides. Squarer screens fit the width, with bands above
/// and below.
@immutable
class SceneTransform {
  const SceneTransform._(this.screen, this.scale, this.origin);

  factory SceneTransform.fit(Size screen) {
    const scene = ArtCache.sceneSize;
    const visible = RoomMap.alwaysVisible;
    final scale = min(
      screen.width / visible.width,
      screen.height / visible.height,
    );
    return SceneTransform._(
      screen,
      scale,
      Offset(
        (screen.width - scene.width * scale) / 2,
        (screen.height - scene.height * scale) / 2,
      ),
    );
  }

  final Size screen;
  final double scale;

  /// Where the scene's top left corner lies on the screen.
  final Offset origin;

  Offset toScreen(Offset scenePoint) => origin + scenePoint * scale;

  Offset toScene(Offset screenPoint) => (screenPoint - origin) / scale;

  /// The part of the screen that the scene covers.
  Rect get covered =>
      (origin & (ArtCache.sceneSize * scale)).intersect(Offset.zero & screen);

  /// The touch area of [area] on the screen: never smaller than a fingertip,
  /// and never pushed off the edge.
  Rect touchArea(HitArea area) {
    final centre = toScreen(Offset(area.centreX, area.centreY));
    final width = max(area.width * scale, VesperiumSpace.touchTarget);
    final height = max(area.height * scale, VesperiumSpace.touchTarget);
    final left = (centre.dx - width / 2).clamp(0, screen.width - width);
    final top = (centre.dy - height / 2).clamp(0, screen.height - height);
    return Rect.fromLTWH(left.toDouble(), top.toDouble(), width, height);
  }

  /// The object under [screenPoint]. Where enlarged areas overlap, the one
  /// whose centre is nearest wins.
  RoomObject? objectAt(Offset screenPoint, List<RoomObject> objects) {
    RoomObject? best;
    var nearest = double.infinity;
    for (final object in objects) {
      final area = touchArea(object.area);
      if (!area.contains(screenPoint)) continue;
      final distance = (area.center - screenPoint).distance;
      if (distance < nearest) {
        nearest = distance;
        best = object;
      }
    }
    return best;
  }

  @override
  bool operator ==(Object other) =>
      other is SceneTransform && other.screen == screen;

  @override
  int get hashCode => screen.hashCode;
}
