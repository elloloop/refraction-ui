import 'dart:async';
import 'dart:js_interop';

import 'link_address.dart';

LinkBrowser? platformLinkBrowser() => const _Page();

@JS('window')
external _Window get _window;

extension type _Window(JSObject _) implements JSObject {
  /// The listener of the links. A hot restart keeps the page, so it is here for
  /// the next run to take off.
  external JSFunction? refractionLinkClick;

  external void addEventListener(
    String type,
    JSFunction listener,
    bool capture,
  );
  external void removeEventListener(
    String type,
    JSFunction listener,
    bool capture,
  );
  external void open(String url, String target, String features);
  external _Location get location;
}

extension type _Location(JSObject _) implements JSObject {
  external void assign(String url);
}

extension type _Click(JSObject _) implements JSObject {
  external int get button;
  external JSArray<_Target> composedPath();
  external void preventDefault();
  external void stopPropagation();
}

extension type _Target(JSObject _) implements JSObject {
  external _Target? closest(String selector);
}

/// The middle button's press arrives as `auxclick`, every other as `click`.
const _presses = ['click', 'auxclick'];

/// The button of a right press, whose menu stays the browser's.
const _secondary = 2;

bool _holding = false;

/// Whether a key pressed a link in the task that is running: a click that the
/// browser makes of that key arrives before the next one.
bool _keyed = false;

class _Page implements LinkBrowser {
  const _Page();

  @override
  void follow(Uri address, {required bool newTab}) => newTab
      ? _window.open('$address', '_blank', 'noopener,noreferrer')
      : _window.location.assign('$address');

  @override
  void holdClicks() {
    if (_holding) return;
    _holding = true;
    final old = _window.refractionLinkClick;
    final listener = ((_Click event) {
      if (event.button == _secondary) return;
      // The first of the path is what was pressed, also inside a shadow tree.
      final link = event.composedPath().toDart.first.closest(
        'a[flt-semantics-identifier="$linkIdentifier"]',
      );
      if (link == null) return;
      event.preventDefault();
      // The key has pressed it: the app must not hear of the click.
      if (_keyed) event.stopPropagation();
    }).toJS;
    for (final type in _presses) {
      if (old != null) _window.removeEventListener(type, old, true);
      _window.addEventListener(type, listener, true);
    }
    _window.refractionLinkClick = listener;
  }

  @override
  void pressedByKey() {
    _keyed = true;
    Timer.run(() => _keyed = false);
  }
}
