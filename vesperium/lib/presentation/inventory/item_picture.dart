import 'package:flutter/widgets.dart';
import 'package:vesperium/presentation/art/item_art.dart';

/// The drawing of an item. Its name is always given beside it as text.
class ItemPicture extends StatelessWidget {
  const ItemPicture({required this.id, required this.size, super.key});

  final String id;
  final double size;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(size: Size.square(size), painter: _ItemPainter(id)),
    );
  }
}

class _ItemPainter extends CustomPainter {
  const _ItemPainter(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) => paintItem(canvas, size, id);

  @override
  bool shouldRepaint(_ItemPainter oldDelegate) => oldDelegate.id != id;
}
