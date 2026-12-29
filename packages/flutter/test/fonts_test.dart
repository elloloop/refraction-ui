import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/code_text.dart';

import 'theme_sweep.dart';

/// The files that the package declares for [family].
List<String> declared(String family) {
  final block = File('pubspec.yaml')
      .readAsStringSync()
      .split('\n  fonts:\n')
      .last
      .split('- family: ')
      .firstWhere((part) => part.startsWith('$family\n'));
  return [
    for (final found in RegExp(r'asset: (\S+)').allMatches(block))
      found.group(1)!,
  ];
}

/// The names of the glyph substitutions that the font at [path] offers, from
/// the list of features in its `GSUB` table.
Set<String> featuresOf(String path) {
  final bytes = ByteData.sublistView(File(path).readAsBytesSync());
  String tag(int at) =>
      String.fromCharCodes(Uint8List.sublistView(bytes, at, at + 4));
  for (var table = 0; table < bytes.getUint16(4); table++) {
    final record = 12 + 16 * table;
    if (tag(record) != 'GSUB') continue;
    final gsub = bytes.getUint32(record + 8);
    final list = gsub + bytes.getUint16(gsub + 6);
    return {
      for (var i = 0; i < bytes.getUint16(list); i++) tag(list + 2 + 6 * i),
    };
  }
  return {};
}

/// The code points that the font at [path] has a glyph for, from the groups of
/// its `cmap` table of format 4 or 12.
Set<int> signsOf(String path) {
  final bytes = ByteData.sublistView(File(path).readAsBytesSync());
  for (var table = 0; table < bytes.getUint16(4); table++) {
    final record = 12 + 16 * table;
    if (bytes.getUint32(record) != 0x636d6170) continue; // cmap
    final cmap = bytes.getUint32(record + 8);
    final found = <int>{};
    for (var i = 0; i < bytes.getUint16(cmap + 2); i++) {
      final at = cmap + bytes.getUint32(cmap + 8 + 8 * i);
      final format = bytes.getUint16(at);
      if (format == 12) {
        for (var group = 0; group < bytes.getUint32(at + 12); group++) {
          final from = bytes.getUint32(at + 16 + 12 * group);
          final to = bytes.getUint32(at + 20 + 12 * group);
          for (var sign = from; sign <= to; sign++) {
            found.add(sign);
          }
        }
      } else if (format == 4) {
        final segments = bytes.getUint16(at + 6) ~/ 2;
        for (var segment = 0; segment < segments; segment++) {
          final to = bytes.getUint16(at + 14 + 2 * segment);
          final from = bytes.getUint16(at + 16 + 2 * (segments + segment));
          if (from == 0xffff) continue;
          for (var sign = from; sign <= to; sign++) {
            found.add(sign);
          }
        }
      }
    }
    return found;
  }
  return {};
}

Future<void> load(String family, String name) async {
  final loader = FontLoader(family);
  for (final path in declared(name)) {
    loader.addFont(
      Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
    );
  }
  await loader.load();
}

double widthOf(String text, String family, {FontWeight? weight}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(fontFamily: family, fontSize: 100, fontWeight: weight),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// The families of what [code] and a label are drawn in, under [data].
Future<(TextStyle, TextStyle)> drawn(
  WidgetTester tester,
  RefractionThemeData data,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: RefractionTheme(
        data: data,
        child: Scaffold(
          body: Column(
            children: [
              RefractionButton(onPressed: () {}, child: const Text('Save')),
              const RefractionCodeBlock(code: 'x'),
            ],
          ),
        ),
      ),
    ),
  );
  TextStyle styleOf(String text) => tester
      .widget<RichText>(
        find
            .descendant(of: find.text(text), matching: find.byType(RichText))
            .first,
      )
      .text
      .style!;
  return (styleOf('Save'), styleOf('x'));
}

