import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/code_text.dart';
import '../internal/editor_parts.dart';
import '../internal/field_frame.dart';
import '../internal/field_text.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'button.dart';

/// An action button displayed in the header of a [RefractionCodeEditor].
class RefractionCodeEditorAction {
  /// The text label for the action.
  final String label;

  /// The callback invoked when the action is tapped.
  final VoidCallback onClick;

  /// Creates a new action with the given [label] and [onClick] handler.
  const RefractionCodeEditorAction({
    required this.label,
    required this.onClick,
  });
}

const Map<String, String> _languageLabels = {
  'js': 'JavaScript',
  'javascript': 'JavaScript',
  'ts': 'TypeScript',
  'typescript': 'TypeScript',
  'jsx': 'JSX',
  'tsx': 'TSX',
  'py': 'Python',
  'python': 'Python',
  'rb': 'Ruby',
  'ruby': 'Ruby',
  'go': 'Go',
  'rust': 'Rust',
  'rs': 'Rust',
  'java': 'Java',
  'cpp': 'C++',
  'c': 'C',
  'cs': 'C#',
  'csharp': 'C#',
  'html': 'HTML',
  'css': 'CSS',
  'json': 'JSON',
  'yaml': 'YAML',
  'yml': 'YAML',
  'md': 'Markdown',
  'markdown': 'Markdown',
  'sql': 'SQL',
  'sh': 'Shell',
  'bash': 'Bash',
  'zsh': 'Zsh',
  'xml': 'XML',
  'toml': 'TOML',
  'swift': 'Swift',
  'kotlin': 'Kotlin',
  'dart': 'Dart',
  'php': 'PHP',
  'lua': 'Lua',
  'r': 'R',
  'scala': 'Scala',
};

String _getLanguageLabel(String lang) {
  final lowerLang = lang.toLowerCase();
  if (_languageLabels.containsKey(lowerLang)) {
    return _languageLabels[lowerLang]!;
  }
  if (lang.isEmpty) return '';
  return lang[0].toUpperCase() + lang.substring(1);
}

