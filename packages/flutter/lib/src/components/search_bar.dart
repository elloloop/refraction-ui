import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/anchored_panel.dart';
import '../internal/announce.dart';
import '../internal/field_action.dart';
import '../internal/field_text_state.dart';
import '../internal/menu_look.dart';
import '../internal/picker_surface.dart';
import '../internal/select_field.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'input.dart';

/// A search bar: an input with a magnifier, that waits for a pause in the
/// typing before it searches and shows when a search is running.
///
/// A button at its end empties it. With [recentSearches] an empty bar that has
/// the focus opens a list of them, in which the arrow keys move and Enter picks.
///
/// Mirrors the search-bar component from the web packages.
///
/// ```dart
/// RefractionSearchBar(
///   placeholder: 'Search guides…',
///   recentSearches: const ['Refunds', 'Opening hours'],
///   onSearch: (query) => setState(() => results = find(query)),
/// )
/// ```
class RefractionSearchBar extends StatefulWidget {
  /// Holds the text, to read, fill in or clear it from outside. A change from
  /// outside does not search.
  final TextEditingController? controller;

  /// The focus of the text, to move it there from outside.
  final FocusNode? focusNode;

  /// The hint while the bar is empty.
  final String? placeholder;

  /// Called with the text once the typing has paused for [debounceDuration], and
  /// at once with a recent search that was picked.
  final ValueChanged<String>? onSearch;

  /// Called on every keystroke with the current text, and with none when the bar
  /// is emptied.
  final ValueChanged<String>? onChanged;

  /// How long a pause in the typing starts a search.
  final Duration debounceDuration;

  /// Whether a spinner shows that a search is running. It takes the place of the
  /// button that empties the bar.
  final bool isLoading;

  /// The name of the button that empties the bar.
  final String clearLabel;

  /// What was searched for before, the newest first. They open below the bar
  /// while the focus is in it and it is empty; picking one searches for it.
  final List<String> recentSearches;

  /// The words above the [recentSearches].
  final String recentLabel;

  /// The look of this one bar, before the theme's own input style. The
  /// magnifier, the spinner and the cross are three of its icons.
  final RefractionInputStyle? style;

  /// Creates a [RefractionSearchBar].
  const RefractionSearchBar({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder = 'Search...',
    this.onSearch,
    this.onChanged,
    this.debounceDuration = const Duration(milliseconds: 300),
    this.isLoading = false,
    this.clearLabel = 'Clear search',
    this.recentSearches = const [],
    this.recentLabel = 'Recent searches',
    this.style,
  });

  @override
  State<RefractionSearchBar> createState() => _RefractionSearchBarState();
}

