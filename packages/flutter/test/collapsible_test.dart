import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  group('RefractionCollapsible Rendering', () {
    testWidgets('Renders trigger and content', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionCollapsible(
            child: Column(
              children: [
                RefractionCollapsibleTrigger(child: Text('Trigger 1')),
                RefractionCollapsibleContent(child: Text('Content 1')),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Trigger 1'), findsOneWidget);
      expect(find.text('Content 1'), findsOneWidget);
    });

    testWidgets('SizeTransition initially 0 when closed', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionCollapsible(
            child: Column(
              children: [
                RefractionCollapsibleTrigger(child: Text('Trigger')),
                RefractionCollapsibleContent(child: Text('Content')),
              ],
            ),
          ),
        ),
      );

      final SizeTransition st = tester.widget(find.byType(SizeTransition));
      expect(st.sizeFactor.value, 0.0);
    });

    testWidgets('SizeTransition initially 1 when defaultOpen=true', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionCollapsible(
            defaultOpen: true,
            child: Column(
              children: [
                RefractionCollapsibleTrigger(child: Text('Trigger')),
                RefractionCollapsibleContent(child: Text('Content')),
              ],
            ),
          ),
        ),
      );

      final SizeTransition st = tester.widget(find.byType(SizeTransition));
      expect(st.sizeFactor.value, 1.0);
    });

    testWidgets('SizeTransition initially 1 when open=true', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionCollapsible(
            open: true,
            child: Column(
              children: [
                RefractionCollapsibleTrigger(child: Text('Trigger')),
                RefractionCollapsibleContent(child: Text('Content')),
              ],
            ),
          ),
        ),
      );

      final SizeTransition st = tester.widget(find.byType(SizeTransition));
      expect(st.sizeFactor.value, 1.0);
    });

    testWidgets('isOpen, the old name of open, still opens it', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionCollapsible(
            // ignore: deprecated_member_use_from_same_package
            isOpen: true,
            child: RefractionCollapsibleContent(child: Text('Content')),
          ),
        ),
      );
      final SizeTransition st = tester.widget(find.byType(SizeTransition));
      expect(st.sizeFactor.value, 1.0);
    });

    testWidgets('State initializes correctly', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          RefractionCollapsible(
            child: Builder(
              builder: (ctx) {
                final state = RefractionCollapsible.of(ctx);
                expect(state.isOpen, false);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
    });
  });

  group('RefractionCollapsible Uncontrolled Toggle', () {
    for (int i = 0; i < 10; i++) {
      testWidgets('Uncontrolled toggle interaction iteration $i', (
        tester,
      ) async {
        await tester.pumpWidget(
          buildTestApp(
            const RefractionCollapsible(
              child: Column(
                children: [
                  RefractionCollapsibleTrigger(child: Text('Trigger')),
                  RefractionCollapsibleContent(child: Text('Content')),
                ],
              ),
            ),
          ),
        );

        expect(
          tester
              .widget<SizeTransition>(find.byType(SizeTransition))
              .sizeFactor
              .value,
          0.0,
        );
        await tester.tap(find.text('Trigger'));
        await tester.pump();

        // Wait for animation to start
        await tester.pump(const Duration(milliseconds: 50));
        expect(
          tester
              .widget<SizeTransition>(find.byType(SizeTransition))
              .sizeFactor
              .value,
          greaterThan(0.0),
        );

        await tester.pumpAndSettle();
        expect(
          tester
              .widget<SizeTransition>(find.byType(SizeTransition))
              .sizeFactor
              .value,
          1.0,
        );

        await tester.tap(find.text('Trigger'));
        await tester.pump();

        await tester.pump(const Duration(milliseconds: 50));
        expect(
          tester
              .widget<SizeTransition>(find.byType(SizeTransition))
              .sizeFactor
              .value,
          lessThan(1.0),
        );

        await tester.pumpAndSettle();
        expect(
          tester
              .widget<SizeTransition>(find.byType(SizeTransition))
              .sizeFactor
              .value,
          0.0,
        );
      });
    }
  });

  group('RefractionCollapsible Controlled', () {
    for (int i = 0; i < 10; i++) {
      testWidgets('Controlled update toggles animation iteration $i', (
        tester,
      ) async {
        Widget buildControlled(bool open) {
          return buildTestApp(
            RefractionCollapsible(
              open: open,
              child: const Column(
                children: [
                  RefractionCollapsibleTrigger(child: Text('Trigger')),
                  RefractionCollapsibleContent(child: Text('Content')),
                ],
              ),
            ),
          );
        }

        await tester.pumpWidget(buildControlled(false));
        expect(
          tester
              .widget<SizeTransition>(find.byType(SizeTransition))
              .sizeFactor
              .value,
          0.0,
        );

        await tester.pumpWidget(buildControlled(true));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          tester
              .widget<SizeTransition>(find.byType(SizeTransition))
              .sizeFactor
              .value,
          greaterThan(0.0),
        );
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<SizeTransition>(find.byType(SizeTransition))
              .sizeFactor
              .value,
          1.0,
        );

        await tester.pumpWidget(buildControlled(false));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          tester
              .widget<SizeTransition>(find.byType(SizeTransition))
              .sizeFactor
              .value,
          lessThan(1.0),
        );
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<SizeTransition>(find.byType(SizeTransition))
              .sizeFactor
              .value,
          0.0,
        );
      });
    }

    testWidgets(
      'Tapping controlled trigger calls callback but does not animate immediately',
      (tester) async {
        bool? callbackValue;
        await tester.pumpWidget(
          buildTestApp(
            RefractionCollapsible(
              open: false,
              onOpenChange: (val) => callbackValue = val,
              child: const Column(
                children: [
                  RefractionCollapsibleTrigger(child: Text('Trigger')),
                  RefractionCollapsibleContent(child: Text('Content')),
                ],
              ),
            ),
          ),
        );

        await tester.tap(find.text('Trigger'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Because we didn't update the open prop, it should stay 0
        expect(
          tester
              .widget<SizeTransition>(find.byType(SizeTransition))
              .sizeFactor
              .value,
          0.0,
        );
        expect(callbackValue, true);
      },
    );
  });

  group('RefractionCollapsible Disabled', () {
    for (int i = 0; i < 10; i++) {
      testWidgets('Disabled state prevents toggle iteration $i', (
        tester,
      ) async {
        bool callbackFired = false;
        await tester.pumpWidget(
          buildTestApp(
            RefractionCollapsible(
              disabled: true,
              onOpenChange: (_) => callbackFired = true,
              child: const Column(
                children: [
                  RefractionCollapsibleTrigger(child: Text('Trigger')),
                  RefractionCollapsibleContent(child: Text('Content')),
                ],
              ),
            ),
          ),
        );

        await tester.tap(find.text('Trigger'));
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<SizeTransition>(find.byType(SizeTransition))
              .sizeFactor
              .value,
          0.0,
        );
        expect(callbackFired, false);
      });
    }

    testWidgets('Disabling while open prevents close', (tester) async {
      bool callbackFired = false;
      await tester.pumpWidget(
        buildTestApp(
          RefractionCollapsible(
            disabled: true,
            defaultOpen: true,
            onOpenChange: (_) => callbackFired = true,
            child: const Column(
              children: [
                RefractionCollapsibleTrigger(child: Text('Trigger')),
                RefractionCollapsibleContent(child: Text('Content')),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Trigger'));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<SizeTransition>(find.byType(SizeTransition))
            .sizeFactor
            .value,
        1.0,
      );
      expect(callbackFired, false);
    });
  });

  group('RefractionCollapsible Callbacks', () {
    for (int i = 0; i < 5; i++) {
      testWidgets('Callback passes correct value when opened iteration $i', (
        tester,
      ) async {
        bool? val;
        await tester.pumpWidget(
          buildTestApp(
            RefractionCollapsible(
              onOpenChange: (v) => val = v,
              child: const Column(
                children: [
                  RefractionCollapsibleTrigger(child: Text('Trigger')),
                  RefractionCollapsibleContent(child: Text('Content')),
                ],
              ),
            ),
          ),
        );

        await tester.tap(find.text('Trigger'));
        expect(val, true);
      });

      testWidgets('Callback passes correct value when closed iteration $i', (
        tester,
      ) async {
        bool? val;
        await tester.pumpWidget(
          buildTestApp(
            RefractionCollapsible(
              defaultOpen: true,
              onOpenChange: (v) => val = v,
              child: const Column(
                children: [
                  RefractionCollapsibleTrigger(child: Text('Trigger')),
                  RefractionCollapsibleContent(child: Text('Content')),
                ],
              ),
            ),
          ),
        );

        await tester.tap(find.text('Trigger'));
        expect(val, false);
      });
    }
  });

  group('Trigger onTap callback', () {
    for (int i = 0; i < 5; i++) {
      testWidgets('onTap fires alongside toggle iteration $i', (tester) async {
        bool onTapFired = false;
        bool? openStateFired;
        await tester.pumpWidget(
          buildTestApp(
            RefractionCollapsible(
              onOpenChange: (v) => openStateFired = v,
              child: Column(
                children: [
                  RefractionCollapsibleTrigger(
                    onTap: () => onTapFired = true,
                    child: const Text('Trigger'),
                  ),
                  const RefractionCollapsibleContent(child: Text('Content')),
                ],
              ),
            ),
          ),
        );

        await tester.tap(find.text('Trigger'));
        expect(onTapFired, true);
        expect(openStateFired, true);
      });
    }
  });

  group('Nested and Error States', () {
    testWidgets('Throws if context missing', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionCollapsibleTrigger(child: Text('Trigger')),
        ),
      );

      final exception = tester.takeException();
      expect(exception, isAssertionError);
    });

    testWidgets('Nested collapsibles operate independently', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionCollapsible(
            key: Key('outer'),
            child: Column(
              children: [
                RefractionCollapsibleTrigger(child: Text('OuterTrigger')),
                RefractionCollapsibleContent(
                  child: RefractionCollapsible(
                    key: Key('inner'),
                    child: Column(
                      children: [
                        RefractionCollapsibleTrigger(
                          child: Text('InnerTrigger'),
                        ),
                        RefractionCollapsibleContent(
                          child: Text('InnerContent'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      final outerSt = tester.widget<SizeTransition>(
        find.byType(SizeTransition).first,
      );
      final innerSt = tester.widget<SizeTransition>(
        find.byType(SizeTransition).last,
      );
      expect(outerSt.sizeFactor.value, 0.0);
      expect(innerSt.sizeFactor.value, 0.0);

      await tester.tap(find.text('OuterTrigger'));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<SizeTransition>(find.byType(SizeTransition).first)
            .sizeFactor
            .value,
        1.0,
      );
      expect(
        tester
            .widget<SizeTransition>(find.byType(SizeTransition).last)
            .sizeFactor
            .value,
        0.0,
      );

      await tester.tap(find.text('InnerTrigger'));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<SizeTransition>(find.byType(SizeTransition).first)
            .sizeFactor
            .value,
        1.0,
      );
      expect(
        tester
            .widget<SizeTransition>(find.byType(SizeTransition).last)
            .sizeFactor
            .value,
        1.0,
      );
    });
  });

  group('RefractionCollapsible for keyboard and screen reader', () {
    Widget details({
      bool open = false,
      bool disabled = false,
      RefractionCollapsibleStyle? style,
    }) => RefractionCollapsible(
      defaultOpen: open,
      disabled: disabled,
      style: style,
      child: Column(
        children: [
          const RefractionCollapsibleTrigger(child: Text('Details')),
          RefractionCollapsibleContent(
            child: TextButton(onPressed: () {}, child: const Text('Inside')),
          ),
        ],
      ),
    );

    testWidgets('Enter opens it, and closed content takes no focus', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestApp(details()));
      final inside = find.byType(TextButton);
      bool focused() => Focus.of(tester.element(find.text('Inside'))).hasFocus;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(inside, findsOneWidget);
      expect(focused(), isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SizeTransition>(find.byType(SizeTransition))
            .sizeFactor
            .value,
        1.0,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(focused(), isTrue);
    });

    testWidgets('an open trigger names the content it controls', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(buildTestApp(details()));
      SemanticsData trigger() =>
          tester.getSemantics(find.text('Details')).getSemanticsData();
      expect(trigger().controlsNodes, isNull);
      await tester.tap(find.text('Details'));
      await tester.pumpAndSettle();
      final id = trigger().controlsNodes!.single;
      expect(find.bySemanticsIdentifier(id), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a screen reader hears whether it is open', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(buildTestApp(details()));
      Matcher trigger({required bool expanded}) => isSemantics(
        label: 'Details',
        isButton: true,
        hasExpandedState: true,
        isExpanded: expanded,
      );
      expect(
        tester.getSemantics(find.text('Details')),
        trigger(expanded: false),
      );
      expect(find.bySemanticsLabel('Inside'), findsNothing);
      await tester.tap(find.text('Details'));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Details')),
        trigger(expanded: true),
      );
      expect(find.bySemanticsLabel('Inside'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a system that asks for less motion gets none', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: RefractionTheme(
              data: RefractionThemeData.minimalLight(),
              child: Scaffold(body: details()),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Details'));
      await tester.pump();
      await tester.pump();
      expect(
        tester
            .widget<SizeTransition>(find.byType(SizeTransition))
            .sizeFactor
            .value,
        1.0,
      );
    });

    testWidgets('its own style wins over the theme, and the theme over the '
        'tokens', (tester) async {
      final light = RefractionThemeData.minimalLight();
      Future<double> look(
        List<RefractionComponentStyle<dynamic>> themed, [
        RefractionCollapsibleStyle? own,
      ]) async {
        await tester.pumpWidget(
          MaterialApp(
            home: RefractionTheme(
              data: light.copyWith(componentStyles: themed),
              child: Scaffold(body: details(disabled: true, style: own)),
            ),
          ),
        );
        return tester
            .widget<Opacity>(
              find.descendant(
                of: find.byType(RefractionCollapsibleTrigger),
                matching: find.byType(Opacity),
              ),
            )
            .opacity;
      }

      expect(await look(const []), light.disabledOpacity);
      const themed = <RefractionComponentStyle<dynamic>>[
        RefractionCollapsibleStyle(disabledOpacity: 0.3),
      ];
      expect(await look(themed), 0.3);
      expect(
        await look(
          themed,
          const RefractionCollapsibleStyle(disabledOpacity: 0.7),
        ),
        0.7,
      );
    });

    testWidgets('a style sets how long it takes to open and the fill under the '
        'pointer', (tester) async {
      const slow = Duration(seconds: 2);
      const fill = Color(0xFF112233);
      Color? filled() =>
          (tester
                      .widget<Container>(
                        find.descendant(
                          of: find.byType(RefractionCollapsibleTrigger),
                          matching: find.byType(Container),
                        ),
                      )
                      .decoration
                  as BoxDecoration?)
              ?.color;
      await tester.pumpWidget(buildTestApp(details()));
      final mouse = await hover(tester, find.text('Details'));
      expect(filled(), isNull);
      await mouse.moveTo(Offset.zero);

      await tester.pumpWidget(
        buildTestApp(
          details(
            style: const RefractionCollapsibleStyle(
              duration: slow,
              hoverBackground: fill,
            ),
          ),
        ),
      );
      await mouse.moveTo(tester.getCenter(find.text('Details')));
      await tester.pump();
      expect(filled(), fill);
      await tester.tap(find.text('Details'));
      await tester.pump();
      await tester.pump(slow ~/ 2);
      expect(
        tester
            .widget<SizeTransition>(find.byType(SizeTransition))
            .sizeFactor
            .value,
        closeTo(const Cubic(0, 0, 0.2, 1).transform(0.5), 0.01),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('a trigger can be disabled on its own, and hears of a press '
        'first', (tester) async {
      final steps = <String>[];
      Widget collapsible({bool? disabled}) => buildTestApp(
        RefractionCollapsible(
          onOpenChange: (open) => steps.add('open $open'),
          child: RefractionCollapsibleTrigger(
            disabled: disabled,
            onTap: () => steps.add('tap'),
            child: const Text('Details'),
          ),
        ),
      );
      await tester.pumpWidget(collapsible(disabled: true));
      await tester.tap(find.text('Details'));
      expect(steps, isEmpty);
      await tester.pumpWidget(collapsible());
      await tester.tap(find.text('Details'));
      expect(steps, ['tap', 'open true']);
    });

    testWidgets('the content fades while it opens', (tester) async {
      await tester.pumpWidget(buildTestApp(details()));
      double opacity() => tester
          .widget<FadeTransition>(
            find.descendant(
              of: find.byType(RefractionCollapsibleContent),
              matching: find.byType(FadeTransition),
            ),
          )
          .opacity
          .value;
      expect(opacity(), 0);
      await tester.tap(find.text('Details'));
      await tester.pumpAndSettle();
      expect(opacity(), 1);
    });

    expectReadableInEveryTheme(
      'an open collapsible',
      () => const RefractionCollapsible(
        defaultOpen: true,
        child: Column(
          children: [
            RefractionCollapsibleTrigger(child: Text('Details')),
            RefractionCollapsibleContent(child: Text('Inside')),
          ],
        ),
      ),
    );
  });
}
