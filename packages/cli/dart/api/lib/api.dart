/// Reads what a Dart package exports: every public name of every library directly in
/// `lib/`, with the constructors and parameters of its classes. The catalogue of the
/// `refraction` command is made from this, so that it says what a release really has.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/constant/value.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// Bump when a reader of an older description would misread a newer one.
const apiSchema = 1;

/// The class every widget extends, whichever library declares it.
const _widget = 'Widget';

/// Every widget takes it, and nobody looks it up.
const _key = 'key';

/// Describes the package in [packageDir]. [colors] names the class whose constant
/// instances are the palettes, such as `RefractionColors`.
Future<Map<String, Object?>> describePackage(
  String packageDir, {
  String? colors,
}) async {
  final manifest = File(p.join(packageDir, 'pubspec.yaml'));
  if (!manifest.existsSync()) {
    throw ArgumentError(
      '$packageDir is not a Dart package: it has no pubspec.yaml.',
    );
  }
  // The analyzer names each file by its real path, so the package is named by its real path too.
  final root = Directory(packageDir).resolveSymbolicLinksSync();
  final lib = p.join(root, 'lib');
  final pubspec = loadYaml(manifest.readAsStringSync()) as YamlMap;
  final name = pubspec['name'] as String;
  final session = AnalysisContextCollection(
    includedPaths: [lib],
  ).contextFor(lib).currentSession;
  final entries =
      Directory(lib)
          .listSync()
          .whereType<File>()
          .map((file) => file.path)
          .where((path) => path.endsWith('.dart'))
          .toList()
        ..sort();

  final declarations = <String, Map<String, Object?>>{};
  Map<String, Object?>? palettes;
  for (final entry in entries) {
    final result = await session.getResolvedLibrary(entry);
    // A part of another library exports nothing by itself.
    if (result is! ResolvedLibraryResult) continue;
    final uri =
        'package:$name/${p.posix.joinAll(p.split(p.relative(entry, from: lib)))}';
    final names = result.element.exportNamespace.definedNames2;
    for (final exported in names.keys.toList()..sort()) {
      // A variable that can be set is exported a second time, as `name=`.
      if (exported.endsWith('=')) continue;
      final element = names[exported]!;
      final file = _fileOf(element, lib);
      final declaration = declarations.putIfAbsent(
        '$file#$exported',
        () => _describe(exported, element, file),
      );
      (declaration['libraries'] as List<String>).add(uri);
      if (element is ClassElement && exported == colors) {
        palettes ??= _palettes(element);
      }
    }
  }
  // A catalogue without its colours would look complete, so a class that is gone is not passed over.
  if (colors != null && palettes == null) {
    throw ArgumentError('No library of $name exports a class called $colors.');
  }
  return {
    'schema': apiSchema,
    'package': name,
    'version': '${pubspec['version']}',
    'declarations': declarations.values.toList(),
    'palettes': ?palettes,
  };
}

/// The file that declares [element], relative to `lib/`, or its URI when another package does.
String _fileOf(Element element, String lib) {
  final source = element.firstFragment.libraryFragment?.source;
  if (source == null) return '';
  if (!p.isWithin(lib, source.fullName)) return '${source.uri}';
  return p.posix.joinAll(p.split(p.relative(source.fullName, from: lib)));
}

Map<String, Object?> _describe(String name, Element element, String file) {
  final doc = _doc(element.documentationComment);
  return {
    'name': name,
    'kind': _kindOf(element),
    'file': file,
    'libraries': <String>[],
    'doc': ?doc,
    if (element.metadata.hasDeprecated) 'deprecated': true,
    ...switch (element) {
      ClassElement() => {
        'widget': element.allSupertypes.any(
          (type) => type.element.name == _widget,
        ),
        if (element.isAbstract) 'abstract': true,
        'constructors': [
          for (final constructor in element.constructors)
            if (constructor.isPublic) _constructor(constructor),
        ],
        // `RefractionDialog.show(context: …)`: some components are called, not built.
        if (element.methods.any(_isPublicStatic))
          'statics': [
            for (final method in element.methods)
              if (_isPublicStatic(method)) _static(method),
          ],
      },
      EnumElement() => {
        'values': [
          for (final constant in element.constants)
            {
              'name': constant.name,
              'doc': ?_doc(constant.documentationComment),
            },
        ],
      },
      ExtensionElement() => {
        'on': element.extendedType.getDisplayString(),
        'members': [
          for (final getter in element.getters)
            if (getter.isPublic)
              {
                'name': getter.name,
                'type': getter.returnType.getDisplayString(),
              },
          for (final method in element.methods)
            if (method.isPublic)
              {'name': method.name, 'type': method.type.getDisplayString()},
        ],
      },
      TypeAliasElement() => {'type': element.aliasedType.getDisplayString()},
      TopLevelFunctionElement() => {'type': element.type.getDisplayString()},
      GetterElement() => {'type': element.returnType.getDisplayString()},
      _ => const <String, Object?>{},
    },
  };
}

