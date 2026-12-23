import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../example/lib/use_cases/command_dialog_use_cases.dart';
import '../example/lib/use_cases/context_menu_use_cases.dart';
import '../example/lib/use_cases/floating_panel_use_cases.dart';
import '../example/lib/use_cases/multi_combobox_use_cases.dart';
import '../example/lib/use_cases/native_select_use_cases.dart';
import '../example/lib/use_cases/shortcuts_dialog_use_cases.dart';
import '../example/lib/use_cases/split_button_use_cases.dart';
import '../example/lib/use_cases/time_picker_use_cases.dart';
import 'golden_test_helper.dart';

/// A drawn picture that is there at once.
class _Picture extends ImageProvider<_Picture> {
  _Picture(this.picture);
  final ui.Image picture;

  @override
  Future<_Picture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_Picture key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: picture.clone())),
      );
}

Future<ui.Image> _draw() {
  final recorder = ui.PictureRecorder();
  Canvas(recorder)
    ..drawColor(Colors.teal, BlendMode.src)
    ..drawCircle(const Offset(400, 225), 150, Paint()..color = Colors.amber);
  return recorder.endRecording().toImage(800, 450);
}

void main() {
  group('Inputs Goldens', () {
    for (final (name, material, refraction) in [
      ('light', ThemeData.light(), RefractionThemeData.light()),
      ('dark', ThemeData.dark(), RefractionThemeData.dark()),
    ]) {
      /// [child] on the theme's background, with the theme above the routes
      /// and overlays that it opens.
      Future<void> pump(
        WidgetTester tester,
        Widget child, {
        Size size = const Size(480, 520),
      }) async {
        await loadAppFonts();
        await tester.pumpWidgetBuilder(
          child,
          wrapper: (child) => RefractionTheme(
            data: refraction,
            child: buildThemedChild(child, material, refraction),
          ),
          surfaceSize: size,
        );
        await tester.pumpAndSettle();
      }

      Future<void> picture(WidgetTester tester, String what) async {
        await tester.pumpAndSettle();
        await screenMatchesGolden(tester, 'inputs_${what}_$name');
      }

      testGoldens('inputs_controls_$name', tags: ['golden'], (tester) async {
        await pump(
          tester,
          Builder(
            builder: (context) =>
                (GoldenBuilder.column(bgColor: refraction.colors.background)
                      ..addScenario(
                        'Split buttons',
                        splitButtonVariants(context),
                      )
                      ..addScenario(
                        'Multi combobox',
                        defaultMultiCombobox(context),
                      )
                      ..addScenario('Time pickers', defaultTimePicker(context))
                      ..addScenario('Compact selects', compactSelects(context)))
                    .build(),
          ),
          size: const Size(480, 560),
        );
        await picture(tester, 'controls');
      });

      testGoldens('inputs_split_menu_$name', tags: ['golden'], (tester) async {
        await pump(tester, Builder(builder: splitButtonDisabled));
        await tester.tap(find.byIcon(Icons.keyboard_arrow_down).last);
        await picture(tester, 'split_menu');
      });

      testGoldens('inputs_context_menu_$name', tags: ['golden'], (
        tester,
      ) async {
        await pump(tester, Builder(builder: defaultContextMenu));
        await tester.longPress(find.text('Right click or long press here'));
        await picture(tester, 'context_menu');
      });

      testGoldens('inputs_combobox_list_$name', tags: ['golden'], (
        tester,
      ) async {
        await pump(tester, Builder(builder: defaultMultiCombobox));
        await tester.tap(find.byType(EditableText));
        await picture(tester, 'combobox_list');
      });

      testGoldens('inputs_time_list_$name', tags: ['golden'], (tester) async {
        await pump(tester, Builder(builder: defaultTimePicker));
        await tester.tap(find.byType(EditableText).first);
        await picture(tester, 'time_list');
      });

      testGoldens('inputs_shortcuts_$name', tags: ['golden'], (tester) async {
        await pump(tester, Builder(builder: shortcutsDialog));
        await tester.tap(find.text('Keyboard shortcuts'));
        await picture(tester, 'shortcuts');
      });

      testGoldens('inputs_command_$name', tags: ['golden'], (tester) async {
        await pump(tester, Builder(builder: commandDialog));
        await tester.tap(find.text('Search'));
        await picture(tester, 'command');
      });

      testGoldens('inputs_floating_panel_$name', tags: ['golden'], (
        tester,
      ) async {
        await pump(
          tester,
          SizedBox.expand(child: Builder(builder: floatingPanel)),
        );
        await picture(tester, 'floating_panel');
      });

      testGoldens('inputs_image_viewer_$name', tags: ['golden'], (
        tester,
      ) async {
        final drawn = (await tester.runAsync(_draw))!;
        await pump(
          tester,
          Builder(
            builder: (context) => TextButton(
              onPressed: () => RefractionImageViewer.show(
                context,
                images: [
                  for (final alt in ['A sun', 'A second sun'])
                    RefractionImageViewerImage(
                      image: _Picture(drawn),
                      alt: alt,
                      caption: Text(alt),
                    ),
                ],
              ),
              child: const Text('Open'),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await picture(tester, 'image_viewer');
      });
    }
  });
}
