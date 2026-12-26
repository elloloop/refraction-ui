import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'shown_once.dart';
import 'theme_sweep.dart';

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
      .ancestor(of: find.text(title), matching: find.byType(Container))
      .first;

  BoxDecoration boxOf(WidgetTester tester, String title) =>
      tester.widget<Container>(toast(title)).decoration! as BoxDecoration;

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
        Icons.check_circle_outline,
      ),
      (
        RefractionToastVariant.warning,
        colors.warningText,
        Icons.warning_amber_rounded,
      ),
      (
        RefractionToastVariant.error,
        colors.destructiveText,
        Icons.cancel_outlined,
      ),
    ]) {
      final title = variant.name;
      RefractionToast.show(context: context, title: title, variant: variant);
      await tester.pump();
      expect(tester.widget<Text>(find.text(title)).style?.color, color);
      expect(boxOf(tester, title).color?.a, 1);
      final mark = find.descendant(
        of: toast(title),
        matching: find.byType(Icon),
      );
      if (icon == null) {
        expect(mark, findsNothing);
      } else {
        expect(tester.widget<Icon>(mark).icon, icon);
        expect(tester.widget<Icon>(mark).color, color);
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
    final button = find.byType(RefractionButton);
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
    expect(tester.getSize(toast('Saved')).width, 320);
    expect(tester.takeException(), isNull);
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
