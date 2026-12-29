import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/focus_ring.dart';

void main() {
  const colour = Color(0xFF000000);

  test('the ring of a field is half over its outline, half outside', () {
    final ring = focusRing(
      shown: true,
      color: colour,
      width: 2,
      gap: fieldRingGap,
    )!;
    final side = (ring.border! as Border).top;
    // What it takes outside the box it is drawn on.
    expect(side.strokeOutset, 1);
    expect(side.strokeInset, 1);
  });

  test('a square box has a square ring', () {
    final ring = focusRing(
      shown: true,
      color: colour,
      width: 2,
      borderRadius: BorderRadius.zero,
    )!;
    expect(ring.borderRadius, isNull);
  });
}
