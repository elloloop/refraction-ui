import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../internal/frame_safe_notifier.dart';
import '../internal/shortcut_keys.dart';
import 'keyboard_shortcut.dart';
import 'keycap.dart';
import 'shortcuts_dialog.dart';

/// A common action, with the keys that people expect for it.
enum RefractionShortcutAction {
  /// Save, `Mod+S`.
  save('Mod+S', 'Save', _general),

  /// Search, `Mod+K`.
  search('Mod+K', 'Search', _general),

  /// Close, Escape.
  close('Escape', 'Close', _general),

  /// Submit, `Mod+Enter`.
  submit('Mod+Enter', 'Submit', _general),

  /// Undo, `Mod+Z`.
  undo('Mod+Z', 'Undo', _editing),

  /// Redo, `Mod+Shift+Z`.
  redo('Mod+Shift+Z', 'Redo', _editing),

  /// Copy, `Mod+C`.
  copy('Mod+C', 'Copy', _clipboard),

  /// Paste, `Mod+V`.
  paste('Mod+V', 'Paste', _clipboard),

  /// Cut, `Mod+X`.
  cut('Mod+X', 'Cut', _clipboard),

  /// New, `Mod+N`.
  create('Mod+N', 'New', _general),

  /// Print, `Mod+P`.
  print('Mod+P', 'Print', _general),

  /// Help, `?`.
  help('?', 'Show keyboard shortcuts', _general);

  const RefractionShortcutAction(this.shortcut, this.description, this.group);

  static const _general = 'General';
  static const _editing = 'Editing';
  static const _clipboard = 'Clipboard';

  /// The usual keys, as in `Mod+S`.
  final String shortcut;

  /// What it does, for a [RefractionShortcutsDialog].
  final String description;

  /// The heading that a [RefractionShortcutsDialog] lists it under.
  final String group;

  /// The usual keys, one by one.
  List<String> get keys => keysOfShortcut(shortcut);
}

/// The shortcuts that are listened for now and say what they do, for a
/// [RefractionShortcutsDialog].
///
/// ```dart
/// RefractionShortcutsDialog.show(
///   context,
///   shortcuts: RefractionShortcutRegistry.instance.shortcuts,
/// );
/// ```
class RefractionShortcutRegistry extends FrameSafeNotifier {
  RefractionShortcutRegistry._();

  /// The one that every [RefractionShortcutListener] and [RefractionButton]
  /// lists its shortcut in.
  static final RefractionShortcutRegistry instance =
      RefractionShortcutRegistry._();

  final _shortcuts = <RefractionShortcutEntry>[];

  /// The shortcuts in the order in which they were added.
  List<RefractionShortcutEntry> get shortcuts => List.unmodifiable(_shortcuts);

  /// Lists [shortcut], for keys that the app listens to in its own way.
  void add(RefractionShortcutEntry shortcut) {
    _shortcuts.add(shortcut);
    notifyListeners();
  }

  /// Takes away the same [shortcut] that was given to [add].
  void remove(RefractionShortcutEntry shortcut) {
    final index = _shortcuts.indexWhere((one) => identical(one, shortcut));
    if (index < 0) return;
    _shortcuts.removeAt(index);
    notifyListeners();
  }
}

/// Calls [onTrigger] when [keys] are pressed together, wherever the focus is.
///
/// What writes or moves in a text, such as a letter or an arrow on its own, is
/// left to the field that somebody types into. A key that a menu, a field or a dialog has already acted on is left
/// alone too, and so is every key while another page or a dialog is on top.
/// Of two listeners for the same keys the older one acts. An arrow or Tab
/// without a modifier comes here while no control has the focus; on one that
/// has, it moves in the control or to the next one.
///
/// With a [description], a [RefractionShortcutsDialog] can list it: see
/// [RefractionShortcutRegistry]. The usual keys of a common action, and the
/// words for them, are in [RefractionShortcutAction].
///
/// ```dart
/// RefractionShortcutListener(
///   keys: const ['Mod', 'E'],
///   description: 'Export',
///   onTrigger: _export,
///   child: const Report(),
/// )
/// ```
///
/// See also:
///
///  * [RefractionShortcutBadge], which shows the keys.
///  * [RefractionButton.shortcut], for keys that press a button.
class RefractionShortcutListener extends StatefulWidget {
  /// The keys: any of `Mod`, `Ctrl`, `Alt`, `Shift` and `Meta`, and one key.
  /// `Mod` is Command on an Apple keyboard and Ctrl on any other.
  final List<String> keys;

  /// Called when the keys are pressed together.
  final VoidCallback onTrigger;

  /// Whether the keys are listened for.
  final bool enabled;

  /// What the shortcut does.
  final String? description;

  /// The heading that the shortcut is listed under.
  final String? group;

  /// The keys are listened for as long as this is there.
  final Widget child;

  /// Creates a listener around [child].
  const RefractionShortcutListener({
    super.key,
    required this.keys,
    required this.onTrigger,
    this.enabled = true,
    this.description,
    this.group,
    required this.child,
  });

