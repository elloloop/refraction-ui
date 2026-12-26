import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../internal/field_frame.dart';
import '../internal/field_text.dart';
import '../internal/shortcut_rows.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'dialog.dart';
import 'input.dart';
import 'keycap.dart';

/// One shortcut that a [RefractionShortcutsDialog] lists.
class RefractionShortcutEntry {
  /// The keys pressed together: `['Mod', 'K']`, `['?']`. `Mod` is Command on
  /// an Apple keyboard and Ctrl on any other.
  final List<String> keys;

  /// What the shortcut does. Two entries with the same words and [group] are
  /// one row with two combinations.
  final String description;

  /// The heading that it is listed under.
  final String? group;

  /// Creates an entry.
  const RefractionShortcutEntry({
    required this.keys,
    required this.description,
    this.group,
  });
}

/// The words that a [RefractionShortcutsDialog] shows and says.
class RefractionShortcutsDialogMessages {
  /// The heading of the dialog.
  final String title;

  /// The line under it.
  final String description;

  /// The name of the search field.
  final String searchLabel;

  /// The hint in the search field.
  final String searchPlaceholder;

  /// Shown when the search finds nothing.
  final String empty;

  /// The button that closes the dialog.
  final String close;

  /// What the dialog's own shortcuts are listed as.
  final String openShortcut;

  /// The word between two combinations of one row.
  final String alternative;

  /// The heading of entries that name no group.
  final String generalGroup;

  /// Said after a search, with the number of rows left.
  final String Function(int count) resultCount;

  /// Creates a set of words, English unless said otherwise.
  const RefractionShortcutsDialogMessages({
    this.title = 'Keyboard shortcuts',
    this.description = 'Press a combination anywhere outside a text field.',
    this.searchLabel = 'Search shortcuts',
    this.searchPlaceholder = 'Search by action or key…',
    this.empty = 'No shortcuts match your search.',
    this.close = 'Close',
    this.openShortcut = 'Show keyboard shortcuts',
    this.alternative = 'or',
    this.generalGroup = 'General',
    this.resultCount = _count,
  });

  static String _count(int count) =>
      count == 1 ? '1 shortcut' : '$count shortcuts';
}

/// The look of a [RefractionShortcutsDialog], down to the pixel.
///
/// What [dialog] leaves out comes from the theme's own [RefractionDialogStyle],
/// what [search] leaves out from its [RefractionInputStyle], and the rest from
/// its tokens. The keys have the look of every [RefractionKeycap].
class RefractionShortcutsDialogStyle
    extends RefractionComponentStyle<RefractionShortcutsDialogStyle> {
  /// The dialog itself: its fill, corners, title and so on.
  final RefractionDialogStyle? dialog;

  /// The search field.
  final RefractionInputStyle? search;

  /// How high the list is, on a screen with room for it.
  final double? height;

  /// The heading of a group, on top of the theme's caption text.
  final TextStyle? headingStyle;

  /// What a shortcut does, on top of the theme's body text.
  final TextStyle? rowStyle;

  /// The line between two rows.
  final Color? dividerColor;

  /// The room around a row.
  final EdgeInsetsGeometry? rowPadding;

  /// Creates a style. Everything is optional.
  const RefractionShortcutsDialogStyle({
    this.dialog,
    this.search,
    this.height,
    this.headingStyle,
    this.rowStyle,
    this.dividerColor,
    this.rowPadding,
  });

  @override
  RefractionShortcutsDialogStyle merge(RefractionShortcutsDialogStyle? other) {
    if (other == null) return this;
    return RefractionShortcutsDialogStyle(
      dialog: dialog?.merge(other.dialog) ?? other.dialog,
      search: search?.merge(other.search) ?? other.search,
      height: height ?? other.height,
      headingStyle: other.headingStyle?.merge(headingStyle) ?? headingStyle,
      rowStyle: other.rowStyle?.merge(rowStyle) ?? rowStyle,
      dividerColor: dividerColor ?? other.dividerColor,
      rowPadding: rowPadding ?? other.rowPadding,
    );
  }
}

/// Keyboard shortcut help: every shortcut, grouped, with a search.
///
/// Around a screen, it opens on ⌘/ (Ctrl+/ on other keyboards) and on `?`,
/// unless the keys are being typed into a text field or another route is on
/// top. [show] opens it from a button.
///
/// ```dart
/// RefractionShortcutsDialog(
///   shortcuts: const [
///     RefractionShortcutEntry(keys: ['Mod', 'K'], description: 'Search'),
///   ],
///   child: const Editor(),
/// )
/// ```
class RefractionShortcutsDialog extends StatefulWidget {
  /// What it lists.
  final List<RefractionShortcutEntry> shortcuts;

  /// The screen that its keys work on.
  final Widget child;

  /// Whether ⌘/ and `?` open it; it then lists them too.
  final bool openShortcut;

