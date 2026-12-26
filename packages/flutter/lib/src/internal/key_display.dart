/// What Apple prints on each key.
const Map<String, String> appleKeyDisplay = {
  'Ctrl': '\u2303',
  'Control': '\u2303',
  'Alt': '\u2325',
  'Shift': '\u21E7',
  'Meta': '\u2318',
  'Cmd': '\u2318',
  'Command': '\u2318',
  'Enter': '\u21B5',
  'Backspace': '\u232B',
  'Delete': '\u2326',
  'Escape': '\u238B',
  'ArrowUp': '\u2191',
  'ArrowDown': '\u2193',
  'ArrowLeft': '\u2190',
  'ArrowRight': '\u2192',
  'Tab': '\u21E5',
  ' ': '\u2423',
};

/// What every other keyboard prints on each key.
const Map<String, String> otherKeyDisplay = {
  'Ctrl': 'Ctrl',
  'Control': 'Ctrl',
  'Alt': 'Alt',
  'Shift': 'Shift',
  'Meta': 'Win',
  'Cmd': 'Win',
  'Command': 'Win',
  'Enter': '\u21B5',
  'Backspace': '\u232B',
  'Delete': 'Del',
  'Escape': 'Esc',
  'ArrowUp': '\u2191',
  'ArrowDown': '\u2193',
  'ArrowLeft': '\u2190',
  'ArrowRight': '\u2192',
  'Tab': 'Tab',
  ' ': 'Space',
};

const Map<String, String> _aliases = {
  'cmd': 'Meta',
  'command': 'Meta',
  'meta': 'Meta',
  'ctrl': 'Ctrl',
  'control': 'Ctrl',
  'alt': 'Alt',
  'option': 'Alt',
  'opt': 'Alt',
  'shift': 'Shift',
  'enter': 'Enter',
  'return': 'Enter',
  'backspace': 'Backspace',
  'delete': 'Delete',
  'del': 'Delete',
  'escape': 'Escape',
  'esc': 'Escape',
  'tab': 'Tab',
  'space': ' ',
  'arrowup': 'ArrowUp',
  'arrowdown': 'ArrowDown',
  'arrowleft': 'ArrowLeft',
  'arrowright': 'ArrowRight',
};

/// The keys whose name is not how the key is written above.
const Map<String, String> _names = {
  'Ctrl': 'Control',
  'Meta': 'Windows',
  ' ': 'Space',
  'ArrowUp': 'Up Arrow',
  'ArrowDown': 'Down Arrow',
  'ArrowLeft': 'Left Arrow',
  'ArrowRight': 'Right Arrow',
};

/// The keys that Apple names in its own way.
const Map<String, String> _appleNames = {
  'Meta': 'Command',
  'Ctrl': 'Control',
  'Alt': 'Option',
  'Enter': 'Return',
  'Backspace': 'Delete',
  'Delete': 'Forward Delete',
};

/// The key that [word] writes: `cmd` is `Meta`, `mod` is the main modifier of
/// the keyboard, and a letter is its capital.
String keyOf(String word, {required bool apple}) {
  final trimmed = word.trim();
  // The space key may be written as the space that it types.
  if (trimmed.isEmpty) return ' ';
  final lower = trimmed.toLowerCase();
  if (lower == 'mod') return apple ? 'Meta' : 'Ctrl';
  return _aliases[lower] ??
      (trimmed.length == 1 ? trimmed.toUpperCase() : trimmed);
}

/// What the [key] of [keyOf] is called out loud.
String keyName(String key, {required bool apple}) =>
    (apple ? _appleNames[key] : null) ?? _names[key] ?? key;
