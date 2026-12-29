import 'dart:async';
import 'dart:ui' show SemanticsInputType;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/anchored_panel.dart';
import '../internal/announce.dart';
import '../internal/field_action.dart';
import '../internal/field_size.dart';
import '../internal/field_text_state.dart';
import '../internal/menu_look.dart';
import '../internal/picker_surface.dart';
import '../internal/select_field.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'dropdown_menu.dart';
import 'input.dart';
import 'search_bar/search_spinner.dart';
import '../internal/line_icons.dart';

/// The look of a [RefractionSearchBar]. What it leaves out comes from the
/// theme's [RefractionInputStyle], and then from its tokens.
class RefractionSearchBarStyle
    extends RefractionComponentStyle<RefractionSearchBarStyle> {
  /// The fill.
  final Color? background;

  /// The fill while the text can only be read.
  final Color? readOnlyBackground;

  /// The text.
  final Color? foreground;

  /// The hint while the bar is empty.
  final Color? placeholderColor;

  /// The hint while the bar is empty and can only be read. Defaults to
  /// [placeholderColor].
  final Color? readOnlyPlaceholderColor;

  /// The magnifier, the spinner and the cross that empties the bar.
  final Color? iconColor;

  /// The cross under the pointer. Defaults to [foreground].
  final Color? hoverIconColor;

  /// The outline.
  final Color? borderColor;

  /// The outline under the pointer. Defaults to [borderColor].
  final Color? hoverBorderColor;

  /// The ring around the bar that has the focus.
  final Color? focusRingColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The least height, in place of the one of the size.
  final double? height;

  /// The room around the content.
  final EdgeInsetsGeometry? padding;

  /// The text and the hint, on top of the theme's. The rows below a small and a
  /// large bar are as large.
  final TextStyle? textStyle;

  /// The shadows under the fill.
  final List<BoxShadow>? shadow;

  /// How visible a disabled bar is, from 0 to 1.
  final double? disabledOpacity;

  /// Corrections for single sizes. They win over the fields beside them.
  final Map<RefractionInputSize, RefractionSearchBarStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionSearchBarStyle({
    this.background,
    this.readOnlyBackground,
    this.foreground,
    this.placeholderColor,
    this.readOnlyPlaceholderColor,
    this.iconColor,
    this.hoverIconColor,
    this.borderColor,
    this.hoverBorderColor,
    this.focusRingColor,
    this.borderWidth,
    this.borderRadius,
    this.height,
    this.padding,
    this.textStyle,
    this.shadow,
    this.disabledOpacity,
    this.sizes = const {},
  });

  @override
  RefractionSearchBarStyle merge(RefractionSearchBarStyle? other) {
    if (other == null) return this;
    return RefractionSearchBarStyle(
      background: background ?? other.background,
      readOnlyBackground: readOnlyBackground ?? other.readOnlyBackground,
      foreground: foreground ?? other.foreground,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      readOnlyPlaceholderColor:
          readOnlyPlaceholderColor ??
          placeholderColor ??
          other.readOnlyPlaceholderColor,
      iconColor: iconColor ?? other.iconColor,
      hoverIconColor: hoverIconColor ?? foreground ?? other.hoverIconColor,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor:
          hoverBorderColor ?? borderColor ?? other.hoverBorderColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      shadow: shadow ?? other.shadow,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }

  /// The style of a bar in one size: the corrections for it, then the fields
  /// that hold for every size.
  RefractionSearchBarStyle of(RefractionInputSize size) =>
      sizes[size]?.merge(this) ?? this;

  /// What it says of the field, which a search bar is.
  RefractionInputStyle get _field => RefractionInputStyle(
    background: background,
    readOnlyBackground: readOnlyBackground,
    foreground: foreground,
    placeholderColor: placeholderColor,
    readOnlyPlaceholderColor: readOnlyPlaceholderColor,
    iconColor: iconColor,
    borderColor: borderColor,
    hoverBorderColor: hoverBorderColor,
    focusRingColor: focusRingColor,
    borderWidth: borderWidth,
    borderRadius: borderRadius,
    height: height,
    padding: padding,
    textStyle: textStyle,
    shadow: shadow,
    disabledOpacity: disabledOpacity,
  );
}

/// A search bar: an input with a magnifier, that waits for a pause in the
/// typing before it searches and shows when a search is running.
///
/// A button at its end empties it, and so does Escape. Enter searches at once.
/// With [recentSearches] an empty bar that has the focus opens a list of them.
/// The [results] open in the same place while there is text. In both the arrow
/// keys move and Enter picks, while the focus stays in the text.
///
/// Mirrors the search-bar component from the web packages.
///
/// ```dart
/// RefractionSearchBar(
///   placeholder: 'Search guides…',
///   recentSearches: const ['Refunds', 'Opening hours'],
///   onSearch: (query) => setState(() => found = find(query)),
///   results: RefractionSearchResults(
///     children: [
///       for (final guide in found)
///         RefractionSearchResultItem(
///           onPressed: () => open(guide),
///           child: Text(guide.title),
///         ),
///     ],
///   ),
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

  /// The height and the text size, as those of a [RefractionInput]. The rows
  /// below the bar have its text size.
  final RefractionInputSize size;

  /// When true, the bar is dimmed and takes neither the focus nor text.
  final bool disabled;

  /// When true, the text can be read, selected and copied, but not changed. The
  /// bar is filled, and not dimmed as a [disabled] one is.
  final bool readOnly;

  /// Called with the text once the typing has paused for [debounceDuration], and
  /// at once with Enter or a recent search that was picked. Without it nothing is
  /// waited for: a bar that filters as it is typed in needs only [onChanged].
  final ValueChanged<String>? onSearch;

  /// Called on every keystroke with the current text, and with none when the bar
  /// is emptied.
  final ValueChanged<String>? onChanged;

  /// How long a pause in the typing starts a search.
  final Duration debounceDuration;

  /// Whether a spinner shows that a search is running. It takes the place of the
  /// button that empties the bar, and shows by itself while the pause in the
  /// typing is waited for.
  final bool loading;

  /// The old name of [loading].
  @Deprecated('Use loading')
  final bool isLoading;

  /// What a screen reader says of the spinner.
  final String loadingLabel;

  /// The name of the button that empties the bar.
  final String clearLabel;

  /// What was searched for before, the newest first. They open below the bar
  /// while the focus is in it and it is empty; picking one searches for it.
  final List<String> recentSearches;

  /// The words above the [recentSearches].
  final String recentLabel;

  /// What was found. It opens below the bar while there is text in the bar and a
  /// row in the list, so leave it out once a row was picked.
  final RefractionSearchResults? results;

  /// The look of this one bar, before [style] and the theme's own.
  final RefractionSearchBarStyle? barStyle;

  /// The look of the input that this one bar is. The magnifier, the spinner and
  /// the cross are three of its icons.
  final RefractionInputStyle? style;

  /// The look of the lists below this one bar, before the theme's menu style.
  final RefractionMenuStyle? menuStyle;

  /// Creates a [RefractionSearchBar].
  const RefractionSearchBar({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder = 'Search...',
    this.size = RefractionInputSize.defaultSize,
    this.disabled = false,
    this.readOnly = false,
    this.onSearch,
    this.onChanged,
    this.debounceDuration = const Duration(milliseconds: 300),
    this.loading = false,
    @Deprecated('Use loading') this.isLoading = false,
    this.loadingLabel = 'Loading',
    this.clearLabel = 'Clear search',
    this.recentSearches = const [],
    this.recentLabel = 'Recent searches',
    this.results,
    this.barStyle,
    this.style,
    this.menuStyle,
  });

  @override
  State<RefractionSearchBar> createState() => _RefractionSearchBarState();
}

