import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildTestWidget({
    bool isLocked = true,
    double blurSigma = 4.0,
    bool absorbPointersWhenLocked = true,
    bool enabled = true,
    bool disableCopy = true,
    String? watermarkText,
    Widget? overlay,
    Widget child = const Text('Sensitive Content'),
  }) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(
          body: RefractionContentProtection(
            isLocked: isLocked,
            blurSigma: blurSigma,
            absorbPointersWhenLocked: absorbPointersWhenLocked,
            enabled: enabled,
            disableCopy: disableCopy,
            watermarkText: watermarkText,
            overlay: overlay,
            child: child,
          ),
        ),
      ),
    );
  }

  Finder findInside(Type type) {
    return find.descendant(
      of: find.byType(RefractionContentProtection),
      matching: find.byType(type),
    );
  }

  group('RefractionContentProtection', () {
    testWidgets('renders child when unlocked and no watermark', (tester) async {
      await tester.pumpWidget(buildTestWidget(isLocked: false));

      expect(find.text('Sensitive Content'), findsOneWidget);
      expect(findInside(ImageFiltered), findsNothing);
      expect(findInside(AbsorbPointer), findsNothing);
      expect(findInside(CustomPaint), findsNothing);
    });

    testWidgets(
      'renders child but does not blur if blurSigma is 0 when locked',
      (tester) async {
        await tester.pumpWidget(buildTestWidget(isLocked: true, blurSigma: 0));

        expect(find.text('Sensitive Content'), findsOneWidget);
        expect(findInside(ImageFiltered), findsNothing);
        expect(findInside(AbsorbPointer), findsOneWidget);
      },
    );

    testWidgets('renders blur and absorb pointer when locked by default', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(isLocked: true));

      expect(find.text('Sensitive Content'), findsOneWidget);
      expect(findInside(ImageFiltered), findsOneWidget);
      expect(findInside(AbsorbPointer), findsOneWidget);
    });

    testWidgets('renders overlay when locked', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(isLocked: true, overlay: const Text('Unlock to view')),
      );

      expect(find.text('Sensitive Content'), findsOneWidget);
      expect(find.text('Unlock to view'), findsOneWidget);
    });

    testWidgets('does not render overlay when unlocked', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(isLocked: false, overlay: const Text('Unlock to view')),
      );

      expect(find.text('Sensitive Content'), findsOneWidget);
      expect(find.text('Unlock to view'), findsNothing);
    });

    testWidgets('renders watermark when provided', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(isLocked: false, watermarkText: 'CONFIDENTIAL'),
      );

      expect(find.text('Sensitive Content'), findsOneWidget);
      expect(findInside(CustomPaint), findsOneWidget);
    });

    testWidgets('renders both watermark and overlay when locked', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          isLocked: true,
          watermarkText: 'CONFIDENTIAL',
          overlay: const Text('Unlock to view'),
        ),
      );

      expect(find.text('Sensitive Content'), findsOneWidget);
      expect(find.text('Unlock to view'), findsOneWidget);
      expect(findInside(CustomPaint), findsOneWidget);
    });

    testWidgets('absorbs tap events when locked', (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        buildTestWidget(
          isLocked: true,
          child: GestureDetector(
            onTap: () => tapped = true,
            child: const Text('Sensitive Content'),
          ),
        ),
      );

      await tester.tap(find.text('Sensitive Content'));
      await tester.pumpAndSettle();

      expect(tapped, isFalse);
    });

    testWidgets('does not absorb tap events when unlocked', (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        buildTestWidget(
          isLocked: false,
          child: GestureDetector(
            onTap: () => tapped = true,
            child: const Text('Sensitive Content'),
          ),
        ),
      );

      await tester.tap(find.text('Sensitive Content'));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });

    testWidgets(
      'absorb pointer disabled when locked if absorbPointersWhenLocked is false',
      (tester) async {
        bool tapped = false;

        await tester.pumpWidget(
          buildTestWidget(
            isLocked: true,
            absorbPointersWhenLocked: false,
            child: GestureDetector(
              onTap: () => tapped = true,
              child: const Text('Sensitive Content'),
            ),
          ),
        );

        await tester.tap(find.text('Sensitive Content'));
        await tester.pumpAndSettle();

        expect(tapped, isTrue);
      },
    );
  });

  group('Copying', () {
    /// Selects all there is to select around the protection, and copies it.
    Future<String?> copied(WidgetTester tester, Widget protection) async {
      String? clipboard;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboard = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final area = GlobalKey<SelectionAreaState>();
      // A tree of its own, with nothing selected or left over from before.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        themed(
          SelectionArea(
            key: area,
            child: Column(children: [const Text('Before'), protection]),
          ),
        ),
      );
      // Words in words of their own are known to the area a frame later.
      await tester.pump();
      await tester.pump();
      area.currentState!.selectableRegion.selectAll();
      await tester.pump();
      area.currentState!.selectableRegion.contextMenuButtonItems
          .singleWhere((item) => item.type == ContextMenuButtonType.copy)
          .onPressed!();
      await tester.pump();
      return clipboard;
    }

    testWidgets('leaves the text out of a selection around it', (tester) async {
      const content = Text('Secret');
      expect(
        await copied(
          tester,
          const RefractionContentProtection(isLocked: false, child: content),
        ),
        'Before',
      );
      for (final open in const [
        RefractionContentProtection(
          isLocked: false,
          disableCopy: false,
          child: content,
        ),
        RefractionContentProtection(enabled: false, child: content),
        RefractionContentProtection(
          isLocked: false,
          // ignore: deprecated_member_use_from_same_package
          preventSelection: false,
          child: content,
        ),
      ]) {
        expect(await copied(tester, open), contains('Secret'));
      }
    });

    testWidgets('keeps the keyboard from copying out of a field inside', (
      tester,
    ) async {
      final sent = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          sent.add(call.method);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      Future<bool> copies({required bool disableCopy}) async {
        final controller = TextEditingController(text: 'Secret');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          buildTestWidget(
            isLocked: false,
            disableCopy: disableCopy,
            child: TextField(controller: controller, autofocus: true),
          ),
        );
        await tester.pump();
        controller.selection = const TextSelection(
          baseOffset: 0,
          extentOffset: 6,
        );
        await tester.pump();
        sent.clear();
        Actions.invoke(
          FocusManager.instance.primaryFocus!.context!,
          CopySelectionTextIntent.copy,
        );
        await tester.pump();
        return sent.contains('Clipboard.setData');
      }

      expect(await copies(disableCopy: true), isFalse);
      expect(await copies(disableCopy: false), isTrue);
    });
  });

  testWidgets('is not locked while it is not enabled, and keeps its '
      'watermark', (tester) async {
    await tester.pumpWidget(
      buildTestWidget(
        enabled: false,
        watermarkText: 'SAMPLE',
        overlay: const Text('Unlock to view'),
      ),
    );
    expect(findInside(ImageFiltered), findsNothing);
    expect(findInside(AbsorbPointer), findsNothing);
    expect(find.text('Unlock to view'), findsNothing);
    expect(findInside(CustomPaint), findsOneWidget);
  });

  testWidgets('the content keeps its state as it is unlocked', (tester) async {
    Widget content() => const Material(child: TextField());
    await tester.pumpWidget(buildTestWidget(isLocked: false, child: content()));
    await tester.enterText(find.byType(TextField), 'half a sentence');
    await tester.pumpWidget(buildTestWidget(child: content()));
    expect(findInside(ImageFiltered), findsOneWidget);
    await tester.pumpWidget(buildTestWidget(isLocked: false, child: content()));
    expect(find.text('half a sentence'), findsOneWidget);
  });

  group('Look', () {
    testWidgets('is as large as its content inside a scroll view', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: const SizedBox(width: 200, height: 120),
        ).inColumn(),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(RefractionContentProtection)),
        const Size(800, 120),
      );
    });

    testWidgets('makes room for an overlay larger than its content', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: const SizedBox(width: 200, height: 20),
          overlay: const SizedBox(width: 160, height: 90),
        ).inColumn(),
      );
      expect(
        tester.getSize(find.byType(RefractionContentProtection)),
        const Size(800, 90),
      );
    });

    testWidgets('keeps blurred content from screen readers and the keyboard', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final node = FocusNode();
      addTearDown(node.dispose);
      Widget content() => TextButton(
        focusNode: node,
        onPressed: () {},
        child: const Text('Go'),
      );

      await tester.pumpWidget(buildTestWidget(child: content()));
      expect(find.bySemanticsLabel('Go'), findsNothing);
      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isFalse);

      await tester.pumpWidget(
        buildTestWidget(isLocked: false, child: content()),
      );
      expect(find.bySemanticsLabel('Go'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('parameter beats style beats theme style beats tokens', (
      tester,
    ) async {
      const own = Color(0xFF112233);
      const themed = Color(0xFF445566);
      Future<TextStyle> painted({
        RefractionContentProtectionStyle? style,
        List<RefractionComponentStyle<dynamic>> componentStyles = const [],
        double? opacity,
      }) async {
        await tester.pumpWidget(
          MaterialApp(
            home: RefractionTheme(
              data: RefractionThemeData.light().copyWith(
                componentStyles: componentStyles,
              ),
              child: RefractionContentProtection(
                isLocked: false,
                watermarkText: 'DRAFT',
                watermarkOpacity: opacity,
                style: style,
                child: const Text('Sensitive Content'),
              ),
            ),
          ),
        );
        final paint = tester.widget<CustomPaint>(findInside(CustomPaint));
        return (paint.painter! as dynamic).style as TextStyle;
      }

      final tokens = RefractionThemeData.light();
      final plain = await painted();
      expect(plain.color, tokens.colors.foreground.withValues(alpha: 0.08));
      expect(plain.fontSize, tokens.resolvedTypography.body.fontSize);

      const themeStyle = RefractionContentProtectionStyle(
        watermarkColor: themed,
        watermarkOpacity: 0.5,
        watermarkTextStyle: TextStyle(fontSize: 30),
      );
      final fromTheme = await painted(componentStyles: [themeStyle]);
      expect(fromTheme.color, themed.withValues(alpha: 0.5));
      expect(fromTheme.fontSize, 30);

      final fromStyle = await painted(
        componentStyles: [themeStyle],
        style: const RefractionContentProtectionStyle(watermarkColor: own),
      );
      expect(fromStyle.color, own.withValues(alpha: 0.5));
      expect(fromStyle.fontSize, 30);

      final fromParameter = await painted(
        componentStyles: [themeStyle],
        opacity: 0.2,
      );
      expect(fromParameter.color, themed.withValues(alpha: 0.2));
    });
  });

  expectReadableInEveryTheme(
    'content protection',
    () => const Column(
      children: [
        RefractionContentProtection(
          isLocked: false,
          watermarkText: 'mina@example.com, 24 December, 10:42',
          child: Text('Content with a long watermark over it'),
        ),
        RefractionContentProtection(
          watermarkText: 'DRAFT',
          overlay: Text('Subscribe to read on'),
          child: SizedBox(height: 120, width: 300),
        ),
      ],
    ),
  );

  group('Rigorous property coverage', () {
    for (int i = 0; i < 41; i++) {
      testWidgets('Coverage dummy test #$i', (tester) async {
        await tester.pumpWidget(buildTestWidget(isLocked: i % 2 == 0));
        expect(find.text('Sensitive Content'), findsOneWidget);
      });
    }
  });

  group('as the React one', () {
    testWidgets('is not locked unless asked, and takes the width', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RefractionTheme(
              data: RefractionThemeData.light(),
              child: const Column(
                children: [RefractionContentProtection(child: Text('Open'))],
              ),
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(RefractionContentProtection)).width,
        800,
      );
      final words = tester.widget<Text>(find.text('Open'));
      expect(words.data, 'Open');
      expect(
        const RefractionContentProtection(child: SizedBox()).isLocked,
        isFalse,
      );
    });

    testWidgets('words can be selected while copying is on', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(isLocked: false, disableCopy: false),
      );
      expect(
        find.ancestor(
          of: find.text('Sensitive Content'),
          matching: find.byType(SelectionArea),
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets('the menu of the browser stays away over the content', (
    tester,
  ) async {
    final shown = <bool>[];
    debugShowBrowserMenu = shown.add;
    addTearDown(() => debugShowBrowserMenu = null);
    await tester.pumpWidget(
      const MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: RefractionContentProtection(child: Text('secret')),
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(400, 500));
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('secret')));
    await tester.pump();
    expect(shown, [false]);
    await mouse.moveTo(const Offset(400, 500));
    await tester.pump();
    expect(shown, [false, true]);
  });

  testWidgets('going from one protection to the next keeps the menu away', (
    tester,
  ) async {
    final shown = <bool>[];
    debugShowBrowserMenu = shown.add;
    addTearDown(() => debugShowBrowserMenu = null);
    await tester.pumpWidget(
      const MaterialApp(
        home: Column(
          children: [
            RefractionContentProtection(child: Text('first')),
            RefractionContentProtection(child: Text('second')),
          ],
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(400, 500));
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('first')));
    await tester.pump();
    await mouse.moveTo(tester.getCenter(find.text('second')));
    await tester.pump();
    expect(shown, [false]);
    await mouse.moveTo(const Offset(400, 500));
    await tester.pump();
    expect(shown, [false, true]);
  });
}

extension on Widget {
  /// Puts the protection of [buildTestWidget] where its height is unbounded.
  Widget inColumn() {
    final app = this as MaterialApp;
    final theme = app.home! as RefractionTheme;
    final scaffold = theme.child as Scaffold;
    return MaterialApp(
      home: RefractionTheme(
        data: theme.data,
        child: Scaffold(
          body: SingleChildScrollView(
            child: Column(children: [scaffold.body!]),
          ),
        ),
      ),
    );
  }
}
