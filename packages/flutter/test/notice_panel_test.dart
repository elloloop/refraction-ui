import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/notice_panel.dart';

import 'widget_test_helper.dart';

void main() {
  final data = RefractionThemeData.minimalLight();
  const color = Color(0xFF123456);

  Future<void> pump(WidgetTester tester, {required bool web}) =>
      tester.pumpWidget(
        themed(
          NoticePanel(
            data: data,
            background: const Color(0xFFFFFFFF),
            foreground: color,
            borderColor: color,
            announced: true,
            web: web,
            title: 'Saved',
            child: const Text('All of it'),
          ),
        ),
      );

  Semantics outer(WidgetTester tester) => tester.widget(
    find
        .descendant(
          of: find.byType(NoticePanel),
          matching: find.byType(Semantics),
        )
        .first,
  );

  testWidgets('in a browser an announced notice is an alert with a heading', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, web: true);
    expect(outer(tester).properties.role, SemanticsRole.alert);
    expect(outer(tester).properties.liveRegion, isFalse);
    final title = tester.getSemantics(find.text('Saved'));
    expect(title.flagsCollection.isHeader, isTrue);
    expect(title.headingLevel, 5);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('elsewhere it is one live text', (tester) async {
    await pump(tester, web: false);
    expect(outer(tester).properties.role, isNull);
    expect(outer(tester).properties.liveRegion, isTrue);
  });

  group('beside an action', () {
    Widget host(Widget child, {TextDirection direction = TextDirection.ltr}) =>
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Directionality(
              textDirection: direction,
              child: Scaffold(body: Center(child: child)),
            ),
          ),
        );
    const long =
        'A description that is long enough to take several lines in a narrow '
        'notice, so that the first line and the middle are far apart.';
    Widget callout({String? title}) => SizedBox(
      width: 360,
      child: RefractionCallout(
        variant: RefractionCalloutVariant.info,
        title: title,
        description: long,
        action: const Text('Undo'),
      ),
    );

    testWidgets('the icon is in the middle of a text without a title', (
      tester,
    ) async {
      await tester.pumpWidget(host(callout()));
      expect(
        tester.getCenter(find.byType(RefractionIcon)).dy,
        moreOrLessEquals(tester.getCenter(find.text(long)).dy, epsilon: 1),
      );
    });

    testWidgets('the icon stays on the title where there is a description', (
      tester,
    ) async {
      await tester.pumpWidget(host(callout(title: 'Saved')));
      expect(
        tester.getCenter(find.byType(RefractionIcon)).dy,
        moreOrLessEquals(tester.getCenter(find.text('Saved')).dy, epsilon: 1),
      );
    });

    testWidgets('mirrors right to left', (tester) async {
      await tester.pumpWidget(
        host(callout(title: 'Saved'), direction: TextDirection.rtl),
      );
      expect(
        tester.getCenter(find.byType(RefractionIcon)).dx,
        greaterThan(tester.getCenter(find.text('Saved')).dx),
      );
    });

    testWidgets('takes large text and a word longer than its line', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: SizedBox(
              width: 320,
              child: RefractionCallout(
                title: 'Saved',
                description: 'x' * 80,
                action: const Text('Undo'),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
