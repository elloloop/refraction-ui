import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/theme/hsl_color.dart';

import 'theme_sweep.dart';

typedef _Json = Map<String, dynamic>;

/// The values of the web themes, written from their source by `pnpm tokens`.
/// A test of the web package fails while the list is not current.
final _list = jsonDecode(
  File('../tailwind-config/theme-tokens.json').readAsStringSync(),
) as _Json;
final _shared = _list['shared'] as _Json;
final _themes = _list['themes'] as _Json;

/// Every color of the list that a palette has, by its name there.
Map<String, Color> _colorsOf(RefractionColors colors) => {
  'background': colors.background,
  'foreground': colors.foreground,
  'card': colors.card,
  'cardForeground': colors.cardForeground,
  'popover': colors.popover,
  'popoverForeground': colors.popoverForeground,
  'primary': colors.primary,
  'primaryForeground': colors.primaryForeground,
  'primaryText': colors.primaryText,
  'secondary': colors.secondary,
  'secondaryForeground': colors.secondaryForeground,
  'accent': colors.accent,
  'accentForeground': colors.accentForeground,
  'muted': colors.muted,
  'mutedForeground': colors.mutedForeground,
  'destructive': colors.destructive,
  'destructiveForeground': colors.destructiveForeground,
  'destructiveText': colors.destructiveText,
  'success': colors.success,
  'successForeground': colors.successForeground,
  'successText': colors.successText,
  'warning': colors.warning,
  'warningForeground': colors.warningForeground,
  'warningText': colors.warningText,
  'info': colors.info,
  'infoForeground': colors.infoForeground,
  'infoText': colors.infoText,
  'pending': colors.pending,
  'pendingForeground': colors.pendingForeground,
  'pendingText': colors.pendingText,
  'neutral': colors.neutral,
  'neutralForeground': colors.neutralForeground,
  'border': colors.border,
  'input': colors.input,
  'ring': colors.ring,
  'primaryHover': colors.primaryHover,
  'primaryActive': colors.primaryActive,
  'primarySoft': colors.primarySoft,
  'primarySoftForeground': colors.primarySoftForeground,
  'tertiary': colors.tertiary,
  'tertiaryForeground': colors.tertiaryForeground,
  'tertiarySoft': colors.tertiarySoft,
  'tertiarySoftForeground': colors.tertiarySoftForeground,
  'placeholder': colors.placeholder,
  'surfaceSubtle': colors.surfaceSubtle,
  'borderSubtle': colors.borderSubtle,
  'overlay': colors.overlay,
  'positive': colors.positive,
  'positiveForeground': colors.positiveForeground,
  'caution': colors.caution,
  'cautionForeground': colors.cautionForeground,
  'done': colors.done,
  'chart1': colors.chart1,
  'chart2': colors.chart2,
  'chart3': colors.chart3,
  'chart4': colors.chart4,
  'chart5': colors.chart5,
  'sidebarBackground': colors.sidebarBackground,
  'sidebarForeground': colors.sidebarForeground,
  'sidebarPrimary': colors.sidebarPrimary,
  'sidebarPrimaryForeground': colors.sidebarPrimaryForeground,
  'sidebarAccent': colors.sidebarAccent,
  'sidebarAccentForeground': colors.sidebarAccentForeground,
  'sidebarBorder': colors.sidebarBorder,
  'sidebarRing': colors.sidebarRing,
};

/// [color] as the four numbers of a screen, 0 to 255.
List<int> _bytes(Color color) => [
  for (final part in [color.r, color.g, color.b, color.a]) (part * 255).round(),
];

/// The `blurRadius` that blurs as much as a CSS blur of [css] pixels: its sigma
/// is half of [css], and Flutter's is what [Shadow.convertRadiusToSigma] says.
Matcher _blursAs(num css) => predicate<double>(
  (radius) =>
      (Shadow.convertRadiusToSigma(radius) - css / 2).abs() < 1e-3 ||
      (radius == 0 && css <= 1),
  'blurs as a CSS blur of $css',
);

/// The same color, but for the rounding of a hue, a saturation and a lightness
/// to one digit: at most one step of a channel.
Matcher _looksLike(Color color) => pairwiseCompare<int, int>(
  _bytes(color),
  (a, b) => (a - b).abs() <= 1,
  'is',
);

