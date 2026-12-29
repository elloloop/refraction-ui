import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../components/field.dart';
import 'field_frame.dart';
import 'link_address.dart';
import 'press_actions.dart';

/// Draws a pressable area for its state now.
typedef PressableBuilder =
    Widget Function(BuildContext context, bool hovered, bool focused);

/// Tells an owner when a press begins and ends, at a time when the owner may
/// rebuild.
mixin PressReport<T extends StatefulWidget> on State<T> {
  /// The owner's callback now.
  ValueChanged<bool>? get onPressedChanged;

  /// An area that is disabled while it is held down ends its press in the
  /// middle of a build. Its owner then hears of it after the frame.
  void reportPress(bool pressed) {
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase != SchedulerPhase.persistentCallbacks) {
      onPressedChanged?.call(pressed);
    } else {
      scheduler.addPostFrameCallback((_) {
        if (mounted) onPressedChanged?.call(pressed);
      });
    }
  }
}

/// An area that acts as one button: a tap, Enter or Space presses it, and a
/// screen reader reads the text inside it as its name.
///
/// A link with a [linkUrl] is one in a web page too: the browser shows the
/// address and opens it in a new tab for a middle click or one with Ctrl,
/// Command or Shift. A press does [onPressed], or without one follows the
/// address. Outside of a browser only [onPressed] can open it.
///
/// For the package's own widgets; it draws nothing itself. [builder] gets
/// whether the pointer is over it and whether the keyboard's focus ring shows.
class Pressable extends StatefulWidget {
  /// What a press does. Without it, and without a [linkUrl] that can be
  /// followed, the area is disabled.
  final VoidCallback? onPressed;

  /// Where the link leads; see [linkAddress]. It makes the area a [link].
  final Uri? linkUrl;

  /// Whether it waits for what a press began. It takes no other press, but the
  /// focus stays on it.
  final bool busy;

  /// Whether a press opens another place: a screen reader then says "link",
  /// not "button". In a web page one without a [linkUrl] is a button, because
  /// a link without an address is none there.
  final bool link;

  /// What a screen reader says after the name.
  final String? semanticHint;

  /// Holds the area's focus, for an owner that moves it.
  final FocusNode? focusNode;

  /// Told when the keyboard's focus ring shows and goes.
  final ValueChanged<bool>? onFocusShown;

  /// Told when a press begins and ends, for a look of its own.
  final ValueChanged<bool>? onPressedChanged;

  /// Whether everything inside is read as part of the one button. Without it
  /// a part with a node of its own, such as a heading in a
  /// `Semantics(container: true)`, is read by itself.
  final bool merges;

  final PressableBuilder builder;

  const Pressable({
    super.key,
    required this.onPressed,
    required this.builder,
    this.linkUrl,
    this.busy = false,
    this.link = false,
    this.semanticHint,
    this.focusNode,
    this.onFocusShown,
    this.onPressedChanged,
    this.merges = true,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> with PressReport {
  bool _hovered = false;
  bool _focused = false;

  @override
  ValueChanged<bool>? get onPressedChanged => widget.onPressedChanged;

  @override
  Widget build(BuildContext context) {
    final browser = linkBrowser;
    final address = followable(widget.linkUrl);
    final own = widget.onPressed;
    final follows = browser != null && address != null;
    final VoidCallback? onPressed = widget.busy || (own == null && !follows)
        ? null
        : () {
            if (follows && (own == null || opensElsewhere)) {
              browser.follow(address, newTab: opensElsewhere);
            } else {
              own!();
            }
          };
    final enabled = onPressed != null;
    final focusable = enabled || widget.busy;
    final reports = enabled && onPressedChanged != null;
    final isLink = widget.link || widget.linkUrl != null;
    final asLink = isLink && (browser == null || address != null);
    final url = asLink && enabled ? address : null;
    final held = browser != null && url != null;
    if (held) browser.holdClicks();
    // The label of a field is part of its control, but not of a button that
    // stands inside the control beside its text.
    final labelled =
        RefractionFieldControl.labelHoveredOf(context) &&
        context.findAncestorWidgetOfExactType<BesideFieldText>() == null;
    final area = Semantics(
      container: !widget.merges,
      button: !asLink,
      link: asLink,
      linkUrl: url,
      identifier: held ? linkIdentifier : null,
      enabled: enabled,
      hint: widget.semanticHint,
      // The detector reports hover only after a key press on a touch device,
      // so a mouse on a tablet needs its own region.
      child: MouseRegion(
        cursor: enabled
            ? SystemMouseCursors.click
            : widget.busy
            ? SystemMouseCursors.basic
            : SystemMouseCursors.forbidden,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onKeyEvent: onceForHeldSpace,
          child: FocusableActionDetector(
            enabled: focusable,
            focusNode: widget.focusNode,
            mouseCursor: MouseCursor.defer,
            onShowFocusHighlight: (shown) {
              setState(() => _focused = shown);
              widget.onFocusShown?.call(shown);
            },
            shortcuts: isLink ? linkShortcuts : null,
            actions: isLink ? linkActions(onPressed) : pressActions(onPressed),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onPressed,
              // The middle button opens a link in a new tab.
              onTertiaryTapUp: held
                  ? (_) => browser.follow(url, newTab: true)
                  : null,
              onTapDown: reports ? (_) => reportPress(true) : null,
              onTapUp: reports ? (_) => reportPress(false) : null,
              onTapCancel: reports ? () => reportPress(false) : null,
              child: widget.builder(
                context,
                enabled && (_hovered || labelled),
                focusable && _focused,
              ),
            ),
          ),
        ),
      ),
    );
    return widget.merges ? MergeSemantics(child: area) : area;
  }
}
