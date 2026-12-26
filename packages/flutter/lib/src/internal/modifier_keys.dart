import 'package:flutter/services.dart';

/// Whether a key is held that makes a shortcut of the next one. An arrow key is
/// then for the app, the browser or the system, and not for a component.
bool shortcutModifierHeld() {
  final keyboard = HardwareKeyboard.instance;
  return keyboard.isControlPressed ||
      keyboard.isMetaPressed ||
      keyboard.isAltPressed;
}