  /// Whose keyboard, by default the one the app runs on.
  final RefractionKeyPlatform? platform;

  /// Headings listed first, in this order; by default the general one.
  final List<String>? groupOrder;

  /// The words that it shows.
  final RefractionShortcutsDialogMessages messages;

  /// The look of this one dialog, before the theme's own.
  final RefractionShortcutsDialogStyle? style;

  /// Creates the help around [child].
  const RefractionShortcutsDialog({
    super.key,
    required this.shortcuts,
    required this.child,
    this.openShortcut = true,
    this.platform,
    this.groupOrder,
    this.messages = const RefractionShortcutsDialogMessages(),
    this.style,
  });

  /// Opens the list. It closes on Escape, on a press outside and on its close
  /// button, and the focus goes back to where it was.
  static Future<void> show(
    BuildContext context, {
    required List<RefractionShortcutEntry> shortcuts,
    bool listOpenShortcut = false,
    RefractionKeyPlatform? platform,
    List<String>? groupOrder,
    RefractionShortcutsDialogMessages messages =
        const RefractionShortcutsDialogMessages(),
    RefractionShortcutsDialogStyle? style,
  }) {
    final resolved = RefractionComponentStyle.resolve(context, style);
    const wide = RefractionDialogStyle(maxWidth: 672);
    final dialog = resolved?.dialog?.merge(wide) ?? wide;
    return RefractionDialog.show<void>(
      context: context,
      style: dialog,
      title: Text(messages.title),
      content: SizedBox(
        width: dialog.maxWidth,
        height: resolved?.height ?? 480,
        child: _ShortcutList(
          shortcuts: [
            ...shortcuts,
            if (listOpenShortcut)
              for (final keys in const [
                ['Mod', '/'],
                ['?'],
              ])
                RefractionShortcutEntry(
                  keys: keys,
                  description: messages.openShortcut,
                ),
          ],
          platform: platform ?? RefractionKeyPlatform.current,
          groupOrder: groupOrder ?? [messages.generalGroup],
          messages: messages,
          style: resolved,
        ),
      ),
      actions: [
        Builder(
          builder: (context) => RefractionButton(
            variant: RefractionButtonVariant.outline,
            onPressed: () => Navigator.of(context).pop(),
            child: Text(messages.close),
          ),
        ),
      ],
    );
  }

  @override
  State<RefractionShortcutsDialog> createState() =>
      _RefractionShortcutsDialogState();
}

