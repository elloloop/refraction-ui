import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/nav_look.dart';

void main() {
  testWidgets('a name is as wide as its words, to a fraction of a pixel', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.05)),
              child: Material(
                child: Center(
                  child: NavLabel(
                    look: NavLook.of(context),
                    label: 'abc',
                    style: NavLook.of(context).textStyle(selected: false),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final words = tester.renderObject<RenderBox>(find.text('abc'));
    final width = tester.getSize(find.byType(NavLabel)).width;
    expect(
      width,
      moreOrLessEquals(words.getMaxIntrinsicWidth(double.infinity)),
    );
    expect(width, isNot(width.ceilToDouble()));
  });
}
