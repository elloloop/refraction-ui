import 'package:flutter/rendering.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

import 'line_icon_find.dart';

void main() {
  Widget buildTestWidget(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: RefractionTheme(data: RefractionThemeData.light(), child: child),
      ),
    );
  }

  group('RefractionPagination Exhaustive Tests', () {
    // Basic rendering tests
    testWidgets(
      'renders simple pagination without ellipsis when totalPages is small',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          buildTestWidget(
            RefractionPagination(totalPages: 5, page: 3, onPageChanged: (_) {}),
          ),
        );

        expect(find.text('1'), findsOneWidget);
        expect(find.text('2'), findsOneWidget);
        expect(find.text('3'), findsOneWidget);
        expect(find.text('4'), findsOneWidget);
        expect(find.text('5'), findsOneWidget);
        expect(find.text('\u2026'), findsNothing);
        expect(find.text('Previous'), findsOneWidget);
        expect(find.text('Next'), findsOneWidget);
      },
    );

    testWidgets('renders ellipsis at end when current page is near start', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          RefractionPagination(totalPages: 10, page: 1, onPageChanged: (_) {}),
        ),
      );

      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('\u2026'), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
    });

    testWidgets('renders ellipsis at start when current page is near end', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          RefractionPagination(totalPages: 10, page: 10, onPageChanged: (_) {}),
        ),
      );

      expect(find.text('1'), findsOneWidget);
      expect(find.text('\u2026'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
    });

    testWidgets('renders two ellipses when current page is in the middle', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          RefractionPagination(totalPages: 20, page: 10, onPageChanged: (_) {}),
        ),
      );

      expect(find.text('1'), findsOneWidget);
      expect(find.text('\u2026'), findsNWidgets(2));
      expect(find.text('9'), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
      expect(find.text('11'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
    });

    testWidgets('respects boundaryCount', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          RefractionPagination(
            totalPages: 20,
            page: 10,
            boundaryCount: 2,
            onPageChanged: (_) {},
          ),
        ),
      );

      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('\u2026'), findsNWidgets(2));
      expect(find.text('19'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
    });

    testWidgets('respects siblingCount', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          RefractionPagination(
            totalPages: 20,
            page: 10,
            siblingCount: 2,
            onPageChanged: (_) {},
          ),
        ),
      );

      expect(find.text('8'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
      expect(find.text('11'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
    });

    // Interaction Tests
    testWidgets('triggers onPageChanged when a page number is tapped', (
      WidgetTester tester,
    ) async {
      int? tappedPage;
      await tester.pumpWidget(
        buildTestWidget(
          RefractionPagination(
            totalPages: 5,
            page: 1,
            onPageChanged: (page) => tappedPage = page,
          ),
        ),
      );

      await tester.tap(find.text('3'));
      expect(tappedPage, 3);
    });

    testWidgets(
      'triggers onPageChanged on Next button tap if not on last page',
      (WidgetTester tester) async {
        int? tappedPage;
        await tester.pumpWidget(
          buildTestWidget(
            RefractionPagination(
              totalPages: 5,
              page: 2,
              onPageChanged: (page) => tappedPage = page,
            ),
          ),
        );

        await tester.tap(find.text('Next'));
        expect(tappedPage, 3);
      },
    );

    testWidgets(
      'does not trigger onPageChanged on Next button tap if on last page',
      (WidgetTester tester) async {
        int? tappedPage;
        await tester.pumpWidget(
          buildTestWidget(
            RefractionPagination(
              totalPages: 5,
              page: 5,
              onPageChanged: (page) => tappedPage = page,
            ),
          ),
        );

        await tester.tap(find.text('Next'));
        expect(tappedPage, isNull);
      },
    );

    testWidgets(
      'triggers onPageChanged on Previous button tap if not on first page',
      (WidgetTester tester) async {
        int? tappedPage;
        await tester.pumpWidget(
          buildTestWidget(
            RefractionPagination(
              totalPages: 5,
              page: 3,
              onPageChanged: (page) => tappedPage = page,
            ),
          ),
        );

        await tester.tap(find.text('Previous'));
        expect(tappedPage, 2);
      },
    );

    testWidgets(
      'does not trigger onPageChanged on Previous button tap if on first page',
      (WidgetTester tester) async {
        int? tappedPage;
        await tester.pumpWidget(
          buildTestWidget(
            RefractionPagination(
              totalPages: 5,
              page: 1,
              onPageChanged: (page) => tappedPage = page,
            ),
          ),
        );

        await tester.tap(find.text('Previous'));
        expect(tappedPage, isNull);
      },
    );

    // Customization Tests
    testWidgets('hides Previous/Next controls when showControls is false', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          RefractionPagination(
            totalPages: 5,
            page: 3,
            showControls: false,
            onPageChanged: (_) {},
          ),
        ),
      );

      expect(find.text('Previous'), findsNothing);
      expect(find.text('Next'), findsNothing);
      expect(findLineIcon(RefractionIcons.chevronLeft), findsNothing);
      expect(findLineIcon(RefractionIcons.chevronRight), findsNothing);
    });

    testWidgets('custom labels for controls', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          RefractionPagination(
            totalPages: 5,
            page: 3,
            previousLabel: 'Back',
            nextLabel: 'Forward',
            onPageChanged: (_) {},
          ),
        ),
      );

      expect(find.text('Back'), findsOneWidget);
      expect(find.text('Forward'), findsOneWidget);
    });

    testWidgets('null labels for controls show only icons', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          RefractionPagination(
            totalPages: 5,
            page: 3,
            previousLabel: null,
            nextLabel: null,
            onPageChanged: (_) {},
          ),
        ),
      );

      expect(find.text('Previous'), findsNothing);
      expect(find.text('Next'), findsNothing);
      expect(findLineIcon(RefractionIcons.chevronLeft), findsOneWidget);
      expect(findLineIcon(RefractionIcons.chevronRight), findsOneWidget);
    });

    testWidgets('active page button uses outline variant', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          RefractionPagination(totalPages: 5, page: 3, onPageChanged: (_) {}),
        ),
      );

      final activeFinder = find.ancestor(
        of: find.text('3'),
        matching: find.byType(RefractionButton),
      );
      final RefractionButton activeButton = tester.widget(activeFinder);
      expect(activeButton.variant, RefractionButtonVariant.outline);

      final inactiveFinder = find.ancestor(
        of: find.text('2'),
        matching: find.byType(RefractionButton),
      );
      final RefractionButton inactiveButton = tester.widget(inactiveFinder);
      expect(inactiveButton.variant, RefractionButtonVariant.outline);
      expect(activeButton.style!.background, isNotNull);
      expect(inactiveButton.style!.background, isNull);
    });

    testWidgets('totalPages = 0 returns SizedBox.shrink()', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          RefractionPagination(totalPages: 0, page: 1, onPageChanged: (_) {}),
        ),
      );

      expect(find.byType(Wrap), findsNothing);
      expect(find.byType(SizedBox), findsWidgets);
    });

    // Loop to generate 36 test cases for exact boundary coverage
    for (int totalPages = 1; totalPages <= 8; totalPages++) {
      for (int current = 1; current <= totalPages; current++) {
        testWidgets(
          'exhaustive render check: total $totalPages, current $current',
          (WidgetTester tester) async {
            await tester.pumpWidget(
              buildTestWidget(
                RefractionPagination(
                  totalPages: totalPages,
                  page: current,
                  onPageChanged: (_) {},
                ),
              ),
            );

            // Base logic mirror to expect items
            final totalVisible =
                1 * 2 + 3 + 1 * 2; // boundary(1)*2 + 3 + sibling(1)*2 = 7
            if (totalPages <= totalVisible) {
              for (int i = 1; i <= totalPages; i++) {
                expect(find.text('$i'), findsOneWidget);
              }
              expect(find.text('\u2026'), findsNothing);
            } else {
              // Because totalPages is max 8 in this loop, it only ever has one ellipsis
              // If totalPages is 8
              expect(find.text('\u2026'), findsOneWidget);
            }
          },
        );
      }
    }

    // Test large jump interactions
    testWidgets('pagination updates gracefully across large steps', (
      WidgetTester tester,
    ) async {
      int currentPage = 1;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return buildTestWidget(
              RefractionPagination(
                totalPages: 100,
                page: currentPage,
                onPageChanged: (p) => setState(() => currentPage = p),
              ),
            );
          },
        ),
      );

      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('100'), findsOneWidget);

      await tester.tap(find.text('3'));
      await tester.pumpAndSettle();

      expect(currentPage, 3);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(currentPage, 4);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
    });
  });

  /// [child] in a theme that has [themed] as its own style.
  Widget styled(Widget child, [RefractionComponentStyle<dynamic>? themed]) =>
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight().copyWith(
            componentStyles: [?themed],
          ),
          child: Scaffold(
            body: Align(alignment: Alignment.topLeft, child: child),
          ),
        ),
      );

  BoxDecoration box(WidgetTester tester, String page) =>
      tester
              .widget<Container>(
                find
                    .ancestor(
                      of: find.text(page),
                      matching: find.byType(Container),
                    )
                    .first,
              )
              .decoration!
          as BoxDecoration;

  expectReadableInEveryTheme(
    'a pagination',
    () => Column(
      spacing: 16,
      children: [
        RefractionPagination(page: 10, totalPages: 1024, onPageChanged: (_) {}),
        RefractionPagination(
          page: 2,
          totalPages: 3,
          previousLabel: null,
          nextLabel: null,
          onPageChanged: (_) {},
        ),
      ],
    ),
  );

  testWidgets('its style goes before the theme, and the theme before tokens', (
    tester,
  ) async {
    const red = Color(0xFFB00020);
    const blue = Color(0xFF0040C0);
    final colors = RefractionColors.minimalLight;
    Widget pages([RefractionPaginationStyle? style]) =>
        RefractionPagination(page: 2, totalPages: 3, style: style);

    await tester.pumpWidget(styled(pages()));
    expect(box(tester, '2').color, colors.primary);
    expect(box(tester, '1').border!.top.color, colors.input);

    const themed = RefractionPaginationStyle(
      buttonStyle: RefractionButtonStyle(borderColor: red, height: 48),
      currentButtonStyle: RefractionButtonStyle(background: red),
    );
    await tester.pumpWidget(styled(pages(), themed));
    await tester.pumpAndSettle();
    expect(box(tester, '2').color, red);
    expect(box(tester, '1').border!.top.color, red);

    await tester.pumpWidget(
      styled(
        pages(
          const RefractionPaginationStyle(
            buttonStyle: RefractionButtonStyle(borderColor: blue),
          ),
        ),
        themed,
      ),
    );
    await tester.pumpAndSettle();
    expect(box(tester, '1').border!.top.color, blue);
    expect(box(tester, '2').color, red);
    expect(
      tester.getSize(find.widgetWithText(RefractionButton, '1')),
      const Size(48, 48),
    );
  });

  testWidgets("it follows the theme's outline button", (tester) async {
    await tester.pumpWidget(
      styled(
        const RefractionPagination(page: 2, totalPages: 3),
        const RefractionButtonStyle(borderRadius: BorderRadius.zero),
      ),
    );
    expect(box(tester, '1').borderRadius, BorderRadius.zero);
    expect(box(tester, '2').borderRadius, BorderRadius.zero);
  });

  testWidgets('a page is square, and wide enough for its number', (
    tester,
  ) async {
    await tester.pumpWidget(
      styled(const RefractionPagination(page: 1, totalPages: 123456)),
    );
    Size size(String page) =>
        tester.getSize(find.widgetWithText(RefractionButton, page));
    expect(size('1'), const Size(36, 36));
    expect(size('2'), const Size(36, 36));
    expect(size('123456').width, greaterThan(36));
    expect(size('123456').height, 36);
  });

  testWidgets('a screen reader hears each page once', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      styled(
        RefractionPagination(
          page: 2,
          totalPages: 3,
          previousLabel: null,
          onPageChanged: (_) {},
        ),
      ),
    );
    expect(find.bySemanticsLabel('Page 2'), findsOneWidget);
    expect(
      tester.getSemantics(find.widgetWithText(RefractionButton, '2')),
      isSemantics(label: 'Page 2', isButton: true, isSelected: true),
    );
    expect(find.bySemanticsLabel('Previous page'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('it keeps the page itself, from the one it starts with', (
    tester,
  ) async {
    final heard = <int>[];
    await tester.pumpWidget(
      styled(
        RefractionPagination(
          initialPage: 2,
          totalPages: 3,
          onPageChanged: heard.add,
        ),
      ),
    );
    final colors = RefractionColors.minimalLight;
    expect(box(tester, '2').color, colors.primary);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(box(tester, '3').color, colors.primary);
    expect(box(tester, '2').color, isNot(colors.primary));

    await tester.tap(find.text('3'));
    await tester.tap(find.text('Next'));
    expect(heard, [3]);
  });

  testWidgets('it stays on the page it is given', (tester) async {
    final heard = <int>[];
    await tester.pumpWidget(
      styled(
        RefractionPagination(page: 2, totalPages: 3, onPageChanged: heard.add),
      ),
    );
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    expect(heard, [3]);
    expect(box(tester, '2').color, RefractionColors.minimalLight.primary);
  });

  testWidgets('it shows the nearest page there is', (tester) async {
    await tester.pumpWidget(
      styled(const RefractionPagination(page: 9, totalPages: 3)),
    );
    expect(box(tester, '3').color, RefractionColors.minimalLight.primary);
  });

  testWidgets('currentPage still says the page', (tester) async {
    // ignore: deprecated_member_use_from_same_package
    const pages = RefractionPagination(currentPage: 2, totalPages: 3);
    expect(pages.page, 2);
    // ignore: deprecated_member_use_from_same_package
    expect(pages.currentPage, 2);
  });

  testWidgets('dots never stand for one page alone', (tester) async {
    Future<int> dots(int page) async {
      await tester.pumpWidget(
        styled(RefractionPagination(page: page, totalPages: 10)),
      );
      return tester.widgetList(find.text('\u2026')).length;
    }

    expect(await dots(4), 1);
    expect(find.text('2'), findsOneWidget);
    expect(await dots(5), 2);
    expect(await dots(7), 1);
    expect(find.text('9'), findsOneWidget);
  });

  testWidgets('it can be switched off as a whole', (tester) async {
    final heard = <int>[];
    await tester.pumpWidget(
      styled(
        RefractionPagination(
          initialPage: 2,
          totalPages: 3,
          enabled: false,
          onPageChanged: heard.add,
        ),
      ),
    );
    for (final text in ['Previous', '1', 'Next']) {
      await tester.tap(find.text(text), warnIfMissed: false);
    }
    expect(heard, isEmpty);
    for (final button in tester.widgetList<RefractionButton>(
      find.byType(RefractionButton),
    )) {
      expect(button.onPressed, isNull);
    }
  });

  testWidgets('it stands where its style says', (tester) async {
    Future<double> left(RefractionPaginationStyle? style) async {
      await tester.pumpWidget(
        styled(
          SizedBox(
            width: 600,
            child: RefractionPagination(
              page: 1,
              totalPages: 2,
              showControls: false,
              style: style,
            ),
          ),
        ),
      );
      return tester.getTopLeft(find.byType(RefractionButton).first).dx;
    }

    expect(await left(null), 0);
    expect(
      await left(
        const RefractionPaginationStyle(alignment: WrapAlignment.center),
      ),
      greaterThan(200),
    );
  });

  testWidgets('it takes controls of the app', (tester) async {
    await tester.pumpWidget(
      styled(
        const RefractionPagination(totalPages: 3, children: [Text('More')]),
      ),
    );
    expect(find.text('More'), findsOneWidget);
    expect(find.text('Previous'), findsNothing);
  });

  testWidgets('a screen reader hears what each control is', (tester) async {
    final semantics = tester.ensureSemantics();
    Future<void> pump({
      String? previous = 'Back',
      String Function(int)? page,
      String label = 'Pagination',
    }) => tester.pumpWidget(
      styled(
        RefractionPagination(
          page: 10,
          totalPages: 20,
          previousLabel: previous,
          pageLabel: page,
          semanticLabel: label,
        ),
      ),
    );

    await tester.pumpWidget(
      styled(const RefractionPagination(page: 10, totalPages: 20)),
    );
    expect(find.bySemanticsLabel('Pagination'), findsOneWidget);
    expect(find.bySemanticsLabel('Previous page'), findsOneWidget);
    expect(find.bySemanticsLabel('Next page'), findsOneWidget);

    // Words of the app are said as they are seen.
    await pump(
      previous: 'Zurück',
      page: (page) => 'Seite $page',
      label: 'Seiten',
    );
    expect(find.bySemanticsLabel('Seiten'), findsOneWidget);
    expect(find.bySemanticsLabel('Zurück'), findsOneWidget);
    expect(find.bySemanticsLabel('Previous page'), findsNothing);
    expect(find.bySemanticsLabel('Seite 11'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('no hand over the current page, a hand over another', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestWidget(const RefractionPagination(totalPages: 3)),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    MouseCursor cursor() =>
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!;
    await mouse.moveTo(tester.getCenter(find.text('1')));
    await tester.pump();
    expect(cursor(), SystemMouseCursors.basic);
    await mouse.moveTo(tester.getCenter(find.text('2')));
    await tester.pump();
    expect(cursor(), SystemMouseCursors.click);
  });

  testWidgets('a label given as the default names the button by it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestWidget(
        const RefractionPagination(totalPages: 3, previousLabel: 'Previous'),
      ),
    );
    expect(find.bySemanticsLabel('Previous'), findsOneWidget);
    expect(find.bySemanticsLabel('Previous page'), findsNothing);
    expect(find.bySemanticsLabel('Next page'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('counts below none are none', (tester) async {
    await tester.pumpWidget(
      buildTestWidget(
        const RefractionPagination(
          totalPages: 10,
          siblingCount: -1,
          boundaryCount: -1,
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      buildTestWidget(const RefractionPagination(totalPages: -3)),
    );
    expect(find.byType(Wrap), findsNothing);
  });

  testWidgets('the focus stays with its page as the pages move', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestWidget(
        const RefractionPagination(totalPages: 24, initialPage: 10),
      ),
    );
    final before = tester.state(
      find.ancestor(
        of: find.text('11'),
        matching: find.byType(RefractionButton),
      ),
    );
    await tester.tap(find.text('11'));
    await tester.pump();
    expect(
      tester.state(
        find.ancestor(
          of: find.text('11'),
          matching: find.byType(RefractionButton),
        ),
      ),
      same(before),
    );
  });
}
