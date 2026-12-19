import 'dart:io';
import 'dart:isolate';

/// `dart run refraction_ui:refraction …` starts the `refraction` command that this
/// version of the package brings, with this version's catalogue. The command is the
/// one the web packages have, and runs on Node.js.
Future<void> main(List<String> arguments) async {
  final library = await Isolate.resolvePackageUri(
    Uri.parse('package:refraction_ui/refraction_ui.dart'),
  );
  final package = File.fromUri(library!).parent.parent;
  final command = File('${package.path}/cli/refraction.js');
  if (!command.existsSync()) {
    stderr.writeln('error: This copy of refraction_ui has no command in it.');
    stderr.writeln(
      'It is built into the package when a version is published, so depend on a version from pub.dev.',
    );
    exitCode = 2;
    return;
  }
  final Process process;
  try {
    process = await Process.start('node', [
      command.path,
      ...arguments,
    ], mode: ProcessStartMode.inheritStdio);
  } on ProcessException {
    stderr.writeln(
      'error: The refraction command runs on Node.js, and `node` was not found.',
    );
    stderr.writeln(
      'Install Node.js 22 or newer from https://nodejs.org and run this again.',
    );
    exitCode = 2;
    return;
  }
  exitCode = await process.exitCode;
}
