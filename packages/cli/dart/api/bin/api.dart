import 'dart:convert';
import 'dart:io';

import 'package:refraction_api/api.dart';

/// `dart run bin/api.dart <package folder> [--colors <class>]` prints the package's API as JSON.
Future<void> main(List<String> args) async {
  final colors = args.indexOf('--colors');
  final folders = [
    for (var i = 0; i < args.length; i++)
      if (i != colors && i != colors + 1 || colors < 0) args[i],
  ];
  if (folders.length != 1 || (colors >= 0 && colors + 1 >= args.length)) {
    stderr.writeln('usage: api <package folder> [--colors <class>]');
    exitCode = 64;
    return;
  }
  try {
    final api = await describePackage(
      folders.single,
      colors: colors < 0 ? null : args[colors + 1],
    );
    stdout.writeln(jsonEncode(api));
  } on ArgumentError catch (error) {
    stderr.writeln('error: ${error.message}');
    exitCode = 64;
  }
}
