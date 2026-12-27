import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/domain/content/room.dart';
import 'package:vesperium/domain/content/room_map.dart';
import 'package:vesperium/presentation/room/scene_transform.dart';

import '../helpers/app_harness.dart';

void main() {
  const screens = {
    'small 16:9 phone': Size(640, 360),
    '18:9 phone': Size(720, 360),
    '20:9 phone': Size(914, 411),
    'very wide phone': Size(1000, 400),
    '4:3 tablet': Size(1024, 768),
    'nearly square foldable': Size(840, 760),
  };

  for (final MapEntry(key: name, value: screen) in screens.entries) {
    test('fits a $name', () {
      final transform = SceneTransform.fit(screen);
      const visible = RoomMap.alwaysVisible;
      final topLeft = transform.toScreen(Offset(visible.x, visible.y));
      final bottomRight = transform.toScreen(
        Offset(visible.right, visible.bottom),
      );

      // Everything essential is on the screen.
      expect(topLeft.dx, greaterThanOrEqualTo(-0.001));
      expect(topLeft.dy, greaterThanOrEqualTo(-0.001));
      expect(bottomRight.dx, lessThanOrEqualTo(screen.width + 0.001));
      expect(bottomRight.dy, lessThanOrEqualTo(screen.height + 0.001));

      // The scene is centred, and points convert both ways.
      expect(
        (transform.toScreen(const Offset(1000, 450)) -
                screen.center(Offset.zero))
            .distance,
        lessThan(0.001),
      );
      const point = Offset(431, 287);
      final back = transform.toScene(transform.toScreen(point));
      expect((back - point).distance, lessThan(0.001));
    });

    test('every object can be touched on a $name', () async {
      final map = await diskRooms();
      final transform = SceneTransform.fit(screen);
      for (final room in map.rooms) {
        for (final object in room.objects) {
          final area = transform.touchArea(object.area);
          final reason = '${room.id.key}.${object.id}';
          expect(area.width, greaterThan(47.999), reason: reason);
          expect(area.height, greaterThan(47.999), reason: reason);
          expect(area.left, greaterThan(-0.001), reason: reason);
          expect(area.right, lessThan(screen.width + 0.001), reason: reason);
          expect(
            transform.objectAt(area.center, room.objects),
            same(object),
            reason: reason,
          );
        }
      }
    });
  }

  test('small objects grow, and the nearest centre wins', () {
    const left = ExaminableObject(
      id: 'left',
      label: 'Left',
      area: HitArea(900, 400, 20, 20),
      interactions: [],
    );
    const right = ExaminableObject(
      id: 'right',
      label: 'Right',
      area: HitArea(960, 400, 20, 20),
      interactions: [],
    );
    final transform = SceneTransform.fit(const Size(800, 360));
    RoomObject? at(double x) => transform.objectAt(
      transform.toScreen(Offset(x, 410)),
      const [left, right],
    );
    expect(at(925), same(left));
    expect(at(955), same(right));
    expect(at(300), isNull);
  });
}
