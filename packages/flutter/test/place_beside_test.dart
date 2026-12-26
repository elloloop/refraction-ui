import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/place_beside.dart';

void main() {
  const window = Rect.fromLTRB(8, 8, 992, 792);
  const middle = Rect.fromLTRB(450, 380, 550, 420);

  ({RefractionPlacement side, Offset at}) place(
    RefractionPlacement side, {
    Rect trigger = middle,
    Size size = const Size(200, 100),
    Rect window = window,
    RefractionPlacementAlign align = RefractionPlacementAlign.center,
    TextDirection direction = TextDirection.ltr,
  }) => placeBeside(
    trigger: trigger,
    size: size,
    window: window,
    side: side,
    align: align,
    direction: direction,
    gap: 4,
  );

  test('stands on the side it is told to, at the middle of the trigger', () {
    for (final (side, at) in const [
      (RefractionPlacement.top, Offset(400, 276)),
      (RefractionPlacement.bottom, Offset(400, 424)),
      (RefractionPlacement.left, Offset(246, 350)),
      (RefractionPlacement.right, Offset(554, 350)),
    ]) {
      expect(place(side), (side: side, at: at));
    }
  });

  test('lines up with the start or the end of the trigger', () {
    double left(RefractionPlacementAlign align, TextDirection direction) =>
        place(
          RefractionPlacement.bottom,
          align: align,
          direction: direction,
        ).at.dx;
    const start = RefractionPlacementAlign.start;
    const end = RefractionPlacementAlign.end;
    expect(left(start, TextDirection.ltr), 450);
    expect(left(end, TextDirection.ltr), 350);
    expect(left(start, TextDirection.rtl), 350);
    expect(left(end, TextDirection.rtl), 450);
    for (final direction in TextDirection.values) {
      double top(RefractionPlacementAlign align) => place(
        RefractionPlacement.right,
        align: align,
        direction: direction,
      ).at.dy;
      expect(top(start), 380);
      expect(top(end), 320);
    }
  });

  test('goes to the other side when only there is room', () {
    for (final (side, other, trigger) in const [
      (
        RefractionPlacement.top,
        RefractionPlacement.bottom,
        Rect.fromLTRB(450, 10, 550, 50),
      ),
      (
        RefractionPlacement.bottom,
        RefractionPlacement.top,
        Rect.fromLTRB(450, 750, 550, 790),
      ),
      (
        RefractionPlacement.left,
        RefractionPlacement.right,
        Rect.fromLTRB(10, 380, 110, 420),
      ),
      (
        RefractionPlacement.right,
        RefractionPlacement.left,
        Rect.fromLTRB(890, 380, 990, 420),
      ),
    ]) {
      expect(place(side, trigger: trigger).side, other);
    }
  });

  test('goes under the trigger when there is room on neither side of it', () {
    expect(
      place(
        RefractionPlacement.right,
        trigger: const Rect.fromLTRB(110, 300, 210, 340),
        window: const Rect.fromLTRB(8, 8, 312, 632),
      ),
      (side: RefractionPlacement.bottom, at: const Offset(60, 344)),
    );
  });

  test('never leaves the window', () {
    for (final align in RefractionPlacementAlign.values) {
      double left(Rect trigger) => place(
        RefractionPlacement.bottom,
        trigger: trigger,
        align: align,
      ).at.dx;
      expect(left(const Rect.fromLTRB(0, 380, 40, 420)), 8);
      expect(left(const Rect.fromLTRB(960, 380, 1000, 420)), 792);
    }
    expect(
      place(RefractionPlacement.bottom, size: const Size(200, 700)).at.dy,
      92,
    );
    expect(
      place(RefractionPlacement.bottom, size: const Size(2000, 2000)).at,
      const Offset(8, 8),
    );
  });
}
