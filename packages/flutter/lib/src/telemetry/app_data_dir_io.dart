/// Where this app may keep a small file of its own on `dart:io` targets,
/// found without a plugin.
library;

import 'dart:io';

/// Replaces the platform's place with a folder of the test's own.
Directory? debugAppDataRoot;

/// The per-user, per-app data folder for [os] (`Platform.operatingSystem`),
/// or null when the environment does not say where it is.
///
/// [temp] is the system temporary folder: a sandboxed mobile app's lies inside
/// the app's own folder. [executable] names the app on a desktop, where one
/// data folder is shared by every program.
String? appDataPath({
  required String os,
  required Map<String, String> environment,
  required String temp,
  required String executable,
}) {
  final container = temp.replaceFirst(RegExp(r'[/\\]+$'), '');
  final cut = container.lastIndexOf(RegExp(r'[/\\]'));
  final parent = cut > 0 ? container.substring(0, cut) : null;
  final app = executable
      .split(RegExp(r'[/\\]'))
      .last
      .replaceFirst(RegExp(r'\.exe$', caseSensitive: false), '');
  final home = environment['HOME'];
  String? under(String? root) =>
      root == null || root.isEmpty ? null : '$root/$app';
  return switch (os) {
    // The temporary folder is the app's cache, emptied by updates.
    'android' => parent == null ? null : '$parent/files',
    'ios' => parent == null ? null : '$parent/Library/Application Support',
    'macos' => under(home == null ? null : '$home/Library/Application Support'),
    'windows' => under(environment['LOCALAPPDATA']),
    'linux' => under(
      environment['XDG_DATA_HOME'] ??
          (home == null ? null : '$home/.local/share'),
    ),
    _ => null,
  };
}

/// The folder [name] of this app's data; the temporary folder where the
/// platform names no better place.
Directory appDataDirectory(String name) {
  final root =
      debugAppDataRoot?.path ??
      appDataPath(
        os: Platform.operatingSystem,
        environment: Platform.environment,
        temp: Directory.systemTemp.path,
        executable: Platform.resolvedExecutable,
      ) ??
      Directory.systemTemp.path;
  return Directory('$root/$name');
}

/// Writes [text] to [file] so that a reader finds the old text or the new,
/// never a part.
void replaceFile(File file, String text) {
  file.parent.createSync(recursive: true);
  final next = File('${file.path}.tmp')..writeAsStringSync(text);
  next.renameSync(file.path);
}