/// The results of a [RefractionSearchBar], which it opens below itself.
class RefractionSearchResults extends StatelessWidget {
  /// The name of the list, for a screen reader.
  final String? semanticLabel;

  /// The rows. The arrow keys move through each [RefractionSearchResultItem]
  /// among them; anything else, such as a heading, is passed by.
  final List<Widget> children;

  /// Creates a list of results.
  const RefractionSearchResults({
    super.key,
    this.semanticLabel,
    required this.children,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: semanticLabel,
    // What is no row, such as a heading, is written on the same surface.
    child: DefaultTextStyle.merge(
      style: TextStyle(color: context.refractionTheme.colors.popoverForeground),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children:
            context.dependOnInheritedWidgetOfExactType<_ListScope>()?.wire(
              children,
            ) ??
            children,
      ),
    ),
  );
}

/// One row of [RefractionSearchResults].
class RefractionSearchResultItem extends StatelessWidget {
  /// Called when it is pressed, or picked with Enter. Without it the row is
  /// disabled and the arrow keys pass it by.
  final VoidCallback? onPressed;

  /// Before the text.
  final Widget? icon;

  /// What a screen reader says of it, in place of what is in it.
  final String? semanticLabel;

  /// What was found, usually a [Text].
  final Widget child;

  /// Creates a row.
  const RefractionSearchResultItem({
    super.key,
    required this.onPressed,
    this.icon,
    this.semanticLabel,
    required this.child,
  });