void main() {
  test('every declared font file is there, with its licence', () {
    expect(declared('Inter'), hasLength(2));
    expect(declared('JetBrains Mono'), hasLength(1));
    for (final path in [...declared('Inter'), ...declared('JetBrains Mono')]) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
    for (final name in ['inter', 'jetbrains-mono']) {
      expect(File('assets/fonts/OFL-$name.txt').existsSync(), isTrue);
      expect(
        File('NOTICE').readAsStringSync(),
        contains('assets/fonts/OFL-$name.txt'),
      );
    }
  });

  test('every role of every theme is in the fonts of the package', () {
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      final type = data.resolvedTypography;
      final heading = name.startsWith('mono')
          ? RefractionFonts.mono
          : RefractionFonts.sans;
      for (final style in [type.display, type.headline, type.title]) {
        expect(style.fontFamily, heading, reason: name);
      }
      for (final style in [
        type.body,
        type.label,
        type.caption,
        type.kicker,
        data.textStyle,
      ]) {
        expect(style.fontFamily, RefractionFonts.sans, reason: name);
      }
    }
  });

  test("an app's own font wins", () {
    final light = RefractionThemeData.light();
    final whole = light.copyWith(fontFamily: 'Own');
    expect(whole.textStyle.fontFamily, 'Own');
    expect(whole.resolvedTypography.body.fontFamily, 'Own');
    expect(whole.resolvedTypography.title.fontFamily, 'Own');

    final body = light.copyWith(
      typography: const RefractionTypography(fontBody: 'Body'),
    );
    expect(body.textStyle.fontFamily, 'Body');
    expect(body.resolvedTypography.label.fontFamily, 'Body');
    expect(body.resolvedTypography.title.fontFamily, 'Body');

    const role = RefractionTypography(
      body: TextStyle(fontFamily: 'Role', package: 'theirs'),
    );
    expect(role.body.fontFamily, 'packages/theirs/Role');
  });

  testWidgets('components draw text and code in them', (tester) async {
    final (label, code) = await drawn(tester, RefractionThemeData.light());
    expect(label.fontFamily, RefractionFonts.sans);
    expect(code.fontFamily, RefractionFonts.mono);
  });

  testWidgets("components draw text and code in an app's own", (tester) async {
    final (label, code) = await drawn(
      tester,
      RefractionThemeData.light().copyWith(
        fontFamily: 'Own',
        typography: const RefractionTypography(fontMono: 'Own Mono'),
      ),
    );
    expect(label.fontFamily, 'Own');
    expect(code.fontFamily, 'Own Mono');
    expect(code.fontFamilyFallback!.first, RefractionFonts.mono);
  });

  test('the font of code has no ligatures, the font of text keeps its own', () {
    expect(
      featuresOf(declared('JetBrains Mono').single),
      isNot(anyOf(contains('calt'), contains('liga'))),
    );
    expect(featuresOf(declared('Inter').first), containsAll(['calt', 'tnum']));
  });

  test('arrows and key signs come from the fonts that are shipped', () {
    const signs = '→←↑↓⌘↵⌫⇧⌥';
    for (final path in declared('Inter')) {
      expect(signsOf(path), containsAll(signs.runes), reason: path);
    }
    // The font of code has no ↵: code takes it from Inter, as the web does.
    expect(
      signsOf(declared('JetBrains Mono').single),
      containsAll('→←↑↓⌘⌫⇧⌥'.runes),
    );
    final code = codeText(RefractionThemeData.light(), const TextStyle());
    expect(code.fontFamilyFallback!.take(2), [
      RefractionFonts.mono,
      RefractionFonts.sans,
    ]);
  });

  group('the files', () {
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      await load(RefractionFonts.sans, 'Inter');
      await load(RefractionFonts.mono, 'JetBrains Mono');
    });

    test('have a width of their own for every weight in use', () {
      final widths = [
        for (final weight in const [
          FontWeight.w300,
          FontWeight.w400,
          FontWeight.w500,
          FontWeight.w600,
          FontWeight.w700,
        ])
          widthOf('Hamburgefonstiv', RefractionFonts.sans, weight: weight),
      ];
      for (var i = 1; i < widths.length; i++) {
        expect(widths[i], greaterThan(widths[i - 1]));
      }
    });

    test('keep the letters of code in equal columns', () {
      final one = widthOf('m', RefractionFonts.mono);
      for (final weight in const [FontWeight.w400, FontWeight.w700]) {
        for (final text in ['i', 'm', 'Ł', 'Ω', 'Ж', 'ệ', '─']) {
          expect(
            widthOf(text, RefractionFonts.mono, weight: weight),
            moreOrLessEquals(one, epsilon: 0.01),
            reason: text,
          );
        }
      }
    });
  });
}
