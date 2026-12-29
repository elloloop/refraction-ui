import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'key_display.dart';

/// The keys of a [shortcut] in one string: `Alt+N` is Alt and N.
List<String> keysOfShortcut(String shortcut) => [
  for (final key in shortcut.split('+')) key.trim(),
];

/// The [keys] as a screen reader says them, as in "Control Shift N".
String spokenShortcut(List<String> keys, {required bool apple}) => [
  for (final key in keys) keyName(keyOf(key, apple: apple), apple: apple),
].join(' ');

/// Whether [event] presses [keys] together, with exactly the modifiers that
/// are among them.
///
/// `Mod` is Command on an [apple] keyboard and Ctrl on any other. A sign such
/// as `?` needs no `Shift` among the keys, because the keyboard decides
/// whether it takes one.
bool pressesShortcut(KeyEvent event, List<String> keys, {required bool apple}) {
  if (keys.isEmpty || event is KeyUpEvent) return false;
  final resolved = [for (final key in keys) keyOf(key, apple: apple)];
  final alt = resolved.contains('Alt');
  final control = resolved.contains('Ctrl');
  final meta = resolved.contains('Meta');
  final key = resolved.where((key) => !_modifiers.contains(key)).firstOrNull;

  final keyboard = HardwareKeyboard.instance;
  if (keyboard.isAltPressed != alt ||
      keyboard.isControlPressed != control ||
      keyboard.isMetaPressed != meta) {
    return false;
  }
  if (keyboard.isShiftPressed != resolved.contains('Shift') &&
      !(keyboard.isShiftPressed && _isSign(key))) {
    return false;
  }
  if (key == null) return true;
  // What writes or moves in a text belongs to the field that it is pressed in.
  if ((key.length == 1 || _textKeys.contains(key)) &&
      !alt &&
      !control &&
      !meta &&
      _isTyping()) {
    return false;
  }
  return _keyOfEvent(event) == key ||
      // Option writes another character on an Apple keyboard, as in ⌥N, so
      // the place of the key counts there too.
      (alt && event.physicalKey == _placeOf(key));
}

/// Calls [listener] for each key that nothing in the focus tree has acted on,
/// until [ignoreKeys]. Of all listeners the first one that returns true, the
/// oldest first, is the only one that acts.
void listenForKeys(bool Function(KeyEvent event) listener) {
  if (_listeners.isEmpty) {
    FocusManager.instance.addEarlyKeyEventHandler(_onTraversalKey);
    FocusManager.instance.addLateKeyEventHandler(_onKey);
  }
  _listeners.add(listener);
}

/// Ends what [listenForKeys] began.
void ignoreKeys(bool Function(KeyEvent event) listener) {
  _listeners.remove(listener);
  if (_listeners.isEmpty) {
    FocusManager.instance.removeEarlyKeyEventHandler(_onTraversalKey);
    FocusManager.instance.removeLateKeyEventHandler(_onKey);
  }
}

final _listeners = <bool Function(KeyEvent event)>{};

KeyEventResult _onKey(KeyEvent event) =>
    _listeners.toList().any((listener) => listener(event))
    ? KeyEventResult.handled
    : KeyEventResult.ignored;

/// An app takes the arrows and Tab to move the focus before the late handlers
/// hear of them. While no control has the focus there is nothing to move in, so
/// a listener gets them first.
KeyEventResult _onTraversalKey(KeyEvent event) {
  final focus = FocusManager.instance.primaryFocus;
  final keyboard = HardwareKeyboard.instance;
  if (!_traversalKeys.contains(event.logicalKey) ||
      (focus != null && focus is! FocusScopeNode) ||
      keyboard.isAltPressed ||
      keyboard.isControlPressed ||
      keyboard.isMetaPressed) {
    return KeyEventResult.ignored;
  }
  return _onKey(event);
}

final _traversalKeys = {
  LogicalKeyboardKey.arrowUp,
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.arrowLeft,
  LogicalKeyboardKey.arrowRight,
  LogicalKeyboardKey.tab,
};

const _modifiers = {'Ctrl', 'Alt', 'Shift', 'Meta'};

/// The keys that write, move or take away text, besides letters and signs.
const _textKeys = {
  'Enter',
  'Tab',
  'Backspace',
  'Delete',
  'Home',
  'End',
  'ArrowUp',
  'ArrowDown',
  'ArrowLeft',
  'ArrowRight',
};

/// A character without upper and lower case, such as `?`.
bool _isSign(String? key) =>
    key != null &&
    key.length == 1 &&
    key != ' ' &&
    key.toLowerCase() == key.toUpperCase();

bool _isTyping() =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>() !=
    null;

/// One character that says which key it is. With Ctrl a key types a control
/// character, and Apple gives each arrow one for private use.
final _readable = RegExp(r'^[^\s\x00-\x1F\x7F\uE000-\uF8FF]$');

/// The key of [event] as [keyOf] writes it.
String _keyOfEvent(KeyEvent event) {
  final typed = event.character;
  if (typed != null && _readable.hasMatch(typed)) return typed.toUpperCase();
  final label = event.logicalKey.keyLabel;
  if (label.length == 1) return label.toUpperCase();
  // "Arrow Up" is ArrowUp, and there are two Enter keys.
  final name = label.replaceAll(' ', '');
  return name == 'NumpadEnter' ? 'Enter' : name;
}

/// Where a letter or a digit is on the keyboard.
PhysicalKeyboardKey? _placeOf(String key) {
  if (RegExp(r'^[A-Z]$').hasMatch(key)) {
    return PhysicalKeyboardKey(
      PhysicalKeyboardKey.keyA.usbHidUsage + key.codeUnitAt(0) - 0x41,
    );
  }
  if (!RegExp(r'^[0-9]$').hasMatch(key)) return null;
  // The digits go from 1 to 0.
  return PhysicalKeyboardKey(
    PhysicalKeyboardKey.digit1.usbHidUsage + (int.parse(key) + 9) % 10,
  );
}
