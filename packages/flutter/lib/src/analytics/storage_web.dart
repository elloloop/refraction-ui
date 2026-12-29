/// Default persistent storage for Flutter web: `localStorage`, else a cookie,
/// as the web library chooses. With neither, the resolver keeps values in
/// memory.
library;

import 'dart:js_interop';

import 'types.dart';

const int _cookieMaxAgeSeconds = 60 * 60 * 24 * 365;

@JS('localStorage')
external _Storage? get _localStorage;

extension type _Storage._(JSObject _) implements JSObject {
  external String? getItem(String key);
  external void setItem(String key, String value);
  external void removeItem(String key);
}

@JS('document')
external _Document? get _document;

extension type _Document._(JSObject _) implements JSObject {
  external String? get cookie;
  external set cookie(String? value);
}

class _LocalStorage implements AnalyticsStorage {
  _LocalStorage(this._storage);

  final _Storage _storage;

  @override
  String? get(String key) {
    try {
      return _storage.getItem(key);
    } catch (_) {
      return null;
    }
  }

  @override
  void set(String key, String value) {
    try {
      _storage.setItem(key, value);
    } catch (_) {
      // Quota or disabled: the value lasts only as long as the engine's copy.
    }
  }

  @override
  void remove(String key) {
    try {
      _storage.removeItem(key);
    } catch (_) {
      // Disabled: there is nothing stored to remove.
    }
  }
}

class _CookieStorage implements AnalyticsStorage {
  _CookieStorage(this._document);

  final _Document _document;

  @override
  String? get(String key) {
    final target = '${Uri.encodeComponent(key)}=';
    for (final part in (_document.cookie ?? '').split(';')) {
      final cookie = part.trim();
      if (cookie.startsWith(target)) {
        return Uri.decodeComponent(cookie.substring(target.length));
      }
    }
    return null;
  }

  void _write(String key, String value, int maxAge) {
    _document.cookie =
        '${Uri.encodeComponent(key)}=${Uri.encodeComponent(value)}; '
        'path=/; max-age=$maxAge; SameSite=Lax';
  }

  @override
  void set(String key, String value) =>
      _write(key, value, _cookieMaxAgeSeconds);

  @override
  void remove(String key) => _write(key, '', 0);
}

AnalyticsStorage? createPlatformStorage() {
  // A sandboxed page throws as soon as either one is read, and a private
  // window may throw on write.
  try {
    final storage = _localStorage;
    if (storage != null) {
      const probe = '__rfx_a_probe__';
      storage.setItem(probe, '1');
      storage.removeItem(probe);
      return _LocalStorage(storage);
    }
  } catch (_) {
    // Try the cookie.
  }
  try {
    final document = _document;
    if (document?.cookie != null) return _CookieStorage(document!);
  } catch (_) {
    // Neither: memory.
  }
  return null;
}