class _RefractionSearchBarState extends State<RefractionSearchBar>
    with FieldTextState {
  static const _maxListHeight = 320.0;

  final _recent = OverlayPortalController();
  final _scroll = ScrollController();
  final _rows = <GlobalKey>[];
  Timer? _debounceTimer;

  /// Whether a press, the focus or an arrow key asked for the recent searches,
  /// until the focus goes or Escape.
  bool _asksForRecent = false;
  int _active = -1;

  @override
  FocusNode? givenFocusNode(RefractionSearchBar widget) => widget.focusNode;

  @override
  TextEditingController? givenController(RefractionSearchBar widget) =>
      widget.controller;

  bool get _hasRecent =>
      widget.recentSearches.isNotEmpty && controller.text.isEmpty;

  bool get _showsRecent => _asksForRecent && _hasRecent && focusNode.hasFocus;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _asksForRecent = true;
    widget.onChanged?.call(value);
    _debounceTimer?.cancel();
    if (value.isNotEmpty) {
      _debounceTimer = Timer(widget.debounceDuration, () {
        widget.onSearch?.call(value);
      });
    }
  }

  void _clear() {
    _debounceTimer?.cancel();
    controller.clear();
    widget.onChanged?.call('');
    // The button is gone with the text.
    focusNode.requestFocus();
  }

  void _searchAgain(String text) {
    _debounceTimer?.cancel();
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    focusNode.requestFocus();
    widget.onChanged?.call(text);
    widget.onSearch?.call(text);
  }

  void _askForRecent(bool asks) {
    if (_asksForRecent != asks) setState(() => _asksForRecent = asks);
  }

  /// Opens or closes the list, which cannot be done during a build.
  void _syncRecent() {
    if (!mounted || _showsRecent == _recent.isShowing) return;
    setState(() {
      _active = -1;
      _showsRecent ? _recent.show() : _recent.hide();
    });
  }

  void _move(int step) {
    final last = widget.recentSearches.length - 1;
    final next = _active < 0
        ? (step > 0 ? 0 : last)
        : (_active + step).clamp(0, last);
    if (next == _active) return;
    setState(() => _active = next);
    // The focus stays in the text, so nothing else says it.
    announce(context, widget.recentSearches[next]);
    // Only this list: the page around the bar must not move.
    final row = _rows[next].currentContext?.findRenderObject();
    if (row == null) return;
    for (final policy in [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      _scroll.position.ensureVisible(row, alignmentPolicy: policy);
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent ||
        !focusNode.hasFocus ||
        controller.value.composing.isValid) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (!_recent.isShowing) {
      if (key != LogicalKeyboardKey.arrowDown || !_hasRecent) {
        return KeyEventResult.ignored;
      }
      _askForRecent(true);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _move(1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _move(-1);
    } else if (key == LogicalKeyboardKey.escape) {
      _askForRecent(false);
    } else if (_active >= 0 &&
        (key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter)) {
      _searchAgain(widget.recentSearches[_active]);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _row(int index) {
    final active = index == _active;
    return MouseRegion(
      key: _rows[index],
      onHover: (_) {
        if (!active) setState(() => _active = index);
      },
      child: MergeSemantics(
        child: Semantics(
          button: true,
          liveRegion: active && needsLiveRegion(context),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _searchAgain(widget.recentSearches[index]),
            child: MenuRow(
              active: active,
              icon: const Icon(Icons.history),
              child: Text(
                widget.recentSearches[index],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecent(BuildContext context) {
    while (_rows.length < widget.recentSearches.length) {
      _rows.add(GlobalKey());
    }
    return TextFieldTapRegion(
      child: TapRegion(
        groupId: this,
        child: PickerListSurface(
          child: SingleChildScrollView(
            controller: _scroll,
            padding: listRoom(MenuLook.of(context)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MenuHeading(widget.recentLabel),
                for (var i = 0; i < widget.recentSearches.length; i++) _row(i),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget? _suffix(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    if (widget.isLoading) {
      return SizedBox.square(
        dimension: _spinnerSize,
        child: CircularProgressIndicator(
          strokeWidth: data.focusRingWidth,
          color: style?.iconColor ?? data.colors.mutedForeground,
          semanticsLabel: 'Loading',
        ),
      );
    }
    if (controller.text.isEmpty) return null;
    return FieldAction(
      icon: Icons.close,
      label: widget.clearLabel,
      onPressed: _clear,
      hoverColor: style?.foreground,
      focusRingColor: style?.focusRingColor,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_showsRecent != _recent.isShowing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _syncRecent());
    }
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _onKey,
      onFocusChange: _askForRecent,
      child: TapRegion(
        groupId: this,
        onTapInside: (_) => _askForRecent(true),
        onTapOutside: (_) => _askForRecent(false),
        child: AnchoredPanel(
          controller: _recent,
          maxHeight: _maxListHeight,
          panelBuilder: _buildRecent,
          child: RefractionInput(
            controller: controller,
            focusNode: focusNode,
            placeholder: widget.placeholder,
            onChanged: _onChanged,
            style: widget.style,
            prefix: const Icon(Icons.search),
            suffix: _suffix(context),
          ),
        ),
      ),
    );
  }
}

const double _spinnerSize = 16;