class _RefractionShortcutsDialogState extends State<RefractionShortcutsDialog> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _isOpenEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final keyboard = HardwareKeyboard.instance;
    final control = keyboard.isControlPressed;
    final meta = keyboard.isMetaPressed;
    if (keyboard.isAltPressed) return false;
    // "?" takes Shift on most layouts, so Shift does not count for it.
    if (event.character == '?') return !control && !meta;
    final apple =
        (widget.platform ?? RefractionKeyPlatform.current) ==
        RefractionKeyPlatform.apple;
    return event.logicalKey == LogicalKeyboardKey.slash &&
        !keyboard.isShiftPressed &&
        (apple ? meta && !control : control && !meta);
  }

  bool _onKey(KeyEvent event) {
    if (!widget.openShortcut || !_isOpenEvent(event)) return false;
    final typing =
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorStateOfType<EditableTextState>() !=
        null;
    // Not while typing, nor over a dialog, its own included.
    if (typing || !(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    RefractionShortcutsDialog.show(
      context,
      shortcuts: widget.shortcuts,
      listOpenShortcut: true,
      platform: widget.platform,
      groupOrder: widget.groupOrder,
      messages: widget.messages,
      style: widget.style,
    );
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The search field and the rows under it.
class _ShortcutList extends StatefulWidget {
  const _ShortcutList({
    required this.shortcuts,
    required this.platform,
    required this.groupOrder,
    required this.messages,
    required this.style,
  });

  final List<RefractionShortcutEntry> shortcuts;
  final RefractionKeyPlatform platform;
  final List<String> groupOrder;
  final RefractionShortcutsDialogMessages messages;

  /// A resolved one.
  final RefractionShortcutsDialogStyle? style;

  @override
  State<_ShortcutList> createState() => _ShortcutListState();
}

class _ShortcutListState extends State<_ShortcutList> {
  final _searchFocus = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(_onSearchFocus);
  }

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  void _onSearchFocus() => setState(() {});

  bool get _apple => widget.platform == RefractionKeyPlatform.apple;

  List<(String, List<ShortcutRow>)> _sections() => shortcutSections(
    [
      for (final entry in widget.shortcuts)
        (keys: entry.keys, description: entry.description, group: entry.group),
    ],
    apple: _apple,
    defaultGroup: widget.messages.generalGroup,
    groupOrder: widget.groupOrder,
    query: _query,
  );

  void _search(String query) {
    setState(() => _query = query);
    final count = _sections().fold(
      0,
      (sum, section) => sum + section.$2.length,
    );
    SemanticsService.sendAnnouncement(
      View.of(context),
      widget.messages.resultCount(count),
      Directionality.of(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = widget.style;
    final muted = theme.resolvedTypography.body.copyWith(
      color: colors.mutedForeground,
    );
    // The rows scroll away under the search, so it has the dialog's fill.
    final fill =
        RefractionComponentStyle.resolve(context, style?.dialog)?.background ??
        colors.popover;
    // A heading is a String, a row under it a ShortcutRow.
    final items = <Object>[
      for (final (group, rows) in _sections()) ...[group, ...rows],
    ];
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(bottom: theme.spacingLg),
            child: Text(
              widget.messages.description,
              style: DefaultTextStyle.of(context).style,
            ),
          ),
        ),
        PinnedHeaderSliver(
          child: ColoredBox(
            color: fill,
            child: Padding(
              padding: EdgeInsets.only(bottom: theme.spacingXs),
              child: _searchField(context),
            ),
          ),
        ),
        if (items.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: theme.spacingXl * 2),
              child: Text(
                widget.messages.empty,
                style: muted,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        SliverList.builder(
          itemCount: items.length,
          itemBuilder: (context, index) => switch (items[index]) {
            final ShortcutRow row => _row(
              context,
              row,
              last: index + 1 == items.length || items[index + 1] is String,
            ),
            final heading => Semantics(
              header: true,
              child: Padding(
                padding: EdgeInsets.only(
                  top: index == 0 ? theme.spacingMd : theme.spacingXl,
                  bottom: theme.spacingXs,
                ),
                child: Text(
                  '$heading',
                  style: theme.resolvedTypography.caption
                      .copyWith(
                        color: colors.mutedForeground,
                        fontWeight: FontWeight.w600,
                      )
                      .merge(style?.headingStyle),
                ),
              ),
            ),
          },
        ),
      ],
    );
  }

  Widget _searchField(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(
      context,
      widget.style?.search,
    );
    final text = fieldText(
      theme.resolvedTypography.body.merge(style?.textStyle),
    );
    return FieldFrame(
      focused: _searchFocus.hasFocus,
      disabled: false,
      onTap: _searchFocus.requestFocus,
      background: style?.background,
      borderColor: style?.borderColor,
      hoverBorderColor: style?.hoverBorderColor,
      focusRingColor: style?.focusRingColor,
      borderWidth: style?.borderWidth,
      borderRadius: style?.borderRadius,
      minHeight: style?.height ?? theme.controlHeightMd,
      padding:
          style?.padding ??
          EdgeInsets.symmetric(
            horizontal: theme.spacingMd,
            vertical: theme.spacingXs,
          ),
      shadow: style?.shadow,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: widget.messages.searchLabel,
              child: TextField(
                focusNode: _searchFocus,
                autofocus: true,
                autocorrect: false,
                onChanged: _search,
                style: text.copyWith(
                  color: style?.foreground ?? colors.foreground,
                ),
                cursorColor: colors.primary,
                decoration: InputDecoration.collapsed(
                  hintText: widget.messages.searchPlaceholder,
                  hintStyle: text.copyWith(
                    color: style?.placeholderColor ?? colors.placeholder,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, ShortcutRow row, {required bool last}) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final alternative = widget.messages.alternative;
    return MergeSemantics(
      child: Semantics(
        label:
            '${row.description}, '
            '${row.keysLabel(alternative, apple: _apple)}',
        excludeSemantics: true,
        child: Container(
          width: double.infinity,
          padding:
              widget.style?.rowPadding ??
              EdgeInsets.symmetric(vertical: theme.spacingSm),
          decoration: BoxDecoration(
            border: last || theme.borderWidth == 0
                ? null
                : Border(
                    bottom: BorderSide(
                      color: widget.style?.dividerColor ?? colors.border,
                      width: theme.borderWidth,
                    ),
                  ),
          ),
          // The keys drop under the words when both do not fit on a line.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: theme.spacingLg,
            runSpacing: theme.spacingSm,
            children: [
              Text(
                row.description,
                style: type.body
                    .copyWith(color: colors.popoverForeground)
                    .merge(widget.style?.rowStyle),
              ),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: theme.spacingSm,
                runSpacing: theme.spacingXs,
                children: [
                  for (final (index, combo) in row.combos.indexed) ...[
                    if (index > 0)
                      Text(
                        alternative,
                        style: type.caption.copyWith(
                          color: colors.mutedForeground,
                        ),
                      ),
                    Wrap(
                      // A combination reads left to right in any language.
                      textDirection: TextDirection.ltr,
                      spacing: theme.spacingXs,
                      runSpacing: theme.spacingXs,
                      children: [
                        for (final key in combo)
                          RefractionKeycap(
                            size: RefractionKeycapSize.sm,
                            legend: RefractionKeyLegend(
                              key,
                              platform: widget.platform,
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
