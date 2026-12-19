import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:refraction_api/api.dart';
import 'package:test/test.dart';

/// A package small enough to read here, with one of everything the tool tells apart.
/// It needs no `pub get`: it declares the two classes of Flutter that the tool looks for.
const _files = {
  'pubspec.yaml':
      'name: sample\nversion: 1.2.3\nenvironment:\n  sdk: ^3.10.0\n',
  'lib/sample.dart': '''
export 'dart:typed_data' show Uint8List;
export 'src/base.dart';
export 'src/components/button.dart';
export 'src/theme.dart';
''',
  'lib/extras.dart': '''
export 'src/components/button.dart' show SampleButton;
''',
  'lib/src/base.dart': '''
class Widget {
  const Widget({this.key});
  final Object? key;
}

class StatelessWidget extends Widget {
  const StatelessWidget({super.key});
}

class BuildContext {}

class Color {
  const Color.from({required this.a, required this.r, required this.g, required this.b});
  final double a, r, g, b;
}

class OldColor {
  const OldColor(this.value);
  final int value;
}
''',
  'lib/src/components/button.dart': '''
import '../base.dart';

/// How a button looks.
enum SampleButtonVariant {
  /// Filled.
  primary,
  outline,
}

typedef SamplePressed = void Function();

/// A button.
///
/// More about it.
class SampleButton extends StatelessWidget {
  /// Makes a button.
  const SampleButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.variant = SampleButtonVariant.primary,
    @Deprecated('Use variant') this.old = false,
  });

  /// With an icon and no words.
  @deprecated
  factory SampleButton.icon({required SamplePressed? onPressed}) => SampleButton('', onPressed: onPressed);

  const SampleButton._hidden() : label = '', onPressed = null, variant = SampleButtonVariant.primary, old = false;

  /// What it says.
  final String label;

  /// Called on a press.
  final SamplePressed? onPressed;
  final SampleButtonVariant variant;
  final bool old;
}

@Deprecated('Use SampleButton')
abstract class OldButton extends Widget {
  const OldButton({super.key});
}

class _Private extends Widget {}

/// Shows a message above the page.
class SampleToast {
  /// Shows it.
  static Future<T?> show<T>({required BuildContext context, required String title, int seconds = 4}) async => null;

  @deprecated
  static void hide() {}

  static void _reset() {}

  void instance() {}
}

mixin Pressable {}

extension type Label(String text) {}

/// Shows a message.
void showSample(BuildContext context, {int times = 1}) {}

const sampleVersion = '1.2.3';
''',
  'lib/src/theme.dart': '''
import 'base.dart';

class SampleColors {
  const SampleColors({required this.primary, required this.border, this.old = const OldColor(0xFF112233)});

  /// The main colour.
  final Color primary;
  final Color border;
  final OldColor old;
  final String name = 'colours';

  static const light = SampleColors(
    primary: Color.from(a: 1, r: 0, g: 0, b: 0),
    border: Color.from(a: 0.5, r: 1, g: 1, b: 1),
  );
  static const dark = SampleColors(
    primary: Color.from(a: 1, r: 1, g: 1, b: 1),
    border: Color.from(a: 1, r: 0.2, g: 0.4, b: 0.6),
    old: OldColor(0x80FFFFFF),
  );
  static const _hidden = light;
  static const count = 2;
}

extension SampleContext on BuildContext {
  SampleColors get sampleColors => SampleColors.light;
  String describe(int depth) => '';
  set ignored(int value) {}
}
''',
};

