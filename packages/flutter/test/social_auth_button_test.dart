import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/provider_mark.dart';
import 'package:refraction_ui/src/internal/spinner_ring.dart';

import 'theme_sweep.dart';

void main() {
  Widget app(
    Widget child, {
    RefractionThemeData? data,
    TextDirection direction = TextDirection.ltr,
    double width = 320,
  }) => MaterialApp(
    home: RefractionTheme(
      data: data ?? RefractionThemeData.minimalLight(),
      child: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: Center(
            child: SizedBox(width: width, child: child),
          ),
        ),
      ),
    ),
  );

  final button = find.byType(RefractionSocialAuthButton);
  final mark = find.byType(ProviderMark);
  final badge = find.text('Last used');

  /// The box the badge's text is painted on.
  BoxDecoration badgeBox(WidgetTester tester) =>
      tester
              .widget<DecoratedBox>(
                find
                    .ancestor(of: badge, matching: find.byType(DecoratedBox))
                    .first,
              )
              .decoration
          as BoxDecoration;

  BoxDecoration buttonBox(WidgetTester tester) =>
      tester
              .widget<Container>(
                find.descendant(
                  of: find.byType(RefractionButton),
                  matching: find.byType(Container),
                ),
              )
              .decoration!
          as BoxDecoration;

  expectReadableInEveryTheme(
    'every social auth button',
    () => Padding(
      padding: const EdgeInsets.all(24),
      child: RefractionSocialAuthRow(
        children: [
          for (final provider in RefractionSocialProvider.values)
            RefractionSocialAuthButton(
              provider: provider,
              lastUsed: true,
              onPressed: () {},
            ),
          RefractionSocialAuthButton(
            provider: RefractionSocialProvider.google,
            loading: true,
            onPressed: () {},
          ),
        ],
      ),
    ),
  );

  testWidgets('every provider has a mark of its own, as large as the last', (
    tester,
  ) async {
    for (final provider in RefractionSocialProvider.values) {
      await tester.pumpWidget(
        app(RefractionSocialAuthButton(provider: provider, onPressed: () {})),
      );
      expect(tester.widget<ProviderMark>(mark).provider, provider);
      expect(tester.getSize(mark), const Size(18, 18));
      expect(find.byType(Icon), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a mark of one colour follows the text, the others keep theirs', (
    tester,
  ) async {
    const text = Color(0xFF112233);
    Future<void> show(RefractionSocialProvider provider) => tester.pumpWidget(
      app(
        RefractionSocialAuthButton(
          provider: provider,
          style: const RefractionSocialAuthButtonStyle(
            button: RefractionButtonStyle(foreground: text),
          ),
          onPressed: () {},
        ),
      ),
    );
    await show(RefractionSocialProvider.github);
    expect(mark, paints..path(color: text));
    await show(RefractionSocialProvider.apple);
    expect(mark, paints..path(color: text));
    await show(RefractionSocialProvider.google);
    expect(
      mark,
      paints
        ..path(color: const Color(0xFF4285F4))
        ..path(color: const Color(0xFF34A853))
        ..path(color: const Color(0xFFFBBC05))
        ..path(color: const Color(0xFFEA4335)),
    );
  });

  testWidgets('a disabled button dims its mark', (tester) async {
    await tester.pumpWidget(
      app(
        const RefractionSocialAuthButton(
          provider: RefractionSocialProvider.google,
        ),
      ),
    );
    // With the whole button, not by a colour of its own.
    final faded = tester.widget<Opacity>(
      find.ancestor(of: mark, matching: find.byType(Opacity)).first,
    );
    expect(faded.opacity, 0.5);
    expect(mark, paints..path(color: const Color(0xFF4285F4)));
  });

  testWidgets('the badge sits on the top edge, inside the end corner', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        app(
          direction: direction,
          RefractionSocialAuthButton(
            provider: RefractionSocialProvider.github,
            lastUsed: true,
            onPressed: () {},
          ),
        ),
      );
      final outer = tester.getRect(button);
      final inner = tester.getRect(badge);
      expect(inner.center.dy, moreOrLessEquals(outer.top));
      expect(inner.left, greaterThan(outer.left));
      expect(inner.right, lessThan(outer.right));
      expect(inner.center.dx > outer.center.dx, direction == TextDirection.ltr);
    }
  });

  testWidgets('a button has the sizes of any button, with one mark', (
    tester,
  ) async {
    final tokens = RefractionThemeData.minimalLight();
    for (final (size, height, lifted) in [
      (RefractionButtonSize.xs, tokens.controlHeightSm - 4, 0.75),
      (RefractionButtonSize.sm, tokens.controlHeightSm, 0.75),
      (RefractionButtonSize.defaultSize, tokens.controlHeightMd, 0.5),
      (RefractionButtonSize.lg, tokens.controlHeightLg, 0.5),
    ]) {
      await tester.pumpWidget(
        app(
          data: tokens,
          width: 460,
          RefractionSocialAuthButton(
            provider: RefractionSocialProvider.google,
            size: size,
            lastUsed: true,
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(button).height, height);
      expect(tester.getSize(mark), const Size(18, 18));
      final box = tester.getRect(find.byType(RefractionBadge));
      expect(box.height, 18);
      // The label of a small button is close to its top edge.
      expect(
        box.top,
        moreOrLessEquals(tester.getRect(button).top - 18 * lifted),
      );
    }
  });

  testWidgets('a press on the badge reaches the button', (tester) async {
    var presses = 0;
    await tester.pumpWidget(
      app(
        RefractionSocialAuthButton(
          provider: RefractionSocialProvider.github,
          lastUsed: true,
          onPressed: () => presses++,
        ),
      ),
    );
    await tester.tapAt(tester.getCenter(badge) + const Offset(0, 4));
    expect(presses, 1);
  });

  testWidgets('its words stay where they are beside the spinner', (
    tester,
  ) async {
    Future<void> show({required bool loading, String? words}) =>
        tester.pumpWidget(
          app(
            width: 460,
            RefractionSocialAuthButton(
              provider: RefractionSocialProvider.google,
              loading: loading,
              loadingLabel: words,
              onPressed: () {},
            ),
          ),
        );
    await show(loading: false);
    final rest = tester.getRect(find.text('Continue with Google'));

    await show(loading: true);
    final spinner = find.byType(SpinnerRing);
    expect(tester.getSize(spinner), const Size(18, 18));
    final words = find.descendant(
      of: find.ancestor(of: spinner, matching: find.byType(Row)).first,
      matching: find.text('Continue with Google'),
    );
    expect(tester.getRect(words), rest);

    await show(loading: true, words: 'Opening Google…');
    expect(find.text('Opening Google…'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(RefractionButton)),
      isSemantics(label: 'Opening Google…', isButton: true, isEnabled: false),
    );
  });

  testWidgets('keeps its name while the spinner is in place of the mark', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      app(
        RefractionSocialAuthButton(
          provider: RefractionSocialProvider.apple,
          loading: true,
          onPressed: () {},
        ),
      ),
    );
    expect(
      find.bySemanticsLabel(RegExp('Continue with Apple')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    const every = Color(0xFF778899);
    final tokens = RefractionThemeData.minimalLight();
    const everyButton = RefractionButtonStyle(
      background: every,
      borderRadius: BorderRadius.zero,
    );
    const socialButtons = RefractionSocialAuthButtonStyle(
      button: RefractionButtonStyle(
        variants: {
          RefractionButtonVariant.outline: RefractionButtonStyle(
            background: themed,
          ),
        },
      ),
      iconSize: 24,
      gap: 20,
      badgeBackground: themed,
      badgeRadius: BorderRadius.zero,
    );
    for (final (
          List<RefractionComponentStyle<dynamic>> styles,
          style,
          fill,
          badgeFill,
          size,
        )
        in [
          (
            const <RefractionComponentStyle<dynamic>>[],
            null,
            tokens.colors.background,
            tokens.colors.primary,
            18.0,
          ),
          (const [everyButton], null, every, tokens.colors.primary, 18.0),
          (const [everyButton, socialButtons], null, themed, themed, 24.0),
          (
            const [everyButton, socialButtons],
            const RefractionSocialAuthButtonStyle(
              button: RefractionButtonStyle(background: own),
              badgeBackground: own,
              iconSize: 20,
            ),
            own,
            own,
            20.0,
          ),
        ]) {
      await tester.pumpWidget(
        app(
          data: tokens.copyWith(componentStyles: styles),
          RefractionSocialAuthButton(
            provider: RefractionSocialProvider.google,
            lastUsed: true,
            style: style,
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(buttonBox(tester).color, fill);
      expect(badgeBox(tester).color, badgeFill);
      expect(tester.getSize(mark), Size.square(size));
    }
    expect(buttonBox(tester).borderRadius, BorderRadius.zero);
    expect(badgeBox(tester).borderRadius, BorderRadius.zero);
    expect(
      tester.getRect(find.text('Continue with Google')).left -
          tester.getRect(mark).right,
      20,
    );
  });

  testWidgets('a long label in a narrow place takes a second line', (
    tester,
  ) async {
    Future<double> height(double width) async {
      await tester.pumpWidget(
        app(
          width: width,
          RefractionSocialAuthButton(
            provider: RefractionSocialProvider.microsoft,
            onPressed: () {},
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      return tester.getSize(button).height;
    }

    final one = await height(460);
    expect(await height(160), greaterThan(one));
    expect(
      tester.widget<Text>(find.text('Continue with Microsoft')).overflow,
      isNull,
    );
  });

  testWidgets('its keys press it', (tester) async {
    var presses = 0;
    await tester.pumpWidget(
      app(
        RefractionSocialAuthButton(
          provider: RefractionSocialProvider.google,
          shortcut: 'Alt+G',
          onPressed: () => presses++,
        ),
      ),
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyG);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    expect(presses, 1);
  });

  testWidgets(
    'asked to, it takes a finger beside it',
    (tester) async {
      var presses = 0;
      Future<void> tapAbove({required bool touchTarget}) async {
        await tester.pumpWidget(
          app(
            SizedBox(
              height: 80,
              child: Center(
                child: RefractionSocialAuthButton(
                  provider: RefractionSocialProvider.google,
                  size: RefractionButtonSize.sm,
                  touchTarget: touchTarget,
                  onPressed: () => presses++,
                ),
              ),
            ),
          ),
        );
        final box = tester.getRect(button);
        await tester.tapAt(box.topCenter - const Offset(0, 4));
      }

      await tapAbove(touchTarget: false);
      expect(presses, 0);
      await tapAbove(touchTarget: true);
      expect(presses, 1);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('a row has one column, then two, with the room of the theme', (
    tester,
  ) async {
    Future<(Rect, Rect)> show(double width, {double? spacing}) async {
      await tester.pumpWidget(
        app(
          width: width,
          data: RefractionThemeData.minimalLight().copyWith(spacingMd: 20),
          RefractionSocialAuthRow(
            spacing: spacing,
            children: [
              for (final provider in [
                RefractionSocialProvider.google,
                RefractionSocialProvider.apple,
              ])
                RefractionSocialAuthButton(
                  provider: provider,
                  onPressed: () {},
                ),
            ],
          ),
        ),
      );
      return (tester.getRect(button.first), tester.getRect(button.last));
    }

    var (first, last) = await show(320);
    expect(last.top - first.bottom, 20);
    expect(first.width, 320);
    (first, last) = await show(600);
    expect(last.left - first.right, 20);
    expect(last.top, first.top);
    (first, last) = await show(600, spacing: 4);
    expect(last.left - first.right, 4);
  });

  testWidgets('a style of the row sets its room and the least width of a '
      'button', (tester) async {
    Future<(Rect, Rect)> show({
      RefractionSocialAuthButtonStyle? themed,
      RefractionSocialAuthButtonStyle? own,
      double? breakpoint,
    }) async {
      await tester.pumpWidget(
        app(
          width: 500,
          data: RefractionThemeData.minimalLight().copyWith(
            componentStyles: [?themed],
          ),
          RefractionSocialAuthRow(
            style: own,
            breakpoint: breakpoint,
            children: const [
              SizedBox(key: Key('first'), height: 40),
              SizedBox(key: Key('last'), height: 40),
            ],
          ),
        ),
      );
      return (
        tester.getRect(find.byKey(const Key('first'))),
        tester.getRect(find.byKey(const Key('last'))),
      );
    }

    var (first, last) = await show();
    expect(last.left - first.right, 12);

    const themed = RefractionSocialAuthButtonStyle(
      rowGap: 20,
      rowMinWidth: 200,
    );
    (first, last) = await show(themed: themed);
    expect(last.left - first.right, 20);

    (first, last) = await show(
      themed: themed,
      own: const RefractionSocialAuthButtonStyle(rowMinWidth: 241),
    );
    expect(last.top - first.bottom, 20, reason: 'two of 241 do not fit');
    expect(first.width, 500, reason: 'a button fills its line');

    (first, last) = await show(themed: themed, breakpoint: 501);
    expect(last.top - first.bottom, 20);
  });

  testWidgets('the keyboard presses it', (tester) async {
    var presses = 0;
    await tester.pumpWidget(
      app(
        RefractionSocialAuthButton(
          provider: RefractionSocialProvider.google,
          onPressed: () => presses++,
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(presses, 1);
  });
}
