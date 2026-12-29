/// Shows one example of one component. On the web scripts/parity/compare.mjs drives it, beside the
/// React app in docs-site/parity; on a phone scripts/parity/native.mjs does.
library;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'parity/measure.dart';
import 'parity/registry.g.dart';
import 'parity_bridge_device.dart'
    if (dart.library.js_interop) 'parity_bridge_web.dart';

/// How an example lies on the screen.
enum ParityLayout {
  /// As in a browser window, which is what the page is on the web.
  window,

  /// In a box at the top left corner, as large as the part of a phone's screen
  /// that nothing covers, so that it can be laid on the web picture.
  picture,

  /// On the whole screen, as an app of a user would have it.
  app,
}

typedef _Shown = ({
  int count,
  WidgetBuilder example,
  bool dark,
  ParityLayout layout,
  double? textScale,
});

/// What is shown, and what there is to say about it.
class ParityStage {
  final _shown = ValueNotifier<_Shown?>(null);

  /// The box of [ParityLayout.picture].
  final boundary = GlobalKey();

  /// Shows an example afresh. Without a [textScale] the text has the size the
  /// system asks for. Returns false when there is no such example.
  bool show(
    String component,
    String example,
    String theme, {
    ParityLayout layout = ParityLayout.window,
    double? textScale,
  }) {
    final builder = parityExamples[component]?[example];
    if (builder == null) return false;
    _shown.value = (
      count: (_shown.value?.count ?? 0) + 1,
      example: builder,
      dark: theme == 'dark',
      layout: layout,
      textScale: textScale,
    );
    return true;
  }

  String measure() => jsonEncode(measurePainted());
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  EditableText.debugDeterministicCursor = true;
  SemanticsBinding.instance.ensureSemantics();
  final stage = ParityStage();
  await attachParityBridge(stage);
  runApp(_ParityApp(stage));
}

class _ParityApp extends StatelessWidget {
  const _ParityApp(this.stage);

  final ParityStage stage;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: stage._shown,
    builder: (context, shown, _) {
      if (shown == null) {
        return const ColoredBox(color: Color(0xFFFFFFFF));
      }
      final data = shown.dark
          ? RefractionThemeData.dark()
          : RefractionThemeData.light();
      final page = SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Align(
          alignment: Alignment.topLeft,
          child: DefaultTextStyle(
            style: data.textStyle.copyWith(
              fontSize: 16,
              height: 1.5,
              leadingDistribution: TextLeadingDistribution.even,
            ),
            child: Builder(builder: shown.example),
          ),
        ),
      );
      return RefractionTheme(
        key: ValueKey(shown.count),
        data: data,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: shown.dark ? Brightness.dark : Brightness.light,
          ),
          builder: (context, child) =>
              _laidOut(context, shown, data.colors.background, child!),
          home: Scaffold(
            backgroundColor: data.colors.background,
            body: shown.layout == ParityLayout.app
                ? SafeArea(child: page)
                : page,
          ),
        ),
      );
    },
  );

  /// Puts the app, with everything that opens over it, where [shown] wants it.
  Widget _laidOut(
    BuildContext context,
    _Shown shown,
    Color background,
    Widget app,
  ) {
    final media = MediaQuery.of(context);
    final scale = shown.textScale;
    final scaled = scale == null
        ? media
        : media.copyWith(textScaler: TextScaler.linear(scale));
    if (shown.layout != ParityLayout.picture) {
      return MediaQuery(data: scaled, child: app);
    }
    final size = Size(
      (media.size.width - media.viewPadding.horizontal).floorToDouble(),
      (media.size.height - media.viewPadding.vertical).floorToDouble(),
    );
    return ColoredBox(
      color: background,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox.fromSize(
          size: size,
          child: RepaintBoundary(
            key: stage.boundary,
            child: MediaQuery(
              data: scaled.copyWith(
                size: size,
                padding: EdgeInsets.zero,
                viewPadding: EdgeInsets.zero,
                viewInsets: EdgeInsets.zero,
                disableAnimations: true,
              ),
              child: ClipRect(child: app),
            ),
          ),
        ),
      ),
    );
  }
}
