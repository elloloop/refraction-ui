/// Default persistent storage for dart:io targets (Android, iOS, macOS,
/// Windows, Linux). One JSON file in the app's own data folder holds the
/// analytics keys (anonymousId, session), without a plugin. Every user of the
/// file shares one store, so no write undoes another's.
library;

import 'dart:convert';
import 'dart:io';

import '../telemetry/app_data_dir_io.dart';
import 'types.dart';

class _FileStorage implements AnalyticsStorage {
  _FileStorage(this._file) {
    _load();
  }

  final File _file;
  final Map<String, String> _cache = {};

  void _load() {
    try {
      if (_file.existsSync()) {
        final raw = _file.readAsStringSync();
        if (raw.isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is Map) {
            decoded.forEach((k, v) {
              if (v is String) _cache['$k'] = v;
            });
          }
        }
      }
    } catch (_) {
      // Corrupt / unreadable — treat as empty.
    }
  }

  void _persist() {
    try {
      replaceFile(_file, jsonEncode(_cache));
    } catch (_) {
      // Read-only FS / quota — degrade silently (in-memory cache still works).
    }
  }

  @override
  String? get(String key) => _cache[key];

  @override
  void set(String key, String value) {
    _cache[key] = value;
    _persist();
  }

  @override
  void remove(String key) {
    _cache.remove(key);
    _persist();
  }
}

final Map<String, _FileStorage> _stores = {};

AnalyticsStorage? createPlatformStorage() {
  try {
    final folder = appDataDirectory('refraction_ui_analytics');
    final path = '${folder.path}/store.json';
    return _stores.putIfAbsent(path, () => _FileStorage(File(path)));
  } catch (_) {
    return null;
  }
}