  /// What is said when the keyboard comes to it, if that is known.
  String? get _said =>
      semanticLabel ??
      switch (child) {
        Text(:final data, :final textSpan) => data ?? textSpan?.toPlainText(),
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final row = context.dependOnInheritedWidgetOfExactType<_ListRow>();
    // The one the arrow keys are on, and the one under the pointer. Only the
    // first is picked by Enter.
    final active = row?.active ?? false;
    final hovered = row?.hovered ?? false;
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        selected: active,
        label: semanticLabel,
        // The focus stays in the text, so nothing else says it.
        liveRegion: active && (_said == null || needsLiveRegion(context)),
        child: MouseRegion(
          cursor: onPressed == null
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onPressed,
            child: ExcludeSemantics(
              excluding: semanticLabel != null,
              child: MenuRow(
                active: active || hovered,
                disabled: onPressed == null,
                icon: icon,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lets the bar join the rows of a list below it to its keyboard.
class _ListScope extends InheritedWidget {
  const _ListScope({required this.wire, required super.child});

  final List<Widget> Function(List<Widget> rows) wire;

  @override
  bool updateShouldNotify(_ListScope oldWidget) => true;
}

/// Tells one row whether it is the one that Enter picks.
class _ListRow extends InheritedWidget {
  const _ListRow({
    required this.active,
    required this.hovered,
    required super.child,
  });

  final bool active;
  final bool hovered;

  @override
  bool updateShouldNotify(_ListRow oldWidget) =>
      active != oldWidget.active || hovered != oldWidget.hovered;
}

/// The lists that open below the bar.
enum _BarList { recent, results }

class _RefractionSearchBarState extends State<RefractionSearchBar>
    with FieldTextState {
  static const _maxListHeight = 320.0;

  final _panel = OverlayPortalController();
  final _scroll = ScrollController();
  final _rows = <GlobalKey>[];

  /// Runs while the typing may go on.
  Timer? _pause;

  /// Whether a press, the focus or an arrow key asked for the recent searches,
  /// until the focus goes or Escape.
  bool _asksForRecent = false;

  /// The list in the panel. It follows [_wanted] after the build.
  _BarList? _shown;
  int _active = -1;
  int _hovered = -1;

  @override
  FocusNode? givenFocusNode(RefractionSearchBar widget) => widget.focusNode;

  @override
  TextEditingController? givenController(RefractionSearchBar widget) =>
      widget.controller;

  bool get _fixed => widget.disabled || widget.readOnly;

  bool get _searching =>
      _pause != null ||
      widget.loading ||
      // ignore: deprecated_member_use_from_same_package
      widget.isLoading;

  bool get _hasRecent =>
      widget.recentSearches.isNotEmpty && controller.text.isEmpty && !_fixed;

  _BarList? get _wanted {
    if (_asksForRecent && _hasRecent && focusNode.hasFocus) {
      return _BarList.recent;
    }
    final found = widget.results?.children ?? const [];
    return controller.text.isNotEmpty && found.isNotEmpty
        ? _BarList.results
        : null;
  }

  /// What is in the open list.
  List<Widget> get _children => switch (_shown) {
    null => const [],
    _BarList.results => widget.results?.children ?? const [],
    _BarList.recent => [
      for (final text in widget.recentSearches)
        RefractionSearchResultItem(
          icon: const RefractionIcon(RefractionIcons.recent),
          onPressed: () => _searchAgain(text),
          child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
    ],
  };

  /// The rows of [children] that can be picked.
  static List<RefractionSearchResultItem> _picks(List<Widget> children) => [
    for (final child in children)
      if (child is RefractionSearchResultItem && child.onPressed != null) child,
  ];

  @override
  void didUpdateWidget(RefractionSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_active >= _picks(_children).length) _active = -1;
  }

  @override
  void dispose() {
    _pause?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _stopWaiting() {
    if (_pause == null) return;
    _pause!.cancel();
    setState(() => _pause = null);
  }

  void _onChanged(String value) {
    _asksForRecent = true;
    _stopWaiting();
    setState(() {
      // Other results are on their way.
      _active = -1;
      if (value.isEmpty || widget.onSearch == null) return;
      _pause = Timer(widget.debounceDuration, () {
        setState(() => _pause = null);
        widget.onSearch?.call(value);
      });
    });
    widget.onChanged?.call(value);
  }

  void _searchNow() {
    _stopWaiting();
    widget.onSearch?.call(controller.text);
  }

  void _clear() {
    _stopWaiting();
    controller.clear();
    // The button is gone with the text.
    focusNode.requestFocus();
    widget.onChanged?.call('');
  }

  void _searchAgain(String text) {
    _stopWaiting();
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

  /// Opens, changes or closes the list, which cannot be done during a build.
  void _syncList() {
    if (!mounted || _wanted == _shown) return;
    setState(() {
      _active = -1;
      _hovered = -1;
      _shown = _wanted;
      _shown == null ? _panel.hide() : _panel.show();
    });
  }

  /// Highlights the next row, and after the last one the first.
  void _move(int step) {
    final picks = _picks(_children);
    if (picks.isEmpty) return;
    final next = _active < 0 && step < 0
        ? picks.length - 1
        : (_active + step) % picks.length;
    setState(() => _active = next);
    // The focus stays in the text, so nothing else says it.
    if (picks[next]._said case final said?) announce(context, said);
    // Only this list: the page around the bar must not move.
    final row = _rows[next].currentContext?.findRenderObject();
    if (row == null || !_scroll.hasClients) return;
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
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown when _shown == null && _hasRecent:
        _askForRecent(true);
      case LogicalKeyboardKey.arrowDown when _shown != null:
        _move(1);
      case LogicalKeyboardKey.arrowUp when _shown != null:
        _move(-1);
      case LogicalKeyboardKey.escape when _shown == _BarList.recent:
        _askForRecent(false);
      case LogicalKeyboardKey.escape when controller.text.isNotEmpty && !_fixed:
        _asksForRecent = false;
        _clear();
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter
          when _active >= 0 || widget.onSearch != null:
        // Held down, it does it once.
        if (event is KeyDownEvent) _pickOrSearch();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _pickOrSearch() {
    if (_active < 0) return _searchNow();
    final pick = _picks(_children)[_active];
    setState(() => _active = -1);
    pick.onPressed!();
  }

  /// Joins the rows of [children] that can be picked to the keyboard and the
  /// pointer.
  List<Widget> _wire(List<Widget> children) {
    var count = 0;
    Widget wired(Widget child) {
      final index = count++;
      if (_rows.length <= index) _rows.add(GlobalKey());
      final active = index == _active;
      return MouseRegion(
        key: _rows[index],
        onEnter: (_) => setState(() => _hovered = index),
        onExit: (_) {
          if (_hovered == index) setState(() => _hovered = -1);
        },
        child: _ListRow(
          active: active,
          hovered: index == _hovered,
          child: child,
        ),
      );
    }

    return [
      for (final child in children)
        child is RefractionSearchResultItem && child.onPressed != null
            ? wired(child)
            : child,
    ];
  }

  /// The looks of the bar's own styles as one of an input, on which the theme's
  /// input style follows.
  RefractionInputStyle? _ownStyle(BuildContext context) {
    final size = widget.size;
    final styles = [
      widget.barStyle?.of(size)._field,
      widget.style?.of(size),
      RefractionTheme.of(
        context,
      ).data.componentStyle<RefractionSearchBarStyle>()?.of(size)._field,
    ].nonNulls;
    if (styles.isEmpty) return null;
    // As a correction for the one size it is, which nothing else corrects.
    return RefractionInputStyle(
      sizes: {size: styles.reduce((own, next) => own.merge(next))},
    );
  }

  Widget _buildList(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final size = widget.size;
    final text = size
        .textIn(data)
        .merge(
          RefractionInputStyle.resolve(
            context,
            _ownStyle(context),
            size,
          )?.textStyle,
        );
    final sized = size == RefractionInputSize.defaultSize
        ? null
        : RefractionMenuStyle(
            itemTextStyle: TextStyle(fontSize: text.fontSize),
          );
    return TextFieldTapRegion(
      child: TapRegion(
        groupId: this,
        child: MenuStyleScope(
          style: widget.menuStyle?.merge(sized) ?? sized,
          child: _ListScope(
            wire: _wire,
            child: PickerListSurface(
              child: Builder(
                builder: (context) => SingleChildScrollView(
                  controller: _scroll,
                  padding: listRoom(MenuLook.of(context)),
                  child: _shown == _BarList.results
                      ? widget.results
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            MenuHeading(widget.recentLabel),
                            ..._wire(_children),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget? _suffix(BuildContext context, RefractionInputStyle? style) {
    final data = RefractionTheme.of(context).data;
    if (_searching) {
      return SearchSpinner(
        color: style?.iconColor ?? data.colors.mutedForeground,
        label: widget.loadingLabel,
      );
    }
    if (controller.text.isEmpty || _fixed) return null;
    final size = widget.size;
    return FieldAction(
      icon: RefractionIcons.close,
      label: widget.clearLabel,
      onPressed: _clear,
      // Part of the bar, whose outline answers the pointer on it too.
      besideText: false,
      hoverColor:
          widget.barStyle?.of(size).hoverIconColor ??
          data
              .componentStyle<RefractionSearchBarStyle>()
              ?.of(size)
              .hoverIconColor ??
          style?.foreground,
      focusRingColor: style?.focusRingColor,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_wanted != _shown) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _syncList());
    }
    final own = _ownStyle(context);
    final style = RefractionInputStyle.resolve(context, own, widget.size);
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
          controller: _panel,
          maxHeight: _maxListHeight,
          panelBuilder: _buildList,
          child: Semantics(
            inputType: SemanticsInputType.search,
            // Its name, also once it holds text: empty, the placeholder says
            // it as the hint of the field.
            label: controller.text.isEmpty ? null : widget.placeholder,
            // A field with a list says whether the list is open.
            expanded: widget.results != null || widget.recentSearches.isNotEmpty
                ? _shown != null
                : null,
            child: RefractionInput(
              controller: controller,
              focusNode: focusNode,
              placeholder: widget.placeholder,
              size: widget.size,
              disabled: widget.disabled,
              readOnly: widget.readOnly,
              onChanged: _onChanged,
              textInputAction: widget.onSearch == null
                  ? null
                  : TextInputAction.search,
              onSubmitted: (_) => _searchNow(),
              style: own,
              prefix: const RefractionIcon(RefractionIcons.search),
              suffix: _suffix(context, style),
            ),
          ),
        ),
      ),
    );
  }
}