/// The look of a [RefractionCodeEditor], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens.
///
/// ```dart
/// RefractionCodeEditor(
///   style: const RefractionCodeEditorStyle(
///     borderRadius: BorderRadius.zero,
///     minHeight: 320,
///   ),
///   controller: controller,
/// )
/// ```
class RefractionCodeEditorStyle
    extends RefractionComponentStyle<RefractionCodeEditorStyle> {
  /// The fill.
  final Color? background;

  /// The fill of a read-only editor.
  final Color? readOnlyBackground;

  /// The placeholder.
  final Color? placeholderColor;

  /// The placeholder of a read-only editor. It is [placeholderColor] by default,
  /// or the theme's muted text.
  final Color? readOnlyPlaceholderColor;

  /// The outline.
  final Color? borderColor;

  /// The outline under the pointer. A read-only editor keeps [borderColor].
  final Color? hoverBorderColor;

  /// The width of the outline and of the line under the header.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The focus ring of the code and of an action.
  final Color? focusRingColor;

  /// The shadow. A read-only editor has none.
  final List<BoxShadow>? shadow;

  /// The height of the code, its [padding] included. More code scrolls inside.
  final double? minHeight;

  /// The room around the code.
  final EdgeInsetsGeometry? padding;

  /// The code, on top of the editor's size in the theme's font for code.
  final TextStyle? codeStyle;

  /// The fill of the header.
  final Color? headerBackground;

  /// The line under the header.
  final Color? headerBorderColor;

  /// The least height of the header.
  final double? headerHeight;

  /// The room at both ends of the header.
  final EdgeInsetsGeometry? headerPadding;

  /// The language, on top of the theme's caption.
  final TextStyle? headerStyle;

  /// An action, on top of the theme's caption.
  final TextStyle? actionStyle;

  /// The text of an action under the pointer.
  final Color? actionHoverForeground;

  /// The fill of an action under the pointer.
  final Color? actionHoverBackground;

  /// The corners of an action.
  final BorderRadius? actionBorderRadius;

  /// Corrections for single sizes. They win over the fields beside them.
  final Map<RefractionCodeEditorSize, RefractionCodeEditorStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionCodeEditorStyle({
    this.background,
    this.readOnlyBackground,
    this.placeholderColor,
    this.readOnlyPlaceholderColor,
    this.borderColor,
    this.hoverBorderColor,
    this.borderWidth,
    this.borderRadius,
    this.focusRingColor,
    this.shadow,
    this.minHeight,
    this.padding,
    this.codeStyle,
    this.headerBackground,
    this.headerBorderColor,
    this.headerHeight,
    this.headerPadding,
    this.headerStyle,
    this.actionStyle,
    this.actionHoverForeground,
    this.actionHoverBackground,
    this.actionBorderRadius,
    this.sizes = const {},
  });

  @override
  RefractionCodeEditorStyle merge(RefractionCodeEditorStyle? other) {
    if (other == null) return this;
    return RefractionCodeEditorStyle(
      background: background ?? other.background,
      readOnlyBackground: readOnlyBackground ?? other.readOnlyBackground,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      readOnlyPlaceholderColor:
          readOnlyPlaceholderColor ?? other.readOnlyPlaceholderColor,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor: hoverBorderColor ?? other.hoverBorderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      shadow: shadow ?? other.shadow,
      minHeight: minHeight ?? other.minHeight,
      padding: padding ?? other.padding,
      codeStyle: other.codeStyle?.merge(codeStyle) ?? codeStyle,
      headerBackground: headerBackground ?? other.headerBackground,
      headerBorderColor: headerBorderColor ?? other.headerBorderColor,
      headerHeight: headerHeight ?? other.headerHeight,
      headerPadding: headerPadding ?? other.headerPadding,
      headerStyle: other.headerStyle?.merge(headerStyle) ?? headerStyle,
      actionStyle: other.actionStyle?.merge(actionStyle) ?? actionStyle,
      actionHoverForeground:
          actionHoverForeground ?? other.actionHoverForeground,
      actionHoverBackground:
          actionHoverBackground ?? other.actionHoverBackground,
      actionBorderRadius: actionBorderRadius ?? other.actionBorderRadius,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }

  /// The style of an editor in one size: the corrections for it, then the fields
  /// that hold for every size.
  RefractionCodeEditorStyle of(RefractionCodeEditorSize size) =>
      sizes[size]?.merge(this) ?? this;

  /// The style of an editor in [context], with [own] before the theme's.
  static RefractionCodeEditorStyle? resolve(
    BuildContext context,
    RefractionCodeEditorStyle? own,
    RefractionCodeEditorSize size,
  ) {
    final themed = RefractionTheme.of(
      context,
    ).data.componentStyle<RefractionCodeEditorStyle>()?.of(size);
    return own?.of(size).merge(themed) ?? themed;
  }
}

/// The size of the code in a [RefractionCodeEditor].
enum RefractionCodeEditorSize {
  /// As small as the theme's caption.
  sm,

  /// As large as the theme's body text.
  defaultSize,

  /// One step larger.
  lg,
}

/// A field for code: plain text in the theme's font for code, under a header
/// with the language and your actions (e.g. for copying).
///
/// Tab indents by two spaces. Shift and Tab goes back to what is before the
/// editor, and Escape and then Tab goes on to what is after it, so nobody is
/// caught in the code. The code runs from left to right on every page.
///
/// ```dart
/// RefractionCodeEditor(
///   language: 'sql',
///   initialValue: 'SELECT name FROM customers;',
///   onChanged: (code) => query = code,
///   actions: [RefractionCodeEditorAction(label: 'Run', onClick: _run)],
/// )
/// ```
///
/// Mirrors the core `@refraction-ui/code-editor` component from the web.
class RefractionCodeEditor extends StatefulWidget {
  /// Optional externally-managed controller.
  final TextEditingController? controller;

  /// The code at the start, for an editor without a [controller].
  final String? initialValue;

  /// Hint text shown when the field is empty.
  final String? placeholder;

  /// The programming language identifier (e.g., 'ts', 'python', 'dart').
  final String language;

  /// When true, the code can be read and copied, not changed.
  final bool readOnly;

  /// The theme it is drawn in, which is the one around it by default. Give it
  /// the dark theme of your app for an editor that is dark on every page.
  final RefractionThemeData? theme;

  /// The size of the code.
  final RefractionCodeEditorSize size;

  /// What a screen reader calls the code. By default it says the language.
  final String? semanticLabel;

  /// Optional list of actions rendered in the top-right header area.
  final List<RefractionCodeEditorAction>? actions;

  /// Called on every keystroke with the current text.
  final ValueChanged<String>? onChanged;

  /// The look of this editor. It comes before the theme's
  /// [RefractionCodeEditorStyle].
  final RefractionCodeEditorStyle? style;

  /// Creates a [RefractionCodeEditor].
  const RefractionCodeEditor({
    super.key,
    this.controller,
    this.initialValue,
    this.placeholder,
    this.language = 'plaintext',
    this.readOnly = false,
    this.theme,
    this.size = RefractionCodeEditorSize.defaultSize,
    this.semanticLabel,
    this.actions,
    this.onChanged,
    this.style,
  }) : assert(
         controller == null || initialValue == null,
         'A controller holds its own text: give it the first one.',
       );

  @override
  State<RefractionCodeEditor> createState() => _RefractionCodeEditorState();
}

class _RefractionCodeEditorState extends State<RefractionCodeEditor> {
  late TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  /// Whether the last key was Escape, after which Tab leaves the code.
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _controller =
        widget.controller ?? _TabStopController(text: widget.initialValue);
    _focusNode.addListener(_onFocus);
  }

  void _onFocus() => setState(() {
    if (!_focusNode.hasFocus) _leaving = false;
  });

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final leaving = _leaving;
    _leaving = event.logicalKey == LogicalKeyboardKey.escape;
    final keys = HardwareKeyboard.instance;
    if (event.logicalKey != LogicalKeyboardKey.tab ||
        leaving ||
        widget.readOnly ||
        keys.isShiftPressed ||
        keys.isControlPressed ||
        keys.isAltPressed ||
        keys.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    const indent = '  ';
    final TextEditingValue(:text, :selection) = _controller.value;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    _controller.value = TextEditingValue(
      text: text.replaceRange(start, end, indent),
      selection: TextSelection.collapsed(offset: start + indent.length),
    );
    widget.onChanged?.call(_controller.text);
    return KeyEventResult.handled;
  }

  @override
  void didUpdateWidget(RefractionCodeEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      if (oldWidget.controller == null) _controller.dispose();
      _controller = widget.controller ?? _TabStopController();
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RefractionTheme(
    data: widget.theme ?? RefractionTheme.of(context).data,
    child: Builder(builder: _editor),
  );

  Widget _editor(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final type = data.resolvedTypography;
    final style = RefractionCodeEditorStyle.resolve(
      context,
      widget.style,
      widget.size,
    );

    final radius = style?.borderRadius ?? BorderRadius.circular(data.radiusSm);
    final borderWidth = style?.borderWidth ?? data.lineWidth;
    final role = switch (widget.size) {
      RefractionCodeEditorSize.sm => type.caption,
      RefractionCodeEditorSize.defaultSize => type.body,
      RefractionCodeEditorSize.lg => type.body.copyWith(
        fontSize: type.body.fontSize! * 8 / 7,
      ),
    };
    final code = wholeLines(
      codeText(
        data,
        role,
      ).copyWith(color: colors.foreground, height: 1.6).merge(style?.codeStyle),
    );
    final padding = style?.padding ?? EdgeInsets.all(data.spacingMd);
    final actions = widget.actions ?? const [];
    final language = _getLanguageLabel(widget.language);

    return FieldFrame(
      focused: _focusNode.hasFocus,
      disabled: false,
      readOnly: widget.readOnly,
      onTap: _focusNode.requestFocus,
      background: widget.readOnly
          ? style?.readOnlyBackground ?? colors.surfaceSubtle
          : style?.background,
      borderColor: style?.borderColor,
      hoverBorderColor: style?.hoverBorderColor,
      focusRingColor: style?.focusRingColor,
      borderWidth: borderWidth,
      borderRadius: radius,
      shadow: widget.readOnly ? null : style?.shadow ?? fieldShadow(data),
      child: ClipRRect(
        // Inside the outline, so that the header follows its inner edge.
        borderRadius: radius - BorderRadius.circular(borderWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            MouseRegion(
              cursor: SystemMouseCursors.basic,
              child: Container(
                constraints: BoxConstraints(
                  minHeight: style?.headerHeight ?? data.rowHeight,
                ),
                padding:
                    style?.headerPadding ??
                    EdgeInsetsDirectional.only(
                      start: data.spacingMd,
                      // An action's fill reaches past the edge of the code,
                      // its text does not.
                      end: actions.isEmpty ? data.spacingMd : data.spacingXs,
                    ),
                decoration: BoxDecoration(
                  color: style?.headerBackground ?? colors.surfaceSubtle,
                  border: Border(
                    bottom: BorderSide(
                      color: style?.headerBorderColor ?? colors.border,
                      width: borderWidth,
                    ),
                  ),
                ),
                child: Row(
                  spacing: 2,
                  children: [
                    Expanded(
                      child: Text(
                        language,
                        style: type.caption
                            .copyWith(color: colors.mutedForeground)
                            .merge(style?.headerStyle),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    for (final action in actions) _action(data, style, action),
                  ],
                ),
              ),
            ),
            // As high as this, whatever the code: more of it scrolls inside.
            SizedBox(
              height: style?.minHeight ?? 200,
              child: Padding(
                padding: padding,
                child: Focus(
                  canRequestFocus: false,
                  skipTraversal: true,
                  includeSemantics: false,
                  onKeyEvent: _onKeyEvent,
                  child: EditorTextTheme(
                    child: ValueListenableBuilder(
                      valueListenable: _controller,
                      builder: (context, value, field) {
                        final hint = value.text.isEmpty
                            ? widget.placeholder
                            : null;
                        return MergeSemantics(
                          child: Semantics(
                            label:
                                widget.semanticLabel ??
                                'Code editor - $language',
                            // Said after the name, as no part of it.
                            hint: hint,
                            child: Stack(
                              children: [
                                if (hint != null)
                                  Positioned.fill(
                                    child: IgnorePointer(
                                      child: ExcludeSemantics(
                                        child: Text(
                                          hint,
                                          textDirection: TextDirection.ltr,
                                          textAlign: TextAlign.left,
                                          style: fieldText(code).copyWith(
                                            color: widget.readOnly
                                                ? style?.readOnlyPlaceholderColor ??
                                                      style?.placeholderColor ??
                                                      colors.mutedForeground
                                                : style?.placeholderColor ??
                                                      colors.placeholder,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                // Keyed, so that the field keeps its state,
                                // and its undo, as the hint comes and goes.
                                Positioned.fill(
                                  key: const ValueKey('code'),
                                  child: field!,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        style: fieldText(code),
                        cursorColor: colors.primary,
                        readOnly: widget.readOnly,
                        onChanged: widget.onChanged,
                        maxLines: null,
                        expands: true,
                        textAlign: TextAlign.left,
                        textAlignVertical: TextAlignVertical.top,
                        textDirection: TextDirection.ltr,
                        keyboardType: TextInputType.multiline,
                        autocorrect: false,
                        enableSuggestions: false,
                        smartDashesType: SmartDashesType.disabled,
                        smartQuotesType: SmartQuotesType.disabled,
                        decoration: const InputDecoration.collapsed(
                          hintText: null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _action(
    RefractionThemeData data,
    RefractionCodeEditorStyle? style,
    RefractionCodeEditorAction action,
  ) {
    final colors = data.colors;
    final own = style?.actionStyle?.color;
    return RefractionButton(
      variant: RefractionButtonVariant.ghost,
      size: RefractionButtonSize.xs,
      onPressed: action.onClick,
      style: RefractionButtonStyle(
        hoverBackground:
            style?.actionHoverBackground ??
            colors.foreground.withValues(alpha: 0.07),
        foreground: own ?? colors.mutedForeground,
        hoverForeground: style?.actionHoverForeground ?? colors.foreground,
        focusRingColor: style?.focusRingColor,
        // The frame clips, so the ring lies inside.
        focusRingInside: true,
        borderRadius:
            style?.actionBorderRadius ??
            BorderRadius.circular(math.max(0, data.buttonRadius - 2)),
        textStyle: style?.actionStyle,
      ),
      child: Text(action.label),
    );
  }
}

/// Draws a tab as far as the next tab stop, two columns apart, as the web's
/// field does. The text keeps its tab: each is drawn as one space of the right
/// width, so that every offset into the text stays where it is.
class _TabStopController extends TextEditingController {
  static const int _tabSize = 2;

  _TabStopController({super.text});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final span = super.buildTextSpan(
      context: context,
      style: style,
      withComposing: withComposing,
    );
    if (!text.contains('\t')) return span;
    final painter = TextPainter(
      text: TextSpan(text: '0', style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final column = painter.width;
    painter.dispose();

    var at = 0;
    TextSpan stops(TextSpan span) {
      final pieces = <InlineSpan>[];
      final buffer = StringBuffer();
      void flush() {
        if (buffer.isEmpty) return;
        pieces.add(TextSpan(text: buffer.toString()));
        buffer.clear();
      }

      for (final unit in (span.text ?? '').split('')) {
        if (unit == '\t') {
          flush();
          final columns = _tabSize - at % _tabSize;
          pieces.add(
            TextSpan(
              text: ' ',
              style: TextStyle(
                letterSpacing:
                    (style?.letterSpacing ?? 0) + (columns - 1) * column,
              ),
            ),
          );
          at += columns;
        } else {
          buffer.write(unit);
          at = unit == '\n' ? 0 : at + 1;
        }
      }
      flush();
      return TextSpan(
        style: span.style,
        children: [
          ...pieces,
          for (final child in span.children ?? const <InlineSpan>[])
            stops(child as TextSpan),
        ],
      );
    }

    return stops(span);
  }
}
