/// The browser page an event happened on.
library;

import 'dart:js_interop';

import 'types.dart';

@JS('window.location')
external _Location? get _location;

extension type _Location._(JSObject _) implements JSObject {
  external String get pathname;
  external String get href;
  external String get search;
}

@JS('document')
external _Document? get _document;

extension type _Document._(JSObject _) implements JSObject {
  external String get title;
  external String get referrer;
}

AnalyticsPage? readPage() {
  final location = _location;
  final document = _document;
  if (location == null && document == null) return null;
  return AnalyticsPage(
    path: location?.pathname,
    url: location?.href,
    search: location?.search,
    title: document?.title,
    referrer: document?.referrer,
  );
}
