import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

import 'line_icon_find.dart';

/// An image that never comes.
class _Never extends ImageProvider<_Never> {
  @override
  Future<_Never> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_Never key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(Completer<ImageInfo>().future);
}

/// An image that is there at once, or fails to be.
class _Picture extends ImageProvider<_Picture> {
  _Picture(this.picture);
  final ui.Image? picture;

  @override
  Future<_Picture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_Picture key, ImageDecoderCallback decode) {
    return OneFrameImageStreamCompleter(
      picture == null
          ? Future.error(StateError('no picture'))
          : SynchronousFuture(ImageInfo(image: picture!.clone())),
    );
  }
}

Future<ui.Image> _draw(int width, int height) {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawColor(Colors.teal, BlendMode.src);
  return recorder.endRecording().toImage(width, height);
}

void main() {
  late ui.Image wide;
  setUpAll(() async => wide = await _draw(1600, 900));

  final indexes = <int>[];
  var closed = 0;
  setUp(() {
    indexes.clear();
    closed = 0;
    PaintingBinding.instance.imageCache.clear();
  });

  List<RefractionImageViewerImage> pictures([int count = 3]) => [
    for (var i = 0; i < count; i++)
      RefractionImageViewerImage(
        image: _Picture(wide),
        alt: 'Picture ${i + 1}',
        caption: i == 0 ? const Text('The first one') : null,
      ),
  ];

  Widget app(
    Widget home, {
    TextDirection direction = TextDirection.ltr,
    double scale = 1,
    bool still = false,
  }) => MaterialApp(
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(scale),
        disableAnimations: still,
      ),
      child: Directionality(
        textDirection: direction,
        child: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: app!,
        ),
      ),
    ),
    home: Scaffold(body: home),
  );

  Widget viewer({
    List<RefractionImageViewerImage>? images,
    int? index,
    bool loop = false,
    List<Widget> Function(BuildContext, int)? actions,
  }) => RefractionImageViewer(
    images: images ?? pictures(),
    index: index,
    loop: loop,
    actions: actions,
    onIndexChanged: indexes.add,
    onClose: () => closed++,
  );

  final picture = find.byType(AnimatedContainer);
  Matrix4 transform(WidgetTester tester) => tester
      .widget<Transform>(
        find.descendant(of: picture, matching: find.byType(Transform)).first,
      )
      .transform;
  double zoom(WidgetTester tester) => transform(tester).entry(0, 0);
  Offset offset(WidgetTester tester) =>
      Offset(transform(tester).entry(0, 3), transform(tester).entry(1, 3));
  Offset middle(WidgetTester tester) => tester.getCenter(
    find.ancestor(of: picture, matching: find.byType(ClipRect)).first,
  );

  MouseCursor cursor(WidgetTester tester) => tester
      .widget<MouseRegion>(
        find.ancestor(of: picture, matching: find.byType(MouseRegion)).first,
      )
      .cursor;

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  List<String> said(WidgetTester tester) => [
    for (final a in tester.takeAnnouncements()) a.message,
  ];

  Future<void> press(WidgetTester tester, RefractionIconShape icon) async {
    await tester.tap(findLineIcon(icon));
    await tester.pumpAndSettle();
  }

  testWidgets('opens over the page, and Escape gives the focus back', (
    tester,
  ) async {
    final opener = FocusNode();
    addTearDown(opener.dispose);
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            focusNode: opener,
            onPressed: () => RefractionImageViewer.show(
              context,
              images: pictures(),
              initialIndex: 1,
              onIndexChanged: indexes.add,
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    opener.requestFocus();
    await tester.pump();
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.bySemanticsLabel('Picture 2'), findsOneWidget);
    expect(find.text('Image 2 of 3'), findsOneWidget);
    expect(said(tester), ['Image 2 of 3']);
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(indexes, [2]);
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.byType(RefractionImageViewer), findsNothing);
    expect(opener.hasPrimaryFocus, isTrue);

    // And the close button.
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await press(tester, RefractionIcons.close);
    expect(find.byType(RefractionImageViewer), findsNothing);
  });

  testWidgets('keys zoom, pan and fit again, and say the zoom', (tester) async {
    await tester.pumpWidget(app(viewer(images: pictures(1))));
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.equal);
    expect(zoom(tester), 1.5);
    expect(said(tester), ['Zoom 150%']);
    await key(tester, LogicalKeyboardKey.numpadAdd);
    expect(zoom(tester), 2.25);
    await key(tester, LogicalKeyboardKey.arrowLeft);
    expect(offset(tester).dx, 48);
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(offset(tester).dy, 48);
    await key(tester, LogicalKeyboardKey.arrowRight);
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(offset(tester), Offset.zero);
    await key(tester, LogicalKeyboardKey.minus);
    expect(zoom(tester), 1.5);
    await key(tester, LogicalKeyboardKey.digit0);
    expect(zoom(tester), 1);
    await key(tester, LogicalKeyboardKey.arrowUp);
    await key(tester, LogicalKeyboardKey.keyA);
    expect(zoom(tester), 1);
    await key(tester, LogicalKeyboardKey.escape);
    expect(closed, 1);
  });

  testWidgets('keys with a modifier are left alone', (tester) async {
    await tester.pumpWidget(app(viewer()));
    await tester.pumpAndSettle();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await key(tester, LogicalKeyboardKey.equal);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    expect(zoom(tester), 1);
  });

  testWidgets('a field among the actions keeps its keys', (tester) async {
    await tester.pumpWidget(
      app(
        viewer(
          actions: (context, index) => const [
            SizedBox(width: 100, child: TextField()),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ab');
    await key(tester, LogicalKeyboardKey.arrowLeft);
    await key(tester, LogicalKeyboardKey.digit0);
    expect(indexes, isEmpty);
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText))
          .controller
          .selection
          .extentOffset,
      1,
    );

    // A press on the image takes the keys back.
    await tester.tapAt(middle(tester));
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(indexes, [1]);
  });

  testWidgets('goes through the set, fitting each image', (tester) async {
    await tester.pumpWidget(app(viewer()));
    await tester.pumpAndSettle();
    expect(find.text('The first one'), findsOneWidget);
    await press(tester, RefractionIcons.chevronLeft);
    expect(indexes, isEmpty);
    await press(tester, RefractionIcons.zoomIn);
    await press(tester, RefractionIcons.chevronRight);
    expect(find.text('Image 2 of 3'), findsOneWidget);
    expect(zoom(tester), 1);
    expect(find.text('The first one'), findsNothing);
    await press(tester, RefractionIcons.chevronRight);
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(indexes, [1, 2]);
    await key(tester, LogicalKeyboardKey.arrowLeft);
    expect(indexes, [1, 2, 1]);
  });

  testWidgets('a set can loop, and a kept index follows its owner', (
    tester,
  ) async {
    await tester.pumpWidget(app(viewer(index: 0, loop: true)));
    await tester.pumpAndSettle();
    await press(tester, RefractionIcons.chevronLeft);
    expect(indexes, [2]);
    expect(find.text('Image 1 of 3'), findsOneWidget);
    said(tester);
    await tester.pumpWidget(app(viewer(index: 2, loop: true)));
    await tester.pumpAndSettle();
    expect(find.text('Image 3 of 3'), findsOneWidget);
    expect(said(tester), ['Image 3 of 3']);
  });

  testWidgets('right to left, the arrows follow the reading direction', (
    tester,
  ) async {
    await tester.pumpWidget(app(viewer(), direction: TextDirection.rtl));
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.arrowLeft);
    expect(indexes, [1]);
    expect(
      tester.getCenter(findLineIcon(RefractionIcons.chevronLeft)).dx,
      greaterThan(400),
    );
  });

  testWidgets('buttons stop at the limits and the keys go on working', (
    tester,
  ) async {
    await tester.pumpWidget(app(viewer(images: pictures(1))));
    await tester.pumpAndSettle();
    expect(findLineIcon(RefractionIcons.chevronLeft), findsNothing);
    await press(tester, RefractionIcons.zoomIn);
    // Tab to zoom out, and use it until it turns itself off.
    await key(tester, LogicalKeyboardKey.tab);
    await key(tester, LogicalKeyboardKey.tab);
    await key(tester, LogicalKeyboardKey.enter);
    expect(zoom(tester), 1);
    await key(tester, LogicalKeyboardKey.equal);
    expect(zoom(tester), 1.5);
    for (var i = 0; i < 6; i++) {
      await key(tester, LogicalKeyboardKey.equal);
    }
    expect(zoom(tester), 8);
    expect(find.text('800%'), findsOneWidget);
    await press(tester, RefractionIcons.zoomOut);
    expect(zoom(tester), closeTo(8 / 1.5, 0.001));
    await press(tester, RefractionIcons.resetZoom);
    expect(zoom(tester), 1);
  });

  testWidgets('a double tap zooms where it was, and back', (tester) async {
    await tester.pumpWidget(app(viewer()));
    await tester.pumpAndSettle();
    final at = middle(tester) + const Offset(100, 40);
    Future<void> twice() async {
      await tester.tapAt(at);
      await tester.pump(kDoubleTapMinTime);
      await tester.tapAt(at);
      await tester.pumpAndSettle();
    }

    await twice();
    expect(zoom(tester), 2);
    expect(offset(tester).dx, -100);
    await twice();
    expect(zoom(tester), 1);
  });

  testWidgets('drag moves a zoomed image and pinch zooms it', (tester) async {
    await tester.pumpWidget(app(viewer()));
    await tester.pumpAndSettle();
    final drag = await tester.startGesture(middle(tester));
    await drag.moveBy(const Offset(50, 0));
    await drag.moveBy(const Offset(50, 0));
    await tester.pump();
    expect(offset(tester), Offset.zero);
    await drag.up();
    await tester.pumpAndSettle();

    await press(tester, RefractionIcons.zoomIn);
    final again = await tester.startGesture(middle(tester));
    await again.moveBy(const Offset(40, 0));
    await again.moveBy(const Offset(40, 0));
    await tester.pump();
    expect(offset(tester).dx, greaterThan(30));
    expect(cursor(tester), SystemMouseCursors.grabbing);
    await again.moveBy(const Offset(4000, 0));
    await tester.pump();
    // Its left edge stops at the stage's.
    expect(offset(tester).dx, 200);
    await again.up();
    await tester.pumpAndSettle();
    expect(cursor(tester), SystemMouseCursors.grab);

    await press(tester, RefractionIcons.resetZoom);
    final one = await tester.startGesture(middle(tester) - const Offset(50, 0));
    final two = await tester.startGesture(middle(tester) + const Offset(50, 0));
    await one.moveBy(const Offset(-50, 0));
    await two.moveBy(const Offset(50, 0));
    await one.moveBy(const Offset(-50, 0));
    await two.moveBy(const Offset(50, 0));
    await tester.pump();
    expect(zoom(tester), greaterThan(1.3));
    await one.up();
    await two.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the wheel and a trackpad pinch zoom under the pointer', (
    tester,
  ) async {
    await tester.pumpWidget(app(viewer()));
    await tester.pumpAndSettle();
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    mouse.hover(middle(tester) + const Offset(100, 0));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, -200)));
    await tester.pump();
    expect(zoom(tester), closeTo(1.49, 0.01));
    expect(offset(tester).dx, lessThan(0));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 900)));
    await tester.pump();
    expect(zoom(tester), 1);
    await tester.sendEventToBinding(mouse.scale(2));
    await tester.pump();
    expect(zoom(tester), 2);
  });

  testWidgets('a zoom by a button glides unless animations are off', (
    tester,
  ) async {
    for (final still in [false, true]) {
      await tester.pumpWidget(app(viewer(), still: still));
      await tester.pumpAndSettle();
      await tester.tap(findLineIcon(RefractionIcons.zoomIn));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(zoom(tester), still ? 1.5 : lessThan(1.5));
      await tester.pumpAndSettle();
      await press(tester, RefractionIcons.resetZoom);
    }
  });

  testWidgets('an image that cannot load says what it was', (tester) async {
    await tester.pumpWidget(
      app(
        viewer(
          images: [
            RefractionImageViewerImage(image: _Picture(null), alt: 'A map'),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('A map'), findsOneWidget);
    expect(findLineIcon(RefractionIcons.brokenPicture), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('new images are listened to, and a given size is used', (
    tester,
  ) async {
    final small = (await tester.runAsync(() => _draw(100, 100)))!;
    await tester.pumpWidget(app(viewer(images: pictures(1))));
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      app(
        viewer(
          images: [
            RefractionImageViewerImage(image: _Picture(small), alt: 'Small'),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(picture), const Size(100, 100));
    await tester.pumpWidget(
      app(
        viewer(
          images: [
            RefractionImageViewerImage(
              image: _Picture(small),
              alt: 'Small',
              size: const Size(50, 40),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(picture), const Size(50, 40));
  });

  testWidgets('fits a narrow window with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(viewer(), scale: 3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      findLineIcon(RefractionIcons.resetZoom).hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('an image that cannot load is not zoomed', (tester) async {
    await tester.pumpWidget(
      app(
        viewer(
          images: [
            RefractionImageViewerImage(
              image: _Picture(null),
              alt: 'A map',
              size: const Size(20, 10),
            ),
            ...pictures(1),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await press(tester, RefractionIcons.zoomIn);
    await key(tester, LogicalKeyboardKey.equal);
    expect(zoom(tester), 1);
    expect(find.text('100%'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // The next one is.
    await press(tester, RefractionIcons.chevronRight);
    await press(tester, RefractionIcons.zoomIn);
    expect(zoom(tester), 1.5);
  });

  testWidgets('an image that takes long shows a ring, which can keep still', (
    tester,
  ) async {
    for (final still in [false, true]) {
      await tester.pumpWidget(
        app(
          viewer(
            images: [RefractionImageViewerImage(image: _Never(), alt: 'A map')],
          ),
          still: still,
        ),
      );
      final ring = find.byType(CircularProgressIndicator);
      double seen() => tester
          .widget<Opacity>(
            find.ancestor(of: ring, matching: find.byType(Opacity)).first,
          )
          .opacity;
      await tester.pump(const Duration(milliseconds: 100));
      expect(seen(), still ? 1 : 0);
      await tester.pump(const Duration(seconds: 1));
      expect(seen(), 1);
      expect(tester.hasRunningAnimations, !still);
      expect(find.bySemanticsLabel('A map'), findsOneWidget);
    }
  });

  testWidgets('opened, it fills the window, with no edge and no corners', (
    tester,
  ) async {
    Material surface() => tester.widget<Material>(
      find
          .descendant(
            of: find.byType(RefractionImageViewer),
            matching: find.byType(Material),
          )
          .first,
    );
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final size in const [Size(390, 844), Size(1200, 800)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  RefractionImageViewer.show(context, images: pictures()),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final shape = surface().shape! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.zero);
      expect(shape.side, BorderSide.none);
      expect(tester.getSize(find.byType(RefractionImageViewer)), size);
      await press(tester, RefractionIcons.close);
    }
  });

  testWidgets('a narrow screen has no room for the zoom in figures', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final data = RefractionThemeData.minimalLight();
    double at(RefractionIconShape icon) =>
        tester.getCenter(findLineIcon(icon)).dx;
    for (final (width, figures, inset) in [
      (390.0, findsNothing, 8.0),
      (900.0, findsOneWidget, 16.0),
    ]) {
      tester.view.physicalSize = Size(width, 700);
      await tester.pumpWidget(app(viewer(index: 1)));
      await tester.pumpAndSettle();
      expect(find.text('100%'), figures, reason: '$width');
      // The button itself is smaller than the room it takes for a finger.
      final edge = inset + data.controlHeightMd / 2;
      expect(at(RefractionIcons.chevronLeft), edge);
      expect(at(RefractionIcons.chevronRight), width - edge);
    }
  });

  testWidgets('its words can be other ones, under the old name too', (
    tester,
  ) async {
    const words = RefractionImageViewerLabels(close: 'Schließen');
    for (final viewer in [
      RefractionImageViewer(images: pictures(1), onClose: () {}, labels: words),
      // ignore: deprecated_member_use_from_same_package
      RefractionImageViewer(
        images: pictures(1),
        onClose: () {},
        messages: words,
      ),
    ]) {
      await tester.pumpWidget(app(viewer));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Schließen'), findsOneWidget);
    }
  });

  testWidgets('says it in a live region where it cannot be announced', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(supportsAnnounce: false),
            child: RefractionTheme(
              data: RefractionThemeData.minimalLight(),
              child: viewer(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(said(tester), isEmpty);
    await key(tester, LogicalKeyboardKey.equal);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Zoom 150%')),
      isSemantics(label: 'Zoom 150%', isLiveRegion: true),
    );
    handle.dispose();
  });

  testWidgets('its own style comes first, then the theme, then the tokens', (
    tester,
  ) async {
    final data = RefractionThemeData.light();
    Future<void> show(
      RefractionImageViewerStyle? style, {
      List<RefractionComponentStyle> themed = const [],
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: data.copyWith(componentStyles: themed),
            child: RefractionImageViewer(
              images: pictures(1),
              onClose: () {},
              style: style,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Color? bar() => tester
        .widget<Material>(
          find
              .descendant(
                of: find.byType(RefractionImageViewer),
                matching: find.byType(Material),
              )
              .first,
        )
        .color;
    double? caption() => DefaultTextStyle.of(
      tester.element(find.text('The first one')),
    ).style.fontSize;

    await show(null);
    expect(bar(), data.colors.background);
    const themed = [
      RefractionImageViewerStyle(
        barBackground: Colors.teal,
        captionStyle: TextStyle(fontSize: 18),
      ),
    ];
    await show(null, themed: themed);
    expect(bar(), Colors.teal);
    expect(caption(), 18);
    await show(
      const RefractionImageViewerStyle(barBackground: Colors.indigo),
      themed: themed,
    );
    expect(bar(), Colors.indigo);
    expect(caption(), 18);
  });

  expectReadableInEveryTheme(
    'a set, with a caption',
    () => SizedBox(
      height: 400,
      child: RefractionImageViewer(images: pictures(), onClose: () {}),
    ),
  );

  testWidgets('knows the size of an image it shows again', (tester) async {
    final one = _Picture(wide);
    RefractionImageViewerImage entry(String alt) =>
        RefractionImageViewerImage(image: one, alt: alt);
    await tester.pumpWidget(app(viewer(images: [entry('First')], index: 0)));
    await tester.pumpAndSettle();
    final size = tester.getSize(picture);
    await tester.pumpWidget(
      app(viewer(images: [entry('First'), entry('Again')], index: 1)),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(picture), size);
    expect(size.isEmpty, isFalse);
  });

  testWidgets('shows nothing without images', (tester) async {
    await tester.pumpWidget(app(viewer(images: const [])));
    expect(tester.takeException(), isNull);
    expect(find.byType(RefractionIconButton), findsNothing);
    await tester.pumpWidget(app(viewer(images: pictures(1))));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Picture 1'), findsOneWidget);
  });

  testWidgets('opens with the focus on the close button', (tester) async {
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                RefractionImageViewer.show(context, images: pictures()),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final focused = FocusManager.instance.primaryFocus!.context!;
    expect(
      find.ancestor(
        of: find.byElementPredicate((e) => e == focused),
        matching: find.ancestor(
          of: findLineIcon(RefractionIcons.close),
          matching: find.byType(RefractionIconButton),
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('does not drag with the right button', (tester) async {
    await tester.pumpWidget(app(viewer(images: pictures(1))));
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.equal);
    await tester.dragFrom(
      middle(tester),
      const Offset(60, 0),
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(offset(tester), Offset.zero);
  });

  testWidgets('keeps its end buttons at the end of a narrow bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(viewer()));
    await tester.pumpAndSettle();
    final close = tester.getCenter(findLineIcon(RefractionIcons.close));
    final reset = tester.getCenter(findLineIcon(RefractionIcons.resetZoom));
    expect(reset.dy, greaterThan(close.dy));
    expect(reset.dx, greaterThan(270));
    expect(tester.takeException(), isNull);
  });

  testWidgets('mirrors the bar right-to-left, also at large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(viewer(), direction: TextDirection.rtl, scale: 2),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(findLineIcon(RefractionIcons.close)).dx,
      greaterThan(160),
    );
    expect(
      tester.getCenter(findLineIcon(RefractionIcons.resetZoom)).dx,
      lessThan(50),
    );
    expect(tester.takeException(), isNull);
  });
}
