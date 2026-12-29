import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  final background = RefractionThemeData.light().colors.background;

  Widget buildTestApp(Widget child) {
    return RefractionTheme(
      data: RefractionThemeData.light(),
      child: MaterialApp(
        home: Scaffold(
          body: Center(
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Finder getFrameContainer() {
    return find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).border != null,
    );
  }

  group('RefractionDeviceFrame Basics', () {
    testWidgets('renders successfully with default settings', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestApp(const RefractionDeviceFrame()));
      expect(find.byType(RefractionDeviceFrame), findsOneWidget);
    });

    testWidgets('default device is iphone', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp(const RefractionDeviceFrame()));
      final semantics = tester.getSemantics(find.byType(RefractionDeviceFrame));
      expect(semantics.label, 'iPhone device frame in portrait orientation');
    });

    testWidgets('default orientation is portrait', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp(const RefractionDeviceFrame()));
      final semantics = tester.getSemantics(find.byType(RefractionDeviceFrame));
      expect(semantics.label, contains('portrait'));
    });

    testWidgets('displays a child widget', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(child: Text('Device Content')),
        ),
      );
      expect(find.text('Device Content'), findsOneWidget);
    });
  });

  group('Device Types and Semantics', () {
    testWidgets('iphone semantics', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(device: RefractionDeviceType.iphone),
        ),
      );
      final semantics = tester.getSemantics(find.byType(RefractionDeviceFrame));
      expect(semantics.label, 'iPhone device frame in portrait orientation');
    });

    testWidgets('ipad semantics', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(device: RefractionDeviceType.ipad),
        ),
      );
      final semantics = tester.getSemantics(find.byType(RefractionDeviceFrame));
      expect(semantics.label, 'iPad device frame in portrait orientation');
    });

    testWidgets('androidPhone semantics', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.androidPhone,
          ),
        ),
      );
      final semantics = tester.getSemantics(find.byType(RefractionDeviceFrame));
      expect(
        semantics.label,
        'Android Phone device frame in portrait orientation',
      );
    });

    testWidgets('androidTablet semantics', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.androidTablet,
          ),
        ),
      );
      final semantics = tester.getSemantics(find.byType(RefractionDeviceFrame));
      expect(
        semantics.label,
        'Android Tablet device frame in portrait orientation',
      );
    });
  });

  group('Orientation Semantics', () {
    testWidgets('landscape orientation semantics', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.iphone,
            orientation: RefractionDeviceOrientation.landscape,
          ),
        ),
      );
      final semantics = tester.getSemantics(find.byType(RefractionDeviceFrame));
      expect(semantics.label, 'iPhone device frame in landscape orientation');
    });

    testWidgets('ipad landscape orientation semantics', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.ipad,
            orientation: RefractionDeviceOrientation.landscape,
          ),
        ),
      );
      final semantics = tester.getSemantics(find.byType(RefractionDeviceFrame));
      expect(semantics.label, 'iPad device frame in landscape orientation');
    });

    testWidgets('androidPhone landscape orientation semantics', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.androidPhone,
            orientation: RefractionDeviceOrientation.landscape,
          ),
        ),
      );
      final semantics = tester.getSemantics(find.byType(RefractionDeviceFrame));
      expect(
        semantics.label,
        'Android Phone device frame in landscape orientation',
      );
    });

    testWidgets('androidTablet landscape orientation semantics', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.androidTablet,
            orientation: RefractionDeviceOrientation.landscape,
          ),
        ),
      );
      final semantics = tester.getSemantics(find.byType(RefractionDeviceFrame));
      expect(
        semantics.label,
        'Android Tablet device frame in landscape orientation',
      );
    });
  });

  group('Dimensions: Portrait', () {
    testWidgets('iphone has correct portrait dimensions', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(device: RefractionDeviceType.iphone),
        ),
      );
      final container = tester.widget<Container>(getFrameContainer().first);
      expect(container.constraints?.maxWidth, 375);
      expect(container.constraints?.maxHeight, 812);
    });

    testWidgets('ipad has correct portrait dimensions', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(device: RefractionDeviceType.ipad),
        ),
      );
      final container = tester.widget<Container>(getFrameContainer().first);
      expect(container.constraints?.maxWidth, 810);
      expect(container.constraints?.maxHeight, 1080);
    });

    testWidgets('androidPhone has correct portrait dimensions', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.androidPhone,
          ),
        ),
      );
      final container = tester.widget<Container>(getFrameContainer().first);
      expect(container.constraints?.maxWidth, 360);
      expect(container.constraints?.maxHeight, 800);
    });

    testWidgets('androidTablet has correct portrait dimensions', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.androidTablet,
          ),
        ),
      );
      final container = tester.widget<Container>(getFrameContainer().first);
      expect(container.constraints?.maxWidth, 800);
      expect(container.constraints?.maxHeight, 1280);
    });
  });

  group('Dimensions: Landscape', () {
    testWidgets('iphone has correct landscape dimensions', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.iphone,
            orientation: RefractionDeviceOrientation.landscape,
          ),
        ),
      );
      final container = tester.widget<Container>(getFrameContainer().first);
      expect(container.constraints?.maxWidth, 812);
      expect(container.constraints?.maxHeight, 375);
    });

    testWidgets('ipad has correct landscape dimensions', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.ipad,
            orientation: RefractionDeviceOrientation.landscape,
          ),
        ),
      );
      final container = tester.widget<Container>(getFrameContainer().first);
      expect(container.constraints?.maxWidth, 1080);
      expect(container.constraints?.maxHeight, 810);
    });

    testWidgets('androidPhone has correct landscape dimensions', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.androidPhone,
            orientation: RefractionDeviceOrientation.landscape,
          ),
        ),
      );
      final container = tester.widget<Container>(getFrameContainer().first);
      expect(container.constraints?.maxWidth, 800);
      expect(container.constraints?.maxHeight, 360);
    });

    testWidgets('androidTablet has correct landscape dimensions', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.androidTablet,
            orientation: RefractionDeviceOrientation.landscape,
          ),
        ),
      );
      final container = tester.widget<Container>(getFrameContainer().first);
      expect(container.constraints?.maxWidth, 1280);
      expect(container.constraints?.maxHeight, 800);
    });
  });

  group('Notch Rendering', () {
    testWidgets('iphone renders notch in portrait', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(device: RefractionDeviceType.iphone),
        ),
      );

      // Look for the specific notch container (width = 363 * 0.4 = 145.2)
      final notchFinder = find.byWidgetPredicate((widget) {
        if (widget is Container) {
          final box = widget.constraints;
          return (box?.maxWidth ?? 0).roundToDouble() == 145 &&
              box?.maxHeight == 30;
        }
        return false;
      });
      expect(notchFinder, findsOneWidget);
    });

    testWidgets('iphone renders notch in landscape', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.iphone,
            orientation: RefractionDeviceOrientation.landscape,
          ),
        ),
      );
      // It is on the side, at the head of the phone: 363 * 0.4 = 145.2 long.
      final notchFinder = find.byWidgetPredicate((widget) {
        if (widget is Container) {
          final box = widget.constraints;
          return box?.maxWidth == 30 &&
              (box?.maxHeight ?? 0).roundToDouble() == 145;
        }
        return false;
      });
      expect(notchFinder, findsOneWidget);
    });

    testWidgets('ipad does not render notch', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(device: RefractionDeviceType.ipad),
        ),
      );
      // No notch should have height 30
      final notchFinder = find.byWidgetPredicate(
        (widget) => widget is Container && widget.constraints?.maxHeight == 30,
      );
      expect(notchFinder, findsNothing);
    });

    testWidgets('androidPhone does not render notch', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.androidPhone,
          ),
        ),
      );
      final notchFinder = find.byWidgetPredicate(
        (widget) => widget is Container && widget.constraints?.maxHeight == 30,
      );
      expect(notchFinder, findsNothing);
    });

    testWidgets('androidTablet does not render notch', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.androidTablet,
          ),
        ),
      );
      final notchFinder = find.byWidgetPredicate(
        (widget) => widget is Container && widget.constraints?.maxHeight == 30,
      );
      expect(notchFinder, findsNothing);
    });
  });

  group('Home Indicator Rendering', () {
    testWidgets('iphone renders home indicator in portrait', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(device: RefractionDeviceType.iphone),
        ),
      );
      // width = 363 * 0.35 = 127.05: of the screen
      final homeIndFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.constraints?.maxHeight == 5 &&
            (widget.constraints!.maxWidth - 127.05).abs() < 0.01,
      );
      expect(homeIndFinder, findsOneWidget);
    });

    testWidgets('iphone renders home indicator in landscape', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.iphone,
            orientation: RefractionDeviceOrientation.landscape,
          ),
        ),
      );
      // width = 800 * 0.35 = 280: of the screen
      final homeIndFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.constraints?.maxHeight == 5 &&
            (widget.constraints!.maxWidth - 280).abs() < 0.01,
      );
      expect(homeIndFinder, findsOneWidget);
    });

    testWidgets('ipad renders home indicator in portrait', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(device: RefractionDeviceType.ipad),
        ),
      );
      // width = 798 * 0.35 = 279.3: of the screen
      final homeIndFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.constraints?.maxHeight == 5 &&
            (widget.constraints!.maxWidth - 279.3).abs() < 0.01,
      );
      expect(homeIndFinder, findsOneWidget);
    });

    testWidgets('ipad renders home indicator in landscape', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.ipad,
            orientation: RefractionDeviceOrientation.landscape,
          ),
        ),
      );
      // width = 1068 * 0.35 = 373.8: of the screen
      final homeIndFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.constraints?.maxHeight == 5 &&
            (widget.constraints!.maxWidth - 373.8).abs() < 0.01,
      );
      expect(homeIndFinder, findsOneWidget);
    });

    testWidgets('androidPhone does not render home indicator', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.androidPhone,
          ),
        ),
      );
      final homeIndFinder = find.byWidgetPredicate(
        (widget) => widget is Container && widget.constraints?.maxHeight == 5,
      );
      expect(homeIndFinder, findsNothing);
    });

    testWidgets('androidTablet does not render home indicator', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.androidTablet,
          ),
        ),
      );
      final homeIndFinder = find.byWidgetPredicate(
        (widget) => widget is Container && widget.constraints?.maxHeight == 5,
      );
      expect(homeIndFinder, findsNothing);
    });
  });

  group('Border Widths and Radius Constraints', () {
    testWidgets('iphone has correct border width and radius', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(device: RefractionDeviceType.iphone),
        ),
      );
      final container = tester.widget<Container>(getFrameContainer().first);
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.border?.top.width, 6);
      expect(decoration.borderRadius, BorderRadius.circular(44));
    });

    testWidgets('ipad has correct border width and radius', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(device: RefractionDeviceType.ipad),
        ),
      );
      final container = tester.widget<Container>(getFrameContainer().first);
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.border?.top.width, 6);
      expect(decoration.borderRadius, BorderRadius.circular(18));
    });

    testWidgets('androidPhone has correct border width and radius', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.androidPhone,
          ),
        ),
      );
      final container = tester.widget<Container>(getFrameContainer().first);
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.border?.top.width, 4);
      expect(decoration.borderRadius, BorderRadius.circular(24));
    });

    testWidgets('androidTablet has correct border width and radius', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.androidTablet,
          ),
        ),
      );
      final container = tester.widget<Container>(getFrameContainer().first);
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.border?.top.width, 4);
      expect(decoration.borderRadius, BorderRadius.circular(16));
    });
  });

  group('Shadow and Inner Clipping', () {
    testWidgets('frame has soft shadow', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(device: RefractionDeviceType.iphone),
        ),
      );
      final container = tester.widget<Container>(getFrameContainer().first);
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.boxShadow, isNotEmpty);
      expect(decoration.boxShadow!.length, 2);
    });

    testWidgets('frame uses ClipRRect for inner child', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(device: RefractionDeviceType.iphone),
        ),
      );
      final clipRRect = tester.widget<ClipRRect>(find.byType(ClipRRect));
      // iphone: radius 44, border 6 => inner radius 38
      expect(clipRRect.borderRadius, BorderRadius.circular(38));
    });

    testWidgets('ipad frame inner clipping', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(device: RefractionDeviceType.ipad),
        ),
      );
      final clipRRect = tester.widget<ClipRRect>(find.byType(ClipRRect));
      // ipad: radius 18, border 6 => inner radius 12
      expect(clipRRect.borderRadius, BorderRadius.circular(12));
    });

    testWidgets('androidPhone frame inner clipping', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.androidPhone,
          ),
        ),
      );
      final clipRRect = tester.widget<ClipRRect>(find.byType(ClipRRect));
      // androidPhone: radius 24, border 4 => inner radius 20
      expect(clipRRect.borderRadius, BorderRadius.circular(20));
    });

    testWidgets('androidTablet frame inner clipping', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.androidTablet,
          ),
        ),
      );
      final clipRRect = tester.widget<ClipRRect>(find.byType(ClipRRect));
      // androidTablet: radius 16, border 4 => inner radius 12
      expect(clipRRect.borderRadius, BorderRadius.circular(12));
    });
  });

  group('Background Color', () {
    testWidgets('screen background takes theme background color', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(device: RefractionDeviceType.iphone),
        ),
      );
      final container = tester.widget<Container>(
        find
            .byWidgetPredicate((w) => w is Container && w.color == background)
            .first,
      );
      expect(container.color, background);
    });

    testWidgets('notches have black background', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(device: RefractionDeviceType.iphone),
        ),
      );
      final notchContainer = tester.widget<Container>(
        find.byWidgetPredicate(
          (w) => w is Container && w.constraints?.maxHeight == 30,
        ),
      );
      expect((notchContainer.decoration as BoxDecoration).color, Colors.black);
    });

    testWidgets('home indicator has correct color', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(device: RefractionDeviceType.iphone),
        ),
      );
      final homeInd = tester.widget<Container>(
        find.byWidgetPredicate(
          (w) => w is Container && w.constraints?.maxHeight == 5,
        ),
      );
      expect(
        (homeInd.decoration as BoxDecoration).color,
        RefractionThemeData.light().colors.foreground.withValues(alpha: 0.4),
      );
    });
  });

  group('Child layout', () {
    testWidgets('child expands properly within frame', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionDeviceFrame(
            device: RefractionDeviceType.iphone,
            child: SizedBox(width: 50, height: 50),
          ),
        ),
      );
      // Find the screen container that wraps the child
      final screenContainer = find
          .byWidgetPredicate((w) => w is Container && w.color == background)
          .first;
      expect(screenContainer, findsOneWidget);
    });
  });

  group('Multiple Frames on Screen', () {
    testWidgets('Can render all device types without crashing', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const SingleChildScrollView(
            child: Column(
              children: [
                RefractionDeviceFrame(device: RefractionDeviceType.iphone),
                RefractionDeviceFrame(device: RefractionDeviceType.ipad),
                RefractionDeviceFrame(
                  device: RefractionDeviceType.androidPhone,
                ),
                RefractionDeviceFrame(
                  device: RefractionDeviceType.androidTablet,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.byType(RefractionDeviceFrame), findsNWidgets(4));
    });
  });

  group('Look', () {
    BoxDecoration frameOf(WidgetTester tester) =>
        tester.widget<Container>(getFrameContainer().first).decoration!
            as BoxDecoration;

    Widget themed({RefractionDeviceFrameStyle? own, bool withStyle = true}) =>
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light().copyWith(
              componentStyles: withStyle
                  ? const [
                      RefractionDeviceFrameStyle(
                        borderColor: Color(0xFF123456),
                        radius: 30,
                      ),
                    ]
                  : const [],
            ),
            child: Center(
              child: FittedBox(child: RefractionDeviceFrame(style: own)),
            ),
          ),
        );

    testWidgets('its own style wins over the theme, and that over the device', (
      tester,
    ) async {
      await tester.pumpWidget(themed(withStyle: false));
      expect(frameOf(tester).color, Colors.black);
      expect(frameOf(tester).borderRadius, BorderRadius.circular(44));

      await tester.pumpWidget(themed());
      expect(frameOf(tester).color, const Color(0xFF123456));
      expect(frameOf(tester).borderRadius, BorderRadius.circular(30));

      await tester.pumpWidget(
        themed(own: const RefractionDeviceFrameStyle(radius: 50)),
      );
      expect(frameOf(tester).color, const Color(0xFF123456));
      expect(frameOf(tester).borderRadius, BorderRadius.circular(50));
      expect(
        tester.widget<ClipRRect>(find.byType(ClipRRect)).borderRadius,
        BorderRadius.circular(44),
      );
    });

    testWidgets('the body and the notch are one colour', (tester) async {
      await tester.pumpWidget(
        themed(own: const RefractionDeviceFrameStyle(borderColor: Colors.teal)),
      );
      final notch = tester.widget<Container>(
        find.byWidgetPredicate(
          (w) => w is Container && w.constraints?.maxHeight == 30,
        ),
      );
      expect((notch.decoration! as BoxDecoration).color, Colors.teal);
      expect((frameOf(tester).border! as Border).top.color, Colors.teal);
    });
  });

  testWidgets('one device can look different', (tester) async {
    BoxDecoration of(int index) =>
        tester
                .widgetList<Container>(getFrameContainer())
                .toList()[index]
                .decoration!
            as BoxDecoration;
    const look = RefractionDeviceFrameStyle(
      radius: 30,
      devices: {
        RefractionDeviceType.ipad: RefractionDeviceFrameStyle(
          radius: 10,
          borderWidth: 20,
        ),
      },
    );
    await tester.pumpWidget(
      buildTestApp(
        const Column(
          children: [
            RefractionDeviceFrame(style: look),
            RefractionDeviceFrame(
              device: RefractionDeviceType.ipad,
              style: look,
            ),
          ],
        ),
      ),
    );
    expect(of(0).borderRadius, BorderRadius.circular(30));
    expect(of(0).border!.top.width, 6);
    expect(of(1).borderRadius, BorderRadius.circular(10));
    expect(of(1).border!.top.width, 20);
  });

  testWidgets('a scale draws all of it smaller, but for the line around it', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionDeviceFrame(
          style: RefractionDeviceFrameStyle(scale: 0.5),
          child: SizedBox.expand(key: ValueKey('screen')),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(RefractionDeviceFrame)),
      const Size(187.5, 406),
    );
    final screen = find.byKey(const ValueKey('screen'));
    expect(tester.getSize(screen), const Size(363, 800));
    expect(tester.getRect(screen).width, closeTo(181.5, 0.01));
    final edge =
        tester
                .widget<Container>(getFrameContainer().first)
                .foregroundDecoration!
            as BoxDecoration;
    expect(edge.border!.top.width, 2);
  });

  testWidgets('is one picture to a screen reader, with a label of its own', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionDeviceFrame(
          semanticLabel: 'The list of today',
          child: Text('Swimming at ten'),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(RefractionDeviceFrame)),
      matchesSemantics(label: 'The list of today', isImage: true),
    );
  });

  testWidgets('text and icons on the screen have the colour of the screen', (
    tester,
  ) async {
    Color of(String text) =>
        DefaultTextStyle.of(tester.element(find.text(text))).style.color!;
    await tester.pumpWidget(
      buildTestApp(const RefractionDeviceFrame(child: Text('Today'))),
    );
    expect(of('Today'), RefractionThemeData.light().colors.foreground);
    await tester.pumpWidget(
      buildTestApp(
        const RefractionDeviceFrame(
          style: RefractionDeviceFrameStyle(foreground: Color(0xFF123456)),
          child: Text('Today'),
        ),
      ),
    );
    expect(of('Today'), const Color(0xFF123456));
  });

  expectReadableInEveryTheme(
    'every device frame',
    () => Wrap(
      children: [
        for (final device in RefractionDeviceType.values)
          for (final orientation in RefractionDeviceOrientation.values)
            SizedBox(
              width: 300,
              height: 300,
              child: FittedBox(
                child: RefractionDeviceFrame(
                  device: device,
                  orientation: orientation,
                  child: const Center(child: Text('On the screen')),
                ),
              ),
            ),
      ],
    ),
  );

  group('as a browser draws it', () {
    Widget host(Widget child) => MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: child),
      ),
    );

    testWidgets('stays as large as a real one where there is less room', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 300, child: RefractionDeviceFrame()),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester
            .getSize(
              find
                  .descendant(
                    of: find.byType(RefractionDeviceFrame),
                    matching: find.byType(Container),
                  )
                  .first,
            )
            .width,
        375,
      );
    });

    testWidgets('a scaled body is drawn on whole device pixels', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        host(
          const Center(
            child: RefractionDeviceFrame(
              style: RefractionDeviceFrameStyle(scale: 0.4),
              child: SizedBox.expand(key: Key('screen')),
            ),
          ),
        ),
      );
      // 6 at 0.4 is 2.4, which two pixels to the point make 2.
      expect(
        tester.getRect(find.byKey(const Key('screen'))).width,
        moreOrLessEquals(150 - 2 * 2, epsilon: 0.01),
      );
    });
  });
}
