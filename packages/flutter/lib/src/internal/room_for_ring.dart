import 'package:flutter/widgets.dart';

/// Cuts off what scrolls a little outside its box, so that the focus ring of
/// something at its edge stays whole.
class RoomForRing extends CustomClipper<Rect> {
  const RoomForRing();

  @override
  Rect getClip(Size size) => (Offset.zero & size).inflate(4);

  @override
  bool shouldReclip(RoomForRing oldClipper) => false;
}
