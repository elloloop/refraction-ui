// Every app that uses a component of this package has to build whatever it
// brings along. A Flutter plugin or a build hook in it, however deep, asks for a
// compiler on each build machine, so such a part is a package of its own.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('brings no plugin and no build hook to an app', () {
    Map<String, dynamic> read(Uri file) =>
        jsonDecode(File.fromUri(file).readAsStringSync());
    final tool = Directory.current.uri.resolve('.dart_tool/');
    final config = tool.resolve('package_config.json');
    final roots = {
      for (final package in read(config)['packages'] as List)
        package['name'] as String: config.resolve('${package['rootUri']}/'),
    };
    final dependencies = {
      for (final package
          in read(tool.resolve('package_graph.json'))['packages'] as List)
        package['name'] as String: (package['dependencies'] as List)
            .cast<String>(),
    };

    // What an app gets: not the dev_dependencies.
    final reached = <String>{};
    final open = ['refraction_ui'];
    while (open.isNotEmpty) {
      final name = open.removeLast();
      if (reached.add(name)) open.addAll(dependencies[name]!);
    }
    expect(reached, containsAll(['flutter', 'flutter_svg', 'vector_graphics']));

    final plugin = RegExp(
      r'^flutter:\n(?:(?: .*)?\n)*?  plugin:',
      multiLine: true,
    );
    final native = [
      for (final name in reached)
        if (plugin.hasMatch(
              File.fromUri(
                roots[name]!.resolve('pubspec.yaml'),
              ).readAsStringSync().replaceAll('\r\n', '\n'),
            ) ||
            Directory.fromUri(roots[name]!.resolve('hook/')).existsSync())
          name,
    ];
    expect(native, isEmpty);
  });
}
