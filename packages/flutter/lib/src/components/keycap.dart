import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import '../internal/key_display.dart';
import '../theme/refraction_theme.dart';

/// Whose keyboard a [RefractionKeyLegend] is printed for.
enum RefractionKeyPlatform {
  /// Apple: ⌥ Option, ⌘ Command.
  apple,

  /// Every other keyboard: Alt, Ctrl.
  other;

  /// The one that the app runs on.
  static RefractionKeyPlatform get current => switch (defaultTargetPlatform) {
    TargetPlatform.macOS || TargetPlatform.iOS => apple,
    _ => other,
  };
}

/// Which key of a pair, such as the two Shift keys.
enum RefractionKeySide {
  /// The one on the left.
  left('Left'),

  /// The one on the right.
  right('Right');

  const RefractionKeySide(this._word);
  final String _word;
}

/// What a [RefractionKeyLegend] prints.
enum RefractionKeyLegendShow {
  /// The sign on the key (⌥), or the word where it has none.
  glyph,

  /// The word (Option).
  word,

  /// The sign and the word (⌥ Option).
  both,
}

/// How large a [RefractionKeycap] is.
enum RefractionKeycapSize {
  /// 20 high, for running text.
  sm(20, 4, 12),

  /// 24 high.
  md(24, 6, 14),

  /// 32 high.
  lg(32, 8, 16);

  const RefractionKeycapSize(this._side, this._padding, this._fontSize);
  final double _side;
  final double _padding;
  final double _fontSize;
}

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

/// What is printed on a key: a sign, a word or an icon.
///
/// A screen reader hears the name of the key ("Right Option"), never its sign.
///
/// See also:
///
///  * [RefractionKeycap], the key around it.
///  * [RefractionKeyboardShortcut], a whole shortcut in a menu.
class RefractionKeyLegend extends StatelessWidget {
  /// The key: `Alt`, `Option`, `Shift`, `Enter`, `K`. `Mod` is Command on an
  /// Apple keyboard and Ctrl on any other. Any other word is printed as it is.
  final String word;

  /// Drawn in place of the sign or the word; [word] still names the key.
  final Widget? icon;

  /// Which key of a pair.
  final RefractionKeySide? side;

  /// Whether to print the sign, the word or both.
  final RefractionKeyLegendShow show;

  /// Whose keyboard it is printed for, by default the one the app runs on.
  final RefractionKeyPlatform? platform;

  /// Creates what is printed on the key [word].
  const RefractionKeyLegend(
    this.word, {
    super.key,
    this.icon,
    this.side,
    this.show = RefractionKeyLegendShow.glyph,
    this.platform,
  });

  static String _keyOf(String word, bool apple) {
    final trimmed = word.trim();
    // The space key may be written as the space that it types.
    if (trimmed.isEmpty) return ' ';
    final lower = trimmed.toLowerCase();
    if (lower == 'mod') return apple ? 'Meta' : 'Ctrl';
    return _aliases[lower] ??
        (trimmed.length == 1 ? trimmed.toUpperCase() : trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final apple =
        (platform ?? RefractionKeyPlatform.current) ==
        RefractionKeyPlatform.apple;
    final key = _keyOf(word, apple);
    final name = (apple ? _appleNames[key] : null) ?? _names[key] ?? key;
    final glyph = (apple ? appleKeyDisplay : otherKeyDisplay)[key] ?? name;
    final text = switch (show) {
      RefractionKeyLegendShow.glyph => glyph,
      RefractionKeyLegendShow.word => name,
      // "Esc Escape" would say one word twice: only a sign goes beside a word.
      RefractionKeyLegendShow.both =>
        glyph.length == 1 && glyph != name ? '$glyph $name' : name,
    };

    final theme = context.refractionTheme;
    final side = this.side;
    return Semantics(
      label: side == null ? name : '${side._word} $name',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (side != null)
            Text(
              side._word,
              style: TextStyle(
                fontFamily: theme.resolvedTypography.fontBody,
                fontWeight: FontWeight.w400,
                color: theme.colors.mutedForeground,
              ),
            ),
          icon ?? Text(text),
        ],
      ),
    );
  }
}

/// A key as it is on a keyboard, for a shortcut in a sentence or a lesson.
///
/// It shows a key and does nothing itself. [pressed] flattens the key and
/// moves it down; [highlighted] puts a ring around it. Neither depends on
/// colour alone.
///
/// ```dart
/// RefractionKeycap(legend: RefractionKeyLegend('Mod'))
/// ```
class RefractionKeycap extends StatelessWidget {
  /// What is printed on the key, normally a [RefractionKeyLegend].
  final Widget legend;

  /// How large the key is.
  final RefractionKeycapSize size;

  /// Whether the key is held down.
  final bool pressed;

  /// Whether the key stands out, such as the one to press next.
  final bool highlighted;

  /// The least width, for a wide key such as Space.
  final double? minWidth;

  /// What a screen reader says in place of the [legend].
  final String? semanticLabel;

  /// Creates a key.
  const RefractionKeycap({
    super.key,
    required this.legend,
    this.size = RefractionKeycapSize.md,
    this.pressed = false,
    this.highlighted = false,
    this.minWidth,
    this.semanticLabel,
  }) : assert(minWidth == null || minWidth >= 0, 'minWidth must not be < 0');

  static const Duration _pressTime = Duration(milliseconds: 100);

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final line = BorderSide(
      color: highlighted ? colors.primary : colors.border,
    );
    final color = highlighted ? colors.accentForeground : colors.foreground;

    final key = AnimatedContainer(
      duration: MediaQuery.maybeDisableAnimationsOf(context) ?? false
          ? Duration.zero
          : _pressTime,
      constraints: BoxConstraints(
        minHeight: size._side,
        minWidth: minWidth ?? size._side,
      ),
      padding: EdgeInsets.symmetric(horizontal: size._padding),
      transform: Matrix4.translationValues(0, pressed ? 1 : 0, 0),
      decoration: BoxDecoration(
        color: highlighted
            ? colors.accent
            : pressed
            ? colors.muted
            : colors.background,
        borderRadius: BorderRadius.circular(theme.radiusSm),
        // The thick lower edge is the front of the key; pressing hides it.
        border: Border(
          top: line,
          left: line,
          right: line,
          bottom: pressed ? line : line.copyWith(width: 2),
        ),
        boxShadow: [
          if (highlighted) ...[
            BoxShadow(color: colors.primary, spreadRadius: 3),
            BoxShadow(color: colors.background, spreadRadius: 1),
          ] else if (!pressed)
            const BoxShadow(
              color: Color(0x14000000),
              offset: Offset(0, 1),
              blurRadius: 2,
            ),
        ],
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: IconTheme.merge(
          data: IconThemeData(size: size._fontSize, color: color),
          child: DefaultTextStyle(
            style: TextStyle(
              fontFamily: theme.resolvedTypography.fontMono,
              fontSize: size._fontSize,
              fontWeight: FontWeight.w500,
              height: 1,
              color: color,
            ),
            child: legend,
          ),
        ),
      ),
    );
    return semanticLabel == null
        ? key
        : Semantics(label: semanticLabel, excludeSemantics: true, child: key);
  }
}
