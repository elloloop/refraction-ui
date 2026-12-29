import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show Assertiveness;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'shown_once.dart';
import 'theme_sweep.dart';

import 'line_icon_find.dart';

void main() {
  Future<BuildContext> page(
    WidgetTester tester, {
    RefractionThemeData? data,
    bool still = false,
  }) async {
    late BuildContext shownFrom;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: child!,
        ),
        home: RefractionTheme(
          data: data ?? RefractionThemeData.light(),
          child: Scaffold(
            body: Builder(
              builder: (context) {
                shownFrom = context;
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      ),
    );
    return shownFrom;
  }

  /// The toast itself: the box around [title].
  Finder toast(String title) => find
      .ancestor(
        of: find.text(title),
        matching: find.byWidgetPredicate(
          (widget) => widget is Container && widget.decoration != null,
        ),
      )
      .first;

  BoxDecoration boxOf(WidgetTester tester, String title) =>
      tester.widget<Container>(toast(title)).decoration! as BoxDecoration;

  testWidgets('Tab comes to it, and dismissing it gives the focus back', (
    tester,
  ) async {
    final context = await page(tester);
    final before = FocusManager.instance.primaryFocus;
    RefractionToast.show(context: context, title: 'Saved');
    await tester.pumpAndSettle();
    bool onCross() => Focus.of(tester.element(find.text('\u00d7'))).hasFocus;
    for (var i = 0; i < 5 && !onCross(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(onCross(), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
    expect(FocusManager.instance.primaryFocus, before);
  });

  testWidgets('its lines are 20 high, its action has no fill of its own', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final context = await page(tester);
    RefractionToast.show(
      context: context,
      title: 'Saved',
      actionLabel: 'View',
      onAction: () {},
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.text('Saved')).height, 20);
    final action = tester.widget<RefractionButton>(
      find.widgetWithText(RefractionButton, 'View'),
    );
    expect(action.style!.background!.a, 0);
    expect(find.bySemanticsLabel('Notifications'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('shows its words at the bottom end corner, then goes away', (
    tester,
  ) async {
    final context = await page(tester);
    RefractionToast.show(
      context: context,
      title: 'Saved',
      description: 'Your changes have been synced.',
      duration: const Duration(seconds: 2),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Your changes have been synced.'), findsOneWidget);
    expect(
      tester.getRect(toast('Saved')).bottomRight,
      const Offset(800 - 16, 600 - 16),
    );

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('toasts that are up together stack', (tester) async {
    final context = await page(tester);
    RefractionToast.show(
      context: context,
      title: 'First',
      duration: const Duration(seconds: 1),
    );
    RefractionToast.show(context: context, title: 'Second');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final second = tester.getRect(toast('Second'));
    expect(tester.getRect(toast('First')).bottom, second.top - 8);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('First'), findsNothing);
    expect(tester.getRect(toast('Second')), second);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsNothing);
  });

  testWidgets('keeps within a narrow screen, and above its keyboard', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(280, 600);
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    addTearDown(tester.view.reset);
    final context = await page(tester, still: true);
    RefractionToast.show(context: context, title: 'word ' * 20);
    await tester.pump();
    final rect = tester.getRect(toast('word ' * 20));
    expect(rect.left, 16);
    expect(rect.right, 280 - 16);
    expect(rect.bottom, 600 - 200 - 16);
  });

  testWidgets('leaves nothing behind when its page is taken away', (
    tester,
  ) async {
    final context = await page(tester);
    RefractionToast.show(context: context, title: 'Saved');
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    // The test fails if a timer is still running at its end.
  });

  testWidgets('appears and leaves at once for a person who asked for less '
      'motion', (tester) async {
    final context = await page(tester, still: true);
    RefractionToast.show(context: context, title: 'Saved');
    await tester.pump();
    final fade = find.ancestor(
      of: find.text('Saved'),
      matching: find.byType(FadeTransition),
    );
    expect(tester.widget<FadeTransition>(fade.first).opacity.value, 1);
    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('is said by a screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    final context = await page(tester);
    RefractionToast.show(context: context, title: 'Saved');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester.getSemantics(find.text('Saved')).flagsCollection.isLiveRegion,
      isTrue,
    );
    handle.dispose();
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionToastStyle(
          background: themed,
          borderRadius: BorderRadius.zero,
          borderWidth: 0,
          width: 200,
        ),
      ],
    );
    final context = await page(tester, data: data, still: true);
    RefractionToast.show(context: context, title: 'Themed');
    RefractionToast.show(
      context: context,
      title: 'Own',
      style: const RefractionToastStyle(background: own),
    );
    await tester.pump();
    expect(boxOf(tester, 'Themed').color, themed);
    expect(boxOf(tester, 'Own').color, own);
    for (final title in ['Themed', 'Own']) {
      expect(boxOf(tester, title).borderRadius, BorderRadius.zero);
      expect(boxOf(tester, title).border, isNull);
      expect(tester.getSize(toast(title)).width, 200);
    }
  });

  testWidgets('a status has its color on an opaque fill, and its icon', (
    tester,
  ) async {
    final context = await page(tester, still: true);
    final colors = RefractionThemeData.light().colors;
    for (final (variant, color, icon) in [
      (RefractionToastVariant.standard, colors.popoverForeground, null),
      (
        RefractionToastVariant.success,
        colors.successText,
        RefractionIcons.successCircle,
      ),
      (
        RefractionToastVariant.warning,
        colors.warningText,
        RefractionIcons.warningTriangle,
      ),
      (
        RefractionToastVariant.error,
        colors.destructiveText,
        RefractionIcons.errorCircle,
      ),
    ]) {
      final title = variant.name;
      RefractionToast.show(context: context, title: title, variant: variant);
      await tester.pump();
      expect(tester.widget<Text>(find.text(title)).style?.color, color);
      expect(boxOf(tester, title).color?.a, 1);
      final mark = find.descendant(
        of: toast(title),
        matching: find.byWidgetPredicate((widget) => widget is RefractionIcon),
      );
      if (icon == null) {
        expect(mark, findsNothing);
      } else {
        expect(tester.widget<RefractionIcon>(mark).shape, icon);
        expect(IconTheme.of(tester.element(mark)).color, color);
      }
    }
  });

  testWidgets('closes with its one action, which runs once', (tester) async {
    final handle = tester.ensureSemantics();
    final context = await page(tester);
    var undone = 0;
    RefractionToast.show(
      context: context,
      title: 'Deleted',
      actionLabel: 'Undo',
      onAction: () => undone++,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // As high as a toast without an action, and room for a finger all the same.
    expect(tester.getSize(toast('Deleted')).height, lessThan(52));
    final button = find.widgetWithText(RefractionButton, 'Undo');
    expect(
      tester.getSemantics(button),
      isSemantics(label: 'Undo', isButton: true, hasTapAction: true),
    );
    await tester.tapAt(tester.getRect(button).topCenter - const Offset(0, 5));
    await tester.tap(button);
    expect(undone, 1);

    await tester.pumpAndSettle();
    expect(find.text('Deleted'), findsNothing);
    handle.dispose();
  });

  testWidgets('offers no action without something to do', (tester) async {
    final context = await page(tester, still: true);
    RefractionToast.show(context: context, title: 'Saved', actionLabel: 'Undo');
    await tester.pump();
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('waits while a person points at it', (tester) async {
    final context = await page(tester);
    RefractionToast.show(context: context, title: 'Saved');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Saved')));
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Saved'), findsOneWidget);

    await mouse.moveTo(Offset.zero);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('a long action leaves the text its half', (tester) async {
    final context = await page(tester, still: true);
    RefractionToast.show(
      context: context,
      title: 'Saved',
      actionLabel: 'word ' * 20,
      onAction: () {},
    );
    await tester.pump();
    expect(tester.getSize(toast('Saved')).width, 384);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a person closes it with its cross, or with Escape inside it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final context = await page(tester, still: true);
    void show(String title) => RefractionToast.show(
      context: context,
      title: title,
      duration: Duration.zero,
      dismissLabel: 'Close $title',
    );
    Finder cross(String title) => find.descendant(
      of: toast(title),
      matching: find.widgetWithText(RefractionButton, '\u00d7'),
    );
    show('First');
    show('Second');
    await tester.pump();
    expect(
      tester.getSemantics(cross('First')),
      isSemantics(label: 'Close First', isButton: true, hasTapAction: true),
    );
    // Beside the first line, 8 pixels from the edge.
    expect(
      tester.getCenter(cross('First')).dy,
      tester.getCenter(find.text('First')).dy,
    );
    expect(
      tester.getRect(toast('First')).right - 1 - 8,
      tester.getRect(cross('First')).right,
    );

    await tester.tap(cross('First'));
    await tester.pumpAndSettle();
    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);

    Focus.of(tester.element(find.text('\u00d7'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsNothing);
    handle.dispose();
  });

  testWidgets('stays without a duration, until the app closes it', (
    tester,
  ) async {
    final context = await page(tester);
    final waiting = RefractionToast.show(
      context: context,
      title: 'Offline',
      duration: Duration.zero,
    );
    await tester.pump(const Duration(minutes: 5));
    expect(find.text('Offline'), findsOneWidget);
    waiting.dismiss();
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsNothing);
    waiting.dismiss();

    // Closed before it was ever on the screen.
    RefractionToast.show(context: context, title: 'Never').dismiss();
    await tester.pumpAndSettle();
    expect(find.text('Never'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a description alone is the message, and an icon can be another '
      'or none', (tester) async {
    final context = await page(tester, still: true);
    final colors = RefractionThemeData.light().colors;
    RefractionToast.show(context: context, description: 'Copied');
    RefractionToast.show(
      context: context,
      title: 'Sent',
      variant: RefractionToastVariant.success,
      icon: const Icon(Icons.send),
    );
    RefractionToast.show(
      context: context,
      title: 'Error: not sent',
      variant: RefractionToastVariant.error,
      showIcon: false,
    );
    await tester.pump();
    final message = tester.widget<Text>(find.text('Copied')).style!;
    expect(message.color, colors.popoverForeground);
    expect(message.fontWeight, isNot(FontWeight.w600));
    expect(find.byIcon(Icons.send), findsOneWidget);
    expect(findLineIcon(RefractionIcons.successCircle), findsNothing);
    expect(findLineIcon(RefractionIcons.errorCircle), findsNothing);
  });

  testWidgets('an error interrupts a screen reader, a success does not', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final context = await page(tester, still: true);
    RefractionToast.show(
      context: context,
      title: 'Not saved',
      description: 'You are offline.',
      variant: RefractionToastVariant.error,
      actionLabel: 'Retry',
      onAction: () {},
    );
    RefractionToast.show(
      context: context,
      title: 'Saved',
      variant: RefractionToastVariant.success,
    );
    await tester.pump();
    final said = tester.takeAnnouncements();
    expect(said.single.message, 'Not saved. You are offline. Retry');
    expect(said.single.assertiveness, Assertiveness.assertive);
    bool live(String title) =>
        tester.getSemantics(find.text(title)).flagsCollection.isLiveRegion;
    // Said once, and not again by its region.
    expect(live('Not saved'), isFalse);
    expect(live('Saved'), isTrue);
    handle.dispose();
  });

  testWidgets('its cross and its movement take a style', (tester) async {
    const ink = Color(0xFF112233);
    final context = await page(tester);
    RefractionToast.show(
      context: context,
      title: 'Saved',
      style: const RefractionToastStyle(
        closeColor: ink,
        closeSize: 12,
        duration: Duration(milliseconds: 40),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final fade = find.ancestor(
      of: find.text('Saved'),
      matching: find.byType(FadeTransition),
    );
    expect(tester.widget<FadeTransition>(fade.first).opacity.value, 1);
    final sign = find.text('\u00d7');
    expect(DefaultTextStyle.of(tester.element(sign)).style.color, ink);
    expect(tester.widget<Text>(sign).style!.fontSize, 12);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('a style can correct one variant and the action', (tester) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionToastStyle(
          variants: {
            RefractionToastVariant.error: RefractionToastStyle(
              background: themed,
              actionStyle: RefractionButtonStyle(foreground: themed),
            ),
          },
        ),
      ],
    );
    final context = await page(tester, data: data, still: true);
    void show(String title, {RefractionToastStyle? style}) =>
        RefractionToast.show(
          context: context,
          title: title,
          variant: RefractionToastVariant.error,
          actionLabel: 'Retry $title',
          onAction: () {},
          style: style,
        );
    show('Themed');
    show(
      'Own',
      style: const RefractionToastStyle(
        background: own,
        actionStyle: RefractionButtonStyle(foreground: own),
      ),
    );
    RefractionToast.show(context: context, title: 'Saved');
    await tester.pump();
    for (final (title, color) in [('Themed', themed), ('Own', own)]) {
      expect(boxOf(tester, title).color, color);
      expect(
        DefaultTextStyle.of(
          tester.element(find.text('Retry $title')),
        ).style.color,
        color,
      );
    }
    expect(boxOf(tester, 'Saved').color, data.colors.popover);
  });

  expectReadableInEveryTheme(
    'a toast',
    () => ShownOnce(
      show: (context) {
        for (final variant in RefractionToastVariant.values) {
          RefractionToast.show(
            context: context,
            title: 'A ${variant.name} toast',
            description: 'With a line under it.',
            variant: variant,
            actionLabel: 'Undo ${variant.name}',
            onAction: () {},
          );
        }
        RefractionToast.show(context: context, title: 'Message sent');
        RefractionToast.show(
          context: context,
          title: 'Saved',
          description: 'Your changes have been synced to every device.',
        );
      },
    ),
  );
}
