/// Lets scripts/parity/compare.mjs drive the parity app in a browser, through `window.parityShow` and
/// `window.parityMeasure`.
library;

import 'dart:js_interop';

import 'package:flutter/widgets.dart';

import 'parity.dart';

@JS('parityShow')
external set _show(JSFunction value);
@JS('parityMeasure')
external set _measure(JSFunction value);
@JS('document.documentElement.setAttribute')
external void _setAttribute(String name, String value);

Future<void> attachParityBridge(ParityStage stage) async {
  _show = (String component, String example, String theme) {
    return stage.show(component, example, theme);
  }.toJS;
  _measure = (() => stage.measure()).toJS;
  WidgetsBinding.instance.addPostFrameCallback(
    (_) => _setAttribute('data-ready', 'true'),
  );
}