  @override
  State<RefractionShortcutListener> createState() =>
      _RefractionShortcutListenerState();
}

class _RefractionShortcutListenerState
    extends State<RefractionShortcutListener> {
  bool _listening = false;
  RefractionShortcutEntry? _listed;

  @override
  void initState() {
    super.initState();
    _listen();
    _list();
  }

  @override
  void didUpdateWidget(RefractionShortcutListener old) {
    super.didUpdateWidget(old);
    _listen();
    _list();
  }

  void _listen() {
    if (widget.enabled == _listening) return;
    _listening = widget.enabled;
    _listening ? listenForKeys(_onKey) : ignoreKeys(_onKey);
  }

  void _list() {
    final registry = RefractionShortcutRegistry.instance;
    final description = widget.enabled && widget.keys.isNotEmpty
        ? widget.description
        : null;
    final listed = _listed;
    if (listed?.description == description &&
        listed?.group == widget.group &&
        listEquals(listed?.keys, widget.keys)) {
      return;
    }
    if (listed != null) registry.remove(listed);
    _listed = description == null
        ? null
        : RefractionShortcutEntry(
            keys: widget.keys,
            description: description,
            group: widget.group,
          );
    if (_listed case final entry?) registry.add(entry);
  }

  bool _onKey(KeyEvent event) {
    final apple = RefractionKeyPlatform.current == RefractionKeyPlatform.apple;
    if (!pressesShortcut(event, widget.keys, apple: apple) ||
        !(ModalRoute.of(context)?.isCurrent ?? true)) {
      return false;
    }
    widget.onTrigger();
    return true;
  }

  @override
  void dispose() {
    if (_listening) ignoreKeys(_onKey);
    if (_listed case final entry?) {
      RefractionShortcutRegistry.instance.remove(entry);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Shows every [RefractionShortcutHint] inside it for as long as Alt, or Option
/// on an Apple keyboard, is held down.
class RefractionShortcutProvider extends StatefulWidget {
  /// The app, or the part of it that has the hints.
  final Widget child;

  /// Creates a provider around [child].
  const RefractionShortcutProvider({super.key, required this.child});

  /// Whether the hints show at [context] now, for a hint of your own.
  static bool showHintsOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShowHints>()?.shown ?? false;

  @override
  State<RefractionShortcutProvider> createState() =>
      _RefractionShortcutProviderState();
}

class _RefractionShortcutProviderState
    extends State<RefractionShortcutProvider> {
  late final AppLifecycleListener _lifecycle;
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    // Whoever goes to another window with Alt+Tab lets go of Alt over there.
    _lifecycle = AppLifecycleListener(onInactive: () => _show(false));
  }

  void _show(bool shown) {
    if (shown != _shown) setState(() => _shown = shown);
  }

  bool _onKey(KeyEvent event) {
    _show(HardwareKeyboard.instance.isAltPressed);
    return false;
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _ShowHints(shown: _shown, child: widget.child);
}

class _ShowHints extends InheritedWidget {
  final bool shown;

  const _ShowHints({required this.shown, required super.child});

  @override
  bool updateShouldNotify(_ShowHints old) => old.shown != shown;
}

/// Lays the keys of a shortcut over the end of [child], inside a
/// [RefractionShortcutProvider] while Alt is held down.
///
/// The keys take no room and no press, and a screen reader does not say them
/// unless they have a [semanticLabel]. It only shows them: a [RefractionShortcutListener] listens for them.
///
/// ```dart
/// RefractionShortcutHint(
///   shortcut: 'Alt+N',
///   child: RefractionButton(onPressed: _add, child: const Text('New folder')),
/// )
/// ```
class RefractionShortcutHint extends StatelessWidget {
  /// The keys in one string, as in `Alt+N`.
  final String? shortcut;

  /// In place of [shortcut]: a common action with its usual keys.
  final RefractionShortcutAction? action;

  /// Whose keyboard, by default the one the app runs on.
  final RefractionKeyPlatform? platform;

  /// The room between the keys and the end edge of [child].
  final double inset;

  /// What a screen reader says for the keys, where nothing else says them.
  final String? semanticLabel;

  /// The look of the keys, before the theme's own shortcut style.
  final RefractionKeyboardShortcutStyle? style;

  /// What the keys act on.
  final Widget child;

  /// Creates a hint over [child].
  const RefractionShortcutHint({
    super.key,
    this.shortcut,
    this.action,
    this.platform,
    this.inset = 8,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final own = this.shortcut;
    // An empty one names no keys, as none does.
    final shortcut = own == null || own.isEmpty ? action?.shortcut : own;
    final shown =
        shortcut != null && RefractionShortcutProvider.showHintsOf(context);
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        child,
        if (shown)
          PositionedDirectional(
            top: 0,
            bottom: 0,
            end: inset,
            child: IgnorePointer(
              child: Center(
                child: RefractionShortcutBadge(
                  keys: keysOfShortcut(shortcut),
                  platform: platform,
                  semanticLabel: semanticLabel,
                  style: style,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