void main() {
  late Directory dir;
  late Map<String, Object?> api;
  late Map<String, Map<String, Object?>> byName;

  setUpAll(() async {
    dir = Directory(
      Directory.systemTemp
          .createTempSync('refraction_api_')
          .resolveSymbolicLinksSync(),
    );
    for (final MapEntry(key: path, value: text) in _files.entries) {
      File(p.join(dir.path, path))
        ..createSync(recursive: true)
        ..writeAsStringSync(text);
    }
    api = await describePackage(dir.path, colors: 'SampleColors');
    byName = {
      for (final declaration
          in (api['declarations'] as List).cast<Map<String, Object?>>())
        declaration['name'] as String: declaration,
    };
  });

  tearDownAll(() => dir.deleteSync(recursive: true));

  test('names the package and every public name its libraries export', () {
    expect(api['schema'], 1);
    expect(api['package'], 'sample');
    expect(api['version'], '1.2.3');
    expect(
      byName.keys,
      containsAll([
        'SampleButton',
        'SampleButtonVariant',
        'SamplePressed',
        'OldButton',
        'Pressable',
        'Label',
        'showSample',
        'sampleVersion',
        'SampleColors',
        'SampleContext',
        'Uint8List',
        'Widget',
      ]),
    );
    expect(byName.keys, isNot(contains('_Private')));
    expect(byName.keys.where((name) => name.endsWith('=')), isEmpty);
  });

  test('says where each name is declared and which libraries export it', () {
    expect(
      byName['SampleButton'],
      containsPair('file', 'src/components/button.dart'),
    );
    expect(byName['SampleButton']!['libraries'], [
      'package:sample/extras.dart',
      'package:sample/sample.dart',
    ]);
    expect(byName['SampleButtonVariant']!['libraries'], [
      'package:sample/sample.dart',
    ]);
    expect(byName['Uint8List']!['file'], startsWith('dart:'));
  });

  test('tells the kinds apart', () {
    final kinds = {
      for (final MapEntry(key: name, value: declaration) in byName.entries)
        name: declaration['kind'],
    };
    expect(kinds, containsPair('SampleButton', 'class'));
    expect(kinds, containsPair('SampleButtonVariant', 'enum'));
    expect(kinds, containsPair('SamplePressed', 'typedef'));
    expect(kinds, containsPair('Pressable', 'mixin'));
    expect(kinds, containsPair('Label', 'extension type'));
    expect(kinds, containsPair('SampleContext', 'extension'));
    expect(kinds, containsPair('showSample', 'function'));
    expect(kinds, containsPair('sampleVersion', 'variable'));
  });

  test('reads a widget: its docs, its constructors and what each is given', () {
    final button = byName['SampleButton']!;
    expect(button['widget'], true);
    expect(button['doc'], 'A button.\n\nMore about it.');
    expect(button.containsKey('deprecated'), false);
    expect(button['constructors'], [
      {
        'name': '',
        'const': true,
        'doc': 'Makes a button.',
        'params': [
          {
            'name': 'label',
            'type': 'String',
            'required': true,
            'named': false,
            'doc': 'What it says.',
          },
          {
            'name': 'onPressed',
            'type': 'void Function()?',
            'required': true,
            'named': true,
            'doc': 'Called on a press.',
          },
          {
            'name': 'variant',
            'type': 'SampleButtonVariant',
            'required': false,
            'named': true,
            'default': 'SampleButtonVariant.primary',
          },
          {
            'name': 'old',
            'type': 'bool',
            'required': false,
            'named': true,
            'default': 'false',
            'deprecated': true,
          },
        ],
      },
      {
        'name': 'icon',
        'factory': true,
        'doc': 'With an icon and no words.',
        'deprecated': true,
        'params': [
          {
            'name': 'onPressed',
            'type': 'void Function()?',
            'required': true,
            'named': true,
          },
        ],
      },
    ]);
    expect(
      byName['OldButton'],
      allOf(
        containsPair('widget', true),
        containsPair('abstract', true),
        containsPair('deprecated', true),
      ),
    );
    expect(byName['SampleColors']!['widget'], false);
  });

  test('reads a class that is called and not built', () {
    final toast = byName['SampleToast']!;
    expect(toast['widget'], false);
    expect(toast['statics'], [
      {
        'name': 'show',
        'returns': 'Future<T?>',
        'doc': 'Shows it.',
        'params': [
          {
            'name': 'context',
            'type': 'BuildContext',
            'required': true,
            'named': true,
          },
          {'name': 'title', 'type': 'String', 'required': true, 'named': true},
          {
            'name': 'seconds',
            'type': 'int',
            'required': false,
            'named': true,
            'default': '4',
          },
        ],
      },
      {
        'name': 'hide',
        'returns': 'void',
        'deprecated': true,
        'params': <Object?>[],
      },
    ]);
    expect(byName['SampleButton']!.containsKey('statics'), false);
  });

  test('reads what is not a class', () {
    expect(
      byName['SampleButtonVariant'],
      allOf(
        containsPair('doc', 'How a button looks.'),
        containsPair('values', [
          {'name': 'primary', 'doc': 'Filled.'},
          {'name': 'outline'},
        ]),
      ),
    );
    expect(byName['SamplePressed']!['type'], 'void Function()');
    expect(
      byName['showSample'],
      allOf(
        containsPair('doc', 'Shows a message.'),
        containsPair('type', 'void Function(BuildContext, {int times})'),
      ),
    );
    expect(byName['sampleVersion']!['type'], 'String');
    expect(
      byName['SampleContext'],
      allOf(
        containsPair('on', 'BuildContext'),
        containsPair('members', [
          {'name': 'sampleColors', 'type': 'SampleColors'},
          {'name': 'describe', 'type': 'String Function(int)'},
        ]),
      ),
    );
  });

  test(
    'reads the palettes: each constant of the class, with each colour as hex',
    () {
      expect(api['palettes'], {
        'class': 'SampleColors',
        'fields': [
          {'name': 'primary', 'doc': 'The main colour.'},
          {'name': 'border'},
          {'name': 'old'},
        ],
        'instances': {
          'light': {
            'primary': '#000000',
            'border': '#ffffff80',
            'old': '#112233',
          },
          'dark': {
            'primary': '#ffffff',
            'border': '#336699',
            'old': '#ffffff80',
          },
        },
      });
    },
  );

  test(
    'leaves the palettes out when they are not asked for, and refuses a class that is not there',
    () async {
      expect((await describePackage(dir.path)).containsKey('palettes'), false);
      expect(
        () => describePackage(dir.path, colors: 'Nope'),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => describePackage(p.join(dir.path, 'lib')),
        throwsA(isA<ArgumentError>()),
      );
    },
  );
}