void _expectShadow(List<BoxShadow>? shadow, Object? list, String reason) {
  final layers = shadow ?? const <BoxShadow>[];
  final expected = (list! as List).cast<_Json>();
  expect(layers.length, expected.length, reason: reason);
  for (final (i, layer) in layers.indexed) {
    final web = expected[i];
    expect(
      [layer.offset.dx, layer.offset.dy, layer.spreadRadius],
      [web['x'], web['y'], web['spread']],
      reason: reason,
    );
    expect(layer.blurRadius, _blursAs(web['blur'] as num), reason: reason);
    final [r, g, b, a] = (web['color'] as List).cast<num>();
    expect(
      _bytes(layer.color),
      _looksLike(Color.fromRGBO(r.toInt(), g.toInt(), b.toInt(), a.toDouble())),
      reason: reason,
    );
  }
}

void main() {
  test('Flutter and the web have the same themes', () {
    expect(
      themeSweep.keys,
      unorderedEquals([
        for (final name in _themes.keys) ...['${name}Light', '${name}Dark'],
      ]),
    );
  });

  for (final MapEntry(key: name, value: entry) in _themes.entries) {
    final web = entry as _Json;
    for (final mode in ['light', 'dark']) {
      final data = themeSweep['$name${mode == 'light' ? 'Light' : 'Dark'}'];
      if (data == null) continue; // The first test names it.
      final own = web[mode] as _Json;

      group('$name in $mode', () {
        test('has the colors of the web', () {
          final colors = _colorsOf(data.colors);
          final expected = (own['colors'] as _Json).cast<String, String>();
          expect(colors.keys, unorderedEquals(expected.keys));
          for (final MapEntry(:key, :value) in expected.entries) {
            expect(
              _bytes(colors[key]!),
              _looksLike(HslColor.parse(value)),
              reason: key,
            );
          }
          expect(data.overlayOpacity, own['overlayOpacity']);
        });

        test('has the corners, the room and the heights of the web', () {
          // A corner that is a half circle on every side is 999 here and 9999
          // there.
          double corner(double radius) => radius >= 999 ? 9999 : radius;
          final height = (web['inputHeight'] as num).toDouble();
          final radius = (web['borderRadius'] as num).toDouble();
          expect(
            {
              'borderRadius': data.radiusMd,
              'cardRadius': data.radiusLg,
              'buttonRadius': corner(data.buttonRadius),
              'badgeRadius': corner(data.badgeRadius),
              'avatarRadius': corner(data.avatarRadius),
              'cardPadding': data.cardPadding,
              'inputHeight': data.controlHeightMd,
              'borderWidth': data.borderWidth,
              'disabledOpacity': data.disabledOpacity,
            },
            {
              for (final key in const [
                'borderRadius',
                'cardRadius',
                'buttonRadius',
                'badgeRadius',
                'avatarRadius',
                'cardPadding',
                'inputHeight',
                'borderWidth',
                'disabledOpacity',
              ])
                key: web[key],
            },
          );
          // Written as calc() in the components of the web.
          expect(data.radiusSm, radius < 2 ? 0 : radius - 2);
          expect(data.controlHeightSm, height - 8);
          expect(data.controlHeightLg, height + 4);
          expect(data.radiusSheet, _shared['radiusSheet']);
          expect(corner(data.radiusPill), _shared['radiusPill']);
        });

        test('has the shadows of the web', () {
          final shadows = own['shadows'] as _Json;
          final here = {
            'sm': data.elevationSm,
            'md': data.elevationMd,
            'lg': data.elevationLg,
            'card': data.cardShadow,
            'button': data.buttonShadow,
            'dropdown': data.dropdownShadow,
            'dialog': data.dialogShadow,
          };
          expect(here.keys, unorderedEquals(shadows.keys));
          for (final MapEntry(:key, :value) in here.entries) {
            _expectShadow(value, shadows[key], key);
          }
        });

        test('has the type of the web', () {
          final type = data.resolvedTypography;
          final sizes = _shared['fontSizes'] as _Json;
          expect(
            [
              type.display.fontSize,
              type.headline.fontSize,
              type.title.fontSize,
              type.body.fontSize,
              type.label.fontSize,
              type.caption.fontSize,
            ],
            [
              for (final step in ['4xl', '3xl', 'xl', 'sm', 'sm', 'xs'])
                sizes[step],
            ],
          );
          for (final heading in [type.display, type.headline, type.title]) {
            expect(heading.fontWeight!.value, web['headingWeight']);
            expect(heading.height, web['headingLineHeight']);
            expect(
              heading.letterSpacing! / heading.fontSize!,
              closeTo(web['headingLetterSpacing'] as num, 1e-9),
            );
          }
        });

        test('moves and shows the focus as the web does', () {
          expect(data.motionDuration.inMilliseconds, _shared['motionDuration']);
          final [x1, y1, x2, y2] = (_shared['motionCurve'] as List).cast<num>();
          final curve = data.motionCurve as Cubic;
          expect([curve.a, curve.b, curve.c, curve.d], [x1, y1, x2, y2]);
          expect(data.focusRingWidth, _shared['focusRingWidth']);
        });
      });
    }
  }

  testWidgets('asking for a theme choice where there is none throws', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox());
    expect(
      () => RefractionThemeProvider.of(tester.element(find.byType(SizedBox))),
      throwsA(
        isA<FlutterError>().having(
          (error) => error.message,
          'message',
          contains('No RefractionThemeProvider'),
        ),
      ),
    );
  });

  testWidgets('the category colors are those of the web', (tester) async {
    for (final MapEntry(key: mode, value: categories)
        in (_shared['categories'] as _Json).entries) {
      final expected = (categories as List).cast<_Json>();
      expect(RefractionCategoryColors.count, expected.length);
      late BuildContext context;
      await tester.pumpWidget(
        RefractionTheme(
          data: themeSweep['refraction${mode == 'light' ? 'Light' : 'Dark'}']!,
          child: Builder(
            builder: (inside) {
              context = inside;
              return const SizedBox();
            },
          ),
        ),
      );
      for (final (i, web) in expected.indexed) {
        final category = RefractionCategoryColors.of(context, i + 1);
        for (final (key, color) in [
          ('dot', category.dot),
          ('wash', category.wash),
          ('foreground', category.foreground),
        ]) {
          expect(
            _bytes(color),
            _looksLike(HslColor.parse(web[key] as String)),
            reason: '$mode ${i + 1} $key',
          );
        }
      }
    }
  });

  group('a change to a theme of the web', () {
    test('reaches what goes with the changed value', () {
      final theme = RefractionThemeData.luxeLight();
      expect(theme.buttonRadius, isNot(theme.radiusMd));

      final round = theme.copyWith(borderRadius: 20);
      expect(round.radiusSm, 18);
      expect([
        round.radiusMd,
        round.radiusLg,
        round.buttonRadius,
      ], everyElement(20));
      expect(round.radiusSheet, 60);
      // It has nothing to do with these.
      expect(round.cardPadding, theme.cardPadding);
      expect(round.dialogShadow, theme.dialogShadow);

      final tight = theme.copyWith(spacingXl: 10);
      expect(tight.cardPadding, 10);
      expect(tight.buttonRadius, theme.buttonRadius);
    });

    test('of a value of its own wins over both', () {
      final theme = RefractionThemeData.luxeLight().copyWith(
        borderRadius: 20,
        radiusLg: 3,
        cardPadding: 5,
      );
      expect((theme.radiusLg, theme.cardPadding), (3, 5));
      final again = theme.copyWith(fontFamily: 'Inter');
      expect((again.radiusLg, again.cardPadding), (3, 5));
    });

    test('of a color re-derives the roles made of it', () {
      const primary = Color(0xFF0F766E);
      final before = RefractionColors.refractionLight;
      final after = before.copyWith(primary: primary) as RefractionColors;
      expect(after.primarySoft, isNot(before.primarySoft));
      expect(after.sidebarPrimary, primary);
      expect(after.sidebarBackground, before.sidebarBackground);

      const page = Color(0xFFFFF7ED);
      final warm = before.copyWith(background: page) as RefractionColors;
      expect(warm.sidebarBackground, page);
    });

    test('from light to dark makes the shade behind a dialog stronger', () {
      final light = RefractionThemeData(colors: RefractionColors.light);
      final dark = RefractionThemeData(colors: RefractionColors.dark);
      expect((light.overlayOpacity, dark.overlayOpacity), (0.5, 0.65));
    });
  });
}
