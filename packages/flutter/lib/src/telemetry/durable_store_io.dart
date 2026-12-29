/// Durable store for `dart:io` targets (Android, iOS, macOS, Windows, Linux).
///
/// One file per key in the app's own data folder, so the offline queue
/// survives restarts without a plugin.
library;

import 'dart:io';

import 'app_data_dir_io.dart';
import 'durable_store.dart';

class _FileDurableStore implements DurableStore {
  _FileDurableStore(this._dir);

  final Directory _dir;

  File _fileFor(String key) {
    final safe = key.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    return File('${_dir.path}/$safe.ndjson');
  }

  @override
  String? read(String key) {
    try {
      final f = _fileFor(key);
      if (!f.existsSync()) return null;
      final raw = f.readAsStringSync();
      return raw.isEmpty ? null : raw;
    } catch (_) {
      return null;
    }
  }

  @override
  void write(String key, String value) {
    try {
      replaceFile(_fileFor(key), value);
    } catch (_) {
      // Read-only FS / quota — degrade silently.
    }
  }

  @override
  void remove(String key) {
    try {
      final f = _fileFor(key);
      if (f.existsSync()) f.deleteSync();
    } catch (_) {
      // ignore
    }
  }
}

DurableStore? createPlatformDurableStore() {
  try {
    return _FileDurableStore(appDataDirectory('refraction_ui_telemetry'));
  } catch (_) {
    return null;
  }
}
