import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/button_look.dart';
import 'package:refraction_ui/src/internal/label_tooltip.dart';

import 'theme_sweep.dart';

import 'line_icon_find.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets(
    'RefractionCallControls renders buttons with appropriate semantics and callbacks',
    (WidgetTester tester) async {
      bool micTapped = false;
      bool leaveTapped = false;

      await tester.pumpWidget(
        buildTestApp(
          RefractionCallControls(
            children: [
              RefractionCallControlButton(
                label: 'Mute Microphone',
                icon: const Icon(Icons.mic),
                tone: RefractionCallControlTone.active,
                pressed: true,
                onPressed: () {
                  micTapped = true;
                },
              ),
              RefractionCallControlButton(
                label: 'Leave Call',
                icon: const Icon(Icons.call_end),
                tone: RefractionCallControlTone.destructive,
                onPressed: () {
                  leaveTapped = true;
                },
              ),
            ],
          ),
        ),
      );

      // Verify icons are present
      expect(find.byIcon(Icons.mic), findsOneWidget);
      expect(find.byIcon(Icons.call_end), findsOneWidget);

      // Tap Mic button
      await tester.tap(find.byIcon(Icons.mic));
      expect(micTapped, isTrue);

      // Tap Leave button
      await tester.tap(find.byIcon(Icons.call_end));
      expect(leaveTapped, isTrue);
    },
  );

  BoxDecoration boxOf(WidgetTester tester, Finder of) =>
      tester
              .widget<Container>(
                find.descendant(of: of, matching: find.byType(Container)).first,
              )
              .decoration!
          as BoxDecoration;

  expectReadableInEveryTheme(
    'every call control',
    () => Column(
      children: [
        for (final size in RefractionCallControlsSize.values)
          RefractionCallControls(
            size: size,
            children: [
              for (final tone in RefractionCallControlTone.values) ...[
                RefractionCallControlButton(
                  size: size,
                  tone: tone,
                  label: tone.name,
                  icon: const Icon(Icons.mic),
                  onPressed: () {},
                ),
                RefractionCallControlButton(
                  size: size,
                  tone: tone,
                  label: tone.name,
                  onPressed: () {},
                ),
              ],
            ],
          ),
      ],
    ),
  );

  testWidgets('is one button with its label and state, for the keyboard too', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var presses = 0;
    await tester.pumpWidget(
      buildTestApp(
        RefractionCallControlButton(
          label: 'Mute',
          icon: const Icon(Icons.mic),
          pressed: true,
          onPressed: () => presses++,
        ),
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Mute')),
      isSemantics(
        isButton: true,
        hasToggledState: true,
        isToggled: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        label: 'Mute',
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(presses, 2);
    handle.dispose();
  });

  testWidgets('shows its label without an icon', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        RefractionCallControlButton(label: 'Leave', onPressed: () {}),
      ),
    );
    expect(find.text('Leave'), findsOneWidget);
  });

  testWidgets('wraps where the buttons do not fit', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        SizedBox(
          width: 180,
          child: RefractionCallControls(
            children: [
              for (var i = 0; i < 6; i++)
                RefractionCallControlButton(
                  label: 'Control $i',
                  icon: const Icon(Icons.mic),
                  onPressed: null,
                ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(RefractionCallControls)).height, 122);
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    final light = RefractionThemeData.minimalLight();
    final themed = light.copyWith(
      componentStyles: [
        RefractionCallControlsStyle(
          background: light.colors.secondary,
          borderRadius: BorderRadius.zero,
        ),
        RefractionCallControlButtonStyle(
          size: 50,
          borderRadius: BorderRadius.zero,
          tones: {
            RefractionCallControlTone.active: RefractionCallControlButtonStyle(
              background: light.colors.success,
            ),
          },
        ),
      ],
    );
    Future<void> pump(
      RefractionThemeData data, {
      RefractionCallControlsStyle? bar,
      RefractionCallControlButtonStyle? button,
    }) => tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: RefractionTheme(
            data: data,
            child: Center(
              child: RefractionCallControls(
                style: bar,
                children: [
                  RefractionCallControlButton(
                    label: 'Mute',
                    tone: RefractionCallControlTone.active,
                    icon: const Icon(Icons.mic),
                    style: button,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final bar = find.byType(RefractionCallControls);
    final button = find.byType(RefractionCallControlButton);

    await pump(light);
    expect(boxOf(tester, bar).color, light.colors.card);
    expect(boxOf(tester, button).color, light.colors.primary);
    expect(tester.getSize(button), const Size(44, 44));

    await pump(themed);
    await tester.pumpAndSettle();
    expect(boxOf(tester, bar).color, light.colors.secondary);
    expect(boxOf(tester, button).color, light.colors.success);
    expect(tester.getSize(button), const Size(50, 50));

    await pump(
      themed,
      bar: RefractionCallControlsStyle(background: light.colors.muted),
      button: RefractionCallControlButtonStyle(
        background: light.colors.info,
        size: 60,
      ),
    );
    await tester.pumpAndSettle();
    expect(boxOf(tester, bar).color, light.colors.muted);
    expect(boxOf(tester, bar).borderRadius, BorderRadius.zero);
    expect(boxOf(tester, button).color, light.colors.info);
    expect(boxOf(tester, button).borderRadius, BorderRadius.zero);
    expect(tester.getSize(button), const Size(60, 60));
  });

  group('dock', () {
    /// A dock at the bottom of a window, [width] wide.
    Widget dockOf(
      RefractionCallControls dock, {
      double width = 760,
      TextDirection direction = TextDirection.ltr,
    }) => buildTestApp(
      Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(width: width, child: dock),
        ),
      ),
    );

    RefractionCallControlsToggle toggle({
      bool active = false,
      bool pending = false,
      int? count,
      VoidCallback? onToggle,
    }) => RefractionCallControlsToggle(
      active: active,
      pending: pending,
      count: count,
      onToggle: onToggle ?? () {},
    );

    RefractionCallControlsMediaToggle media({
      bool active = true,
      Widget? menu,
      VoidCallback? onToggle,
    }) => RefractionCallControlsMediaToggle(
      active: active,
      menu: menu,
      onToggle: onToggle ?? () {},
    );

    RefractionCallControls full({
      RefractionCallControlsSize size = RefractionCallControlsSize.md,
      RefractionCallControlsStyle? style,
    }) => RefractionCallControls(
      size: size,
      style: style,
      mic: media(),
      camera: media(active: false),
      screenShare: toggle(active: true),
      hand: toggle(count: 2),
      reactions: RefractionCallControlsReactions(
        expanded: false,
        onOpen: (_) {},
      ),
      captions: toggle(active: true),
      pip: toggle(),
      record: toggle(active: true),
      chat: toggle(count: 3),
      people: toggle(active: true, count: 120),
      onLeave: () {},
    );

    /// The box that is drawn around the icon: a button, or a row.
    Finder boxAround(Object icon) => find
        .ancestor(of: findIcon(icon), matching: find.byType(Container))
        .first;
    Color? fillOf(WidgetTester tester, Object icon) =>
        (tester.widget<Container>(boxAround(icon)).decoration! as BoxDecoration)
            .color;
    final barBox = find
        .descendant(
          of: find.byType(RefractionCallControls),
          matching: find.byType(Container),
        )
        .first;

    /// The name of the button that has the focus, or the text of its row.
    String? focused() {
      final at = FocusManager.instance.primaryFocus!.context! as Element;
      if (at.findAncestorWidgetOfExactType<LabelTooltip>()
          case final tooltip?) {
        return tooltip.label;
      }
      final texts = find
          .descendant(
            of: find.byElementPredicate((element) => identical(element, at)),
            matching: find.byType(Text),
          )
          .evaluate();
      return texts.isEmpty ? null : (texts.first.widget as Text).data;
    }

    Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    Future<void> openMore(WidgetTester tester) async {
      await tester.tap(findLineIcon(RefractionIcons.moreSmall));
      await tester.pumpAndSettle();
    }

    for (final width in [860.0, 380.0]) {
      expectReadableInEveryTheme(
        'a dock $width wide',
        () => SizedBox(
          width: width,
          child: Column(
            children: [
              for (final size in RefractionCallControlsSize.values)
                full(size: size),
            ],
          ),
        ),
      );
    }

    testWidgets('draws what it is given, in named groups', (tester) async {
      final handle = tester.ensureSemantics();
      final colors = RefractionThemeData.minimalLight().colors;
      await tester.pumpWidget(dockOf(full()));

      for (final name in [
        'Call controls',
        'Audio and video',
        'Call actions',
        'Panels',
        'Microphone',
        'Camera',
        'Share screen',
        'Raise hand (2)',
        'Reactions',
        'Captions',
        'Picture in picture',
        'Record',
        'Chat (3)',
        'Participants (120)',
        'Leave call',
      ]) {
        expect(find.bySemanticsLabel(name), findsOneWidget, reason: name);
      }
      expect(find.bySemanticsLabel('More controls'), findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Camera')),
        isSemantics(isButton: true, hasToggledState: true, isToggled: false),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Reactions')),
        isSemantics(hasExpandedState: true, isExpanded: false),
      );

      // On is neutral for a microphone, lit for an action, red for a recording.
      expect(fillOf(tester, RefractionIcons.mic), colors.muted);
      expect(fillOf(tester, RefractionIcons.cameraOff), colors.destructive);
      expect(fillOf(tester, RefractionIcons.screenShare), colors.primary);
      expect(fillOf(tester, RefractionIcons.hand), colors.muted);
      expect(fillOf(tester, RefractionIcons.record), colors.destructive);
      expect(fillOf(tester, RefractionIcons.leave), colors.destructive);
      expect(
        tester.getSize(boxAround(RefractionIcons.mic)),
        const Size(44, 44),
      );
      expect(
        tester.getSize(boxAround(RefractionIcons.leave)),
        const Size(64, 44),
      );

      expect(find.text('3'), findsOneWidget);
      expect(find.text('99+'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('leaves out what it is not given', (tester) async {
      await tester.pumpWidget(
        dockOf(RefractionCallControls(chat: toggle(count: 0))),
      );
      expect(find.byType(RefractionIcon), findsOneWidget);
      expect(findLineIcon(RefractionIcons.chat), findsOneWidget);
      expect(find.byType(Text), findsNothing);
      expect(find.bySemanticsLabel('Chat'), findsOneWidget);
      expect(find.bySemanticsLabel('Audio and video'), findsNothing);
      expect(find.bySemanticsLabel('Call actions'), findsNothing);
    });

    testWidgets('is smaller in the small size', (tester) async {
      await tester.pumpWidget(
        dockOf(full(size: RefractionCallControlsSize.sm)),
      );
      expect(
        tester.getSize(boxAround(RefractionIcons.mic)),
        const Size(36, 36),
      );
      expect(
        tester.getSize(boxAround(RefractionIcons.leave)),
        const Size(56, 36),
      );
    });

    testWidgets('puts a count over the end of its button', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(dockOf(full(), direction: direction));
        final button = tester.getRect(boxAround(RefractionIcons.chat));
        final short = tester.getRect(
          find
              .ancestor(of: find.text('3'), matching: find.byType(Container))
              .first,
        );
        final wide = tester.getRect(
          find
              .ancestor(of: find.text('99+'), matching: find.byType(Container))
              .first,
        );
        final people = tester.getRect(boxAround(RefractionIcons.people));
        expect(short.height, 18);
        expect(short.top, button.top - 6);
        final ltr = direction == TextDirection.ltr;
        expect(
          ltr ? short.center.dx - button.right : button.left - short.center.dx,
          closeTo(-5, 0.01),
        );
        expect(wide.width, greaterThan(18));
        expect(
          ltr ? wide.center.dx - people.right : people.left - wide.center.dx,
          closeTo(-5, 0.01),
        );
      }
    });

    testWidgets('calls what belongs to each control', (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(
        dockOf(
          RefractionCallControls(
            mic: media(onToggle: () => calls.add('mic')),
            chat: toggle(onToggle: () => calls.add('chat')),
            people: toggle(pending: true, onToggle: () => calls.add('people')),
            onLeave: () => calls.add('leave'),
            children: [
              RefractionCallControlButton(
                label: 'Layout',
                icon: const Icon(Icons.grid_view),
                onPressed: () => calls.add('layout'),
              ),
            ],
          ),
        ),
      );
      for (final icon in [
        RefractionIcons.mic,
        RefractionIcons.chat,
        RefractionIcons.people,
        Icons.grid_view,
        RefractionIcons.leave,
      ]) {
        await tester.tap(findIcon(icon));
      }
      // What waits for its change takes no press.
      expect(calls, ['mic', 'chat', 'layout', 'leave']);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Participants')),
        isSemantics(isButton: true, isEnabled: false, isFocusable: true),
      );
    });

    testWidgets('gives the reactions the button to open at', (tester) async {
      BuildContext? anchor;
      Widget dock(double width) => dockOf(
        width: width,
        RefractionCallControls(
          mic: media(),
          reactions: RefractionCallControlsReactions(
            onOpen: (context) => anchor = context,
          ),
        ),
      );
      Rect rectOf(BuildContext context) {
        final box = context.findRenderObject()! as RenderBox;
        return box.localToGlobal(Offset.zero) & box.size;
      }

      await tester.pumpWidget(dock(700));
      await tester.tap(findLineIcon(RefractionIcons.reactions));
      expect(
        rectOf(anchor!),
        tester.getRect(boxAround(RefractionIcons.reactions)),
      );

      await tester.pumpWidget(dock(300));
      await openMore(tester);
      await tester.tap(find.text('Reactions'));
      await tester.pumpAndSettle();
      expect(find.text('Reactions'), findsNothing);
      expect(
        rectOf(anchor!),
        tester.getRect(boxAround(RefractionIcons.moreSmall)),
      );
    });

    testWidgets('More controls opens at once for less motion', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(dockOf(full(), width: 599));
      await tester.tap(findLineIcon(RefractionIcons.moreSmall));
      await tester.pump();
      await tester.pump();
      final fade = tester.widget<Opacity>(
        find
            .ancestor(
              of: find.byType(SingleChildScrollView),
              matching: find.byType(Opacity),
            )
            .first,
      );
      expect(fade.opacity, 1);
    });

    testWidgets(
      'moves actions and panels into More controls where it is short',
      (tester) async {
        await tester.pumpWidget(dockOf(full(), width: 600));
        expect(findLineIcon(RefractionIcons.moreSmall), findsNothing);

        await tester.pumpWidget(dockOf(full(), width: 599));
        expect(findLineIcon(RefractionIcons.mic), findsOneWidget);
        expect(findLineIcon(RefractionIcons.leave), findsOneWidget);
        expect(findLineIcon(RefractionIcons.screenShare), findsNothing);
        expect(findLineIcon(RefractionIcons.chat), findsNothing);
        // A dot says that one of them has a count.
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.constraints == BoxConstraints.tight(const Size(10, 10)),
          ),
          findsOneWidget,
        );

        await openMore(tester);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Chat (3)')),
          isSemantics(isButton: true, hasToggledState: true, isToggled: false),
        );
        expect(find.text('99+'), findsOneWidget);
        // Sharing, captions, recording and people are on.
        expect(findLineIcon(RefractionIcons.check), findsNWidgets(4));

        final bar = tester.getRect(barBox);
        final panel = tester.getRect(
          find
              .ancestor(
                of: find.byType(SingleChildScrollView),
                matching: find.byType(Container),
              )
              .first,
        );
        expect(panel.width, 224);
        expect(panel.bottom, closeTo(bar.top - 8, 0.01));
        expect(panel.right, closeTo(bar.right, 0.01));

        // Once there is room again they are back in the bar.
        await tester.pumpWidget(dockOf(full(), width: 700));
        await tester.pumpAndSettle();
        expect(find.text('Chat'), findsNothing);
        expect(findLineIcon(RefractionIcons.chat), findsOneWidget);
      },
    );

    testWidgets('runs a row, closes and gives the focus back', (tester) async {
      var toggles = 0;
      await tester.pumpWidget(
        dockOf(
          width: 400,
          RefractionCallControls(
            mic: media(),
            chat: toggle(onToggle: () => toggles++),
            people: toggle(pending: true, onToggle: () => toggles += 10),
          ),
        ),
      );
      await openMore(tester);
      expect(
        tester.getSemantics(find.bySemanticsLabel('More controls').first),
        isSemantics(hasExpandedState: true, isExpanded: true),
      );
      await tester.tap(find.text('Participants'));
      await tester.pumpAndSettle();
      expect(toggles, 0);
      expect(find.text('Participants'), findsOneWidget);

      await tester.tap(find.text('Chat'));
      await tester.pumpAndSettle();
      expect(toggles, 1);
      expect(find.text('Chat'), findsNothing);
      expect(focused(), 'More controls');
    });

    testWidgets('the keyboard moves in More controls and closes it', (
      tester,
    ) async {
      await tester.pumpWidget(
        dockOf(
          width: 400,
          RefractionCallControls(
            hand: toggle(),
            chat: toggle(),
            people: toggle(pending: true),
            onLeave: () {},
          ),
        ),
      );
      await press(tester, LogicalKeyboardKey.tab);
      expect(focused(), 'More controls');
      await press(tester, LogicalKeyboardKey.enter);
      expect(focused(), 'Raise hand');
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(focused(), 'Chat');
      await press(tester, LogicalKeyboardKey.end);
      expect(focused(), 'Participants');
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(focused(), 'Raise hand');
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(focused(), 'Participants');
      await press(tester, LogicalKeyboardKey.home);
      expect(focused(), 'Raise hand');

      await press(tester, LogicalKeyboardKey.escape);
      expect(find.text('Raise hand'), findsNothing);
      expect(focused(), 'More controls');

      // The Tab key goes through the rows and on to what is after them, which
      // closes them.
      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.end);
      await press(tester, LogicalKeyboardKey.tab);
      expect(focused(), 'Leave call');
      expect(find.text('Raise hand'), findsNothing);
    });

    testWidgets('rings More controls for the keyboard, not after a press', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.pumpWidget(
        dockOf(width: 400, RefractionCallControls(chat: toggle())),
      );
      Color? ring() => tester
          .widget<ButtonBox>(
            find.ancestor(
              of: findLineIcon(RefractionIcons.moreSmall),
              matching: find.byType(ButtonBox),
            ),
          )
          .focusRing;

      await openMore(tester);
      await tester.tap(find.text('Chat'));
      await tester.pumpAndSettle();
      expect(focused(), 'More controls');
      expect(ring(), isNull);

      await press(tester, LogicalKeyboardKey.enter);
      expect(focused(), 'Chat');
      await press(tester, LogicalKeyboardKey.escape);
      expect(ring(), isNotNull);
    });

    testWidgets('a press beside More controls closes it', (tester) async {
      await tester.pumpWidget(
        dockOf(
          width: 400,
          RefractionCallControls(chat: toggle(), onLeave: () {}),
        ),
      );
      await openMore(tester);
      expect(find.text('Chat'), findsOneWidget);
      await openMore(tester);
      expect(find.text('Chat'), findsNothing);
      expect(focused(), 'More controls');
      await openMore(tester);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('Chat'), findsNothing);
    });

    testWidgets('the arrows move between its buttons, and wrap', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        final ltr = direction == TextDirection.ltr;
        final forth = ltr
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowLeft;
        final back = ltr
            ? LogicalKeyboardKey.arrowLeft
            : LogicalKeyboardKey.arrowRight;
        await tester.pumpWidget(
          KeyedSubtree(
            key: ValueKey(direction),
            child: dockOf(
              direction: direction,
              RefractionCallControls(
                mic: media(),
                camera: media(),
                people: toggle(pending: true),
                onLeave: () {},
                children: const [
                  RefractionCallControlButton(
                    label: 'Layout',
                    icon: Icon(Icons.grid_view),
                    onPressed: null,
                  ),
                ],
              ),
            ),
          ),
        );
        await press(tester, LogicalKeyboardKey.tab);
        expect(focused(), 'Microphone');
        final order = <String?>[];
        for (var i = 0; i < 4; i++) {
          await press(tester, forth);
          order.add(focused());
        }
        // What is disabled is passed over, what waits is not.
        expect(order, ['Camera', 'Participants', 'Leave call', 'Microphone']);
        await press(tester, back);
        expect(focused(), 'Leave call');
        await press(tester, LogicalKeyboardKey.home);
        expect(focused(), 'Microphone');
        await press(tester, LogicalKeyboardKey.end);
        expect(focused(), 'Leave call');
      }
    });

    testWidgets('leaves the arrows to a field for text', (tester) async {
      final text = TextEditingController(text: 'abc');
      final node = FocusNode();
      addTearDown(text.dispose);
      addTearDown(node.dispose);
      await tester.pumpWidget(
        dockOf(
          RefractionCallControls(
            mic: media(),
            onLeave: () {},
            children: [
              SizedBox(
                width: 80,
                child: TextField(controller: text, focusNode: node),
              ),
            ],
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      text.selection = const TextSelection.collapsed(offset: 3);
      await press(tester, LogicalKeyboardKey.home);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(node.hasPrimaryFocus, isTrue);
    });

    testWidgets('joins a device menu to its control', (tester) async {
      var toggles = 0;
      final chosen = <String>[];
      await tester.pumpWidget(
        dockOf(
          RefractionCallControls(
            mic: media(
              active: false,
              onToggle: () => toggles++,
              menu: RefractionDropdownMenu(
                align: RefractionPlacementAlign.end,
                triggerBuilder: (context, toggle) =>
                    RefractionCallControlMenuTrigger(
                      label: 'Microphone options',
                      onPressed: toggle,
                    ),
                items: [
                  RefractionDropdownItem(
                    label: 'USB headset',
                    onSelected: () => chosen.add('usb'),
                  ),
                ],
              ),
            ),
            onLeave: () {},
          ),
        ),
      );
      final colors = RefractionThemeData.minimalLight().colors;
      final button = tester.getRect(boxAround(RefractionIcons.micOff));
      expect(
        tester.getSize(
          find.descendant(
            of: findLineIcon(RefractionIcons.chevronUp),
            matching: find.byType(CustomPaint),
          ),
        ),
        const Size.square(14),
      );
      final menu = tester.getRect(boxAround(RefractionIcons.chevronUp));
      expect(menu.left, closeTo(button.right, 0.01));
      expect(menu.height, 44);
      // One pill has the colour of both.
      final pill = tester.widget<AnimatedContainer>(
        find
            .ancestor(
              of: findLineIcon(RefractionIcons.chevronUp),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      expect((pill.decoration! as BoxDecoration).color, colors.destructive);
      expect(fillOf(tester, RefractionIcons.micOff)!.a, 0);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Microphone options')),
        isSemantics(isButton: true, hasExpandedState: true, isExpanded: false),
      );

      await tester.tap(findLineIcon(RefractionIcons.chevronUp));
      await tester.pumpAndSettle();
      expect(toggles, 0);
      expect(fillOf(tester, RefractionIcons.chevronUp)!.a, closeTo(0.15, 0.01));
      await tester.tap(find.text('USB headset'));
      await tester.pumpAndSettle();
      expect(chosen, ['usb']);

      await tester.tap(findLineIcon(RefractionIcons.micOff));
      expect(toggles, 1);
    });

    testWidgets('takes its words and its icons from the page', (tester) async {
      await tester.pumpWidget(
        dockOf(
          width: 400,
          RefractionCallControls(
            mic: media(),
            chat: toggle(count: 2),
            labels: RefractionCallControlsLabels(
              toolbar: 'Anrufsteuerung',
              mic: 'Mikrofon',
              chat: 'Nachrichten',
              more: 'Mehr',
              withCount: (label, count) => '$label, $count neu',
            ),
            icons: const RefractionCallControlsIcons(
              mic: Icon(Icons.star),
              more: Icon(Icons.menu),
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Anrufsteuerung'), findsOneWidget);
      expect(find.bySemanticsLabel('Mikrofon'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      expect(find.text('Nachrichten'), findsOneWidget);
      expect(find.bySemanticsLabel('Nachrichten, 2 neu'), findsOneWidget);

      await tester.pumpWidget(
        buildTestApp(
          const RefractionCallControls(
            labels: RefractionCallControlsLabels(toolbar: 'Anrufsteuerung'),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Anrufsteuerung'), findsOneWidget);
    });

    testWidgets('a style of its own beats the theme style, for its parts too', (
      tester,
    ) async {
      final light = RefractionThemeData.minimalLight();
      final colors = light.colors;
      Future<void> pump({RefractionCallControlsStyle? style}) =>
          tester.pumpWidget(
            MaterialApp(
              home: RefractionTheme(
                data: light.copyWith(
                  componentStyles: [
                    RefractionCallControlsStyle(
                      badgeBackground: colors.success,
                      badgeSize: 20,
                      leaveWidth: 90,
                      button: RefractionCallControlButtonStyle(
                        foreground: colors.info,
                      ),
                    ),
                    RefractionCallControlButtonStyle(
                      foreground: colors.primary,
                      size: 50,
                    ),
                  ],
                ),
                child: Scaffold(
                  body: RefractionCallControls(
                    style: style,
                    chat: toggle(count: 5),
                    onLeave: () {},
                  ),
                ),
              ),
            ),
          );
      BoxDecoration badge() =>
          tester
                  .widget<Container>(
                    find
                        .ancestor(
                          of: find.text('5'),
                          matching: find.byType(Container),
                        )
                        .first,
                  )
                  .decoration!
              as BoxDecoration;
      Color? iconColor() => IconTheme.of(
        tester.element(findLineIcon(RefractionIcons.chat)),
      ).color;

      await pump();
      expect(badge().color, colors.success);
      expect(iconColor(), colors.info);
      expect(
        tester.getSize(boxAround(RefractionIcons.leave)),
        const Size(90, 50),
      );

      await pump(
        style: RefractionCallControlsStyle(
          badgeBackground: colors.warning,
          sizes: const {
            RefractionCallControlsSize.md: RefractionCallControlsStyle(
              leaveWidth: 70,
              button: RefractionCallControlButtonStyle(size: 40),
            ),
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(badge().color, colors.warning);
      expect(iconColor(), colors.info);
      expect(
        tester.getSize(boxAround(RefractionIcons.leave)),
        const Size(70, 40),
      );
    });
  });

  testWidgets('a button that waits shows that it takes no press', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionCallControls(
          children: [
            RefractionCallControlButton(
              label: 'Record this call',
              onPressed: null,
            ),
          ],
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('Record this call')).softWrap,
      isFalse,
    );
  });
}