String _kindOf(Element element) => switch (element) {
  ClassElement() => 'class',
  EnumElement() => 'enum',
  MixinElement() => 'mixin',
  ExtensionElement() => 'extension',
  ExtensionTypeElement() => 'extension type',
  TypeAliasElement() => 'typedef',
  TopLevelFunctionElement() => 'function',
  GetterElement() => 'variable',
  _ => 'other',
};

Map<String, Object?> _constructor(ConstructorElement constructor) {
  // The unnamed constructor is called `new`.
  final name = constructor.name == 'new' ? '' : constructor.name ?? '';
  return {
    'name': name,
    if (constructor.isConst) 'const': true,
    if (constructor.isFactory) 'factory': true,
    'doc': ?_doc(constructor.documentationComment),
    if (constructor.metadata.hasDeprecated) 'deprecated': true,
    'params': [
      for (final parameter in constructor.formalParameters)
        if (parameter.name != _key) _parameter(parameter),
    ],
  };
}

bool _isPublicStatic(MethodElement method) =>
    method.isStatic && method.isPublic;

Map<String, Object?> _static(MethodElement method) {
  return {
    'name': method.name,
    'returns': method.returnType.getDisplayString(),
    'doc': ?_doc(method.documentationComment),
    if (method.metadata.hasDeprecated) 'deprecated': true,
    'params': [
      for (final parameter in method.formalParameters) _parameter(parameter),
    ],
  };
}

Map<String, Object?> _parameter(FormalParameterElement parameter) {
  return {
    'name': parameter.name,
    'type': parameter.type.getDisplayString(),
    'required': parameter.isRequired,
    'named': parameter.isNamed,
    'default': ?parameter.defaultValueCode,
    'doc': ?_doc(_parameterDoc(parameter)),
    if (parameter.metadata.hasDeprecated) 'deprecated': true,
  };
}

/// `this.label` is documented where the field is, and `super.label` where the class above documents it.
String? _parameterDoc(FormalParameterElement parameter) => switch (parameter) {
  FieldFormalParameterElement(:final field?) => field.documentationComment,
  SuperFormalParameterElement(:final superConstructorParameter?) =>
    _parameterDoc(superConstructorParameter),
  _ => parameter.documentationComment,
};

/// A comment without its `///`, or `null` when there is none.
String? _doc(String? comment) {
  if (comment == null) return null;
  final lines = comment
      .split('\n')
      .map(
        (line) =>
            line.trim().replaceFirst(RegExp(r'^(///|/\*\*|\*/|\*) ?'), ''),
      );
  final text = lines.join('\n').trim();
  return text.isEmpty ? null : text;
}

/// The constant instances of a palette class: each colour field of each, as `#rrggbb`.
Map<String, Object?> _palettes(ClassElement element) {
  final fields = element.fields
      .where((field) => !field.isStatic && field.isPublic)
      .toList();
  final instances = <String, Map<String, String>>{};
  for (final constant in element.fields.where(
    (field) => field.isStatic && field.isConst && field.isPublic,
  )) {
    final value = constant.computeConstantValue();
    if (value == null || value.type?.element != element) continue;
    instances[constant.name!] = {
      for (final field in fields)
        field.name!: ?_hex(value.getField(field.name!)),
    };
  }
  final named = instances.values.expand((instance) => instance.keys).toSet();
  return {
    'class': element.name,
    'fields': [
      for (final field in fields)
        if (named.contains(field.name))
          {'name': field.name, 'doc': ?_doc(field.documentationComment)},
    ],
    'instances': instances,
  };
}

/// A constant colour as `#rrggbb`, with two more digits when it is not opaque.
String? _hex(DartObject? color) {
  if (color == null || color.isNull) return null;
  String two(int byte) => (byte & 0xff).toRadixString(16).padLeft(2, '0');
  // Flutter before 3.27 kept one 32-bit number, alpha first.
  final argb = color.getField('value')?.toIntValue();
  if (argb != null) {
    final alpha = argb >> 24 & 0xff;
    return '#${two(argb >> 16)}${two(argb >> 8)}${two(argb)}${alpha == 0xff ? '' : two(alpha)}';
  }
  final channels = [
    for (final channel in ['r', 'g', 'b', 'a'])
      color.getField(channel)?.toDoubleValue(),
  ];
  if (channels.contains(null)) return null;
  final [r, g, b, a] = channels
      .map((channel) => (channel! * 255).round())
      .toList();
  return '#${two(r)}${two(g)}${two(b)}${a == 0xff ? '' : two(a)}';
}
