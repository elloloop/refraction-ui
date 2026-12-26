import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/announce.dart';
import '../internal/code_text.dart';
import '../internal/keyboard_scroll_region.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';

/// The look of a [RefractionCodeBlock], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens. The copy button is a
/// [RefractionButton] and takes its look from the theme's button style.
///
/// ```dart
/// RefractionCodeBlock(
///   style: const RefractionCodeBlockStyle(
///     borderRadius: BorderRadius.zero,
///     codeStyle: TextStyle(fontSize: 13),
///   ),
///   code: source,
/// )
/// ```
class RefractionCodeBlockStyle
    extends RefractionComponentStyle<RefractionCodeBlockStyle> {
  /// The fill.
  final Color? background;

  /// The outline, and the line under the header.
  final Color? borderColor;

  /// The width of both.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadow. There is none by default.
  final List<BoxShadow>? shadow;

  /// The room around the code. It scrolls with the code.
  final EdgeInsetsGeometry? padding;

  /// The code, on top of the theme's body in its font for code.
  final TextStyle? codeStyle;

  /// The fill of the header.
  final Color? headerBackground;

  /// The least height of the header.
  final double? headerHeight;

  /// The language, on top of the theme's caption.
  final TextStyle? headerStyle;

  /// The copy button. Its [RefractionButtonStyle.foreground] is also the color
  /// of its icon.
  final RefractionButtonStyle? copyButtonStyle;

  /// The copy button once the code is copied.
  final Color? copiedColor;

  /// Creates a style. Everything is optional.
  const RefractionCodeBlockStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.codeStyle,
    this.headerBackground,
    this.headerHeight,
    this.headerStyle,
    this.copyButtonStyle,
    this.copiedColor,
  });

  @override
  RefractionCodeBlockStyle merge(RefractionCodeBlockStyle? other) {
    if (other == null) return this;
    return RefractionCodeBlockStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      codeStyle: other.codeStyle?.merge(codeStyle) ?? codeStyle,
      headerBackground: headerBackground ?? other.headerBackground,
      headerHeight: headerHeight ?? other.headerHeight,
      headerStyle: other.headerStyle?.merge(headerStyle) ?? headerStyle,
      copyButtonStyle:
          copyButtonStyle?.merge(other.copyButtonStyle) ??
          other.copyButtonStyle,
      copiedColor: copiedColor ?? other.copiedColor,
    );
  }
}

/// A component that renders a block of code with a monospaced font,
/// a slightly darker background, and an optional copy button.
///
/// Long lines scroll sideways, with the arrow keys too.
class RefractionCodeBlock extends StatefulWidget {
  /// The string of code to display.
  final String code;

  /// The language identifier, displayed at the top left of the block.
  final String? language;

  /// Whether to show the copy button at the top right of the block.
  /// Defaults to true.
  final bool showCopyButton;

  /// What a screen reader calls the code, said when it takes the focus to be
  /// scrolled with the arrow keys. The [language] by default, else "Code".
  final String? semanticLabel;

  /// The look of this block. It comes before the theme's
  /// [RefractionCodeBlockStyle].
  final RefractionCodeBlockStyle? style;

  /// Creates a [RefractionCodeBlock].
  const RefractionCodeBlock({
    super.key,
    required this.code,
    this.language,
    this.showCopyButton = true,
    this.semanticLabel,
    this.style,
  });

  @override
  State<RefractionCodeBlock> createState() => _RefractionCodeBlockState();
}

class _RefractionCodeBlockState extends State<RefractionCodeBlock> {
  final ScrollController _scroll = ScrollController();
  Timer? _reset;

  bool get _copied => _reset?.isActive ?? false;

  @override
  void dispose() {
    _reset?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) return;
    announce(context, 'Copied');
    _reset?.cancel();
    setState(() {
      _reset = Timer(const Duration(seconds: 2), () => setState(() {}));
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final type = data.resolvedTypography;
    final style = RefractionComponentStyle.resolve(context, widget.style);

    final radius = style?.borderRadius ?? BorderRadius.circular(data.radiusMd);
    final line = BorderSide(
      color: style?.borderColor ?? colors.border,
      width: style?.borderWidth ?? data.borderWidth,
    );
    final language = widget.language;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: style?.background ?? colors.surfaceSubtle,
        borderRadius: radius,
        border: Border.fromBorderSide(line),
        boxShadow: style?.shadow,
      ),
      child: ClipRRect(
        // Inside the outline, so that the header follows its inner edge.
        borderRadius: radius - BorderRadius.circular(line.width),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (language != null || widget.showCopyButton)
              Container(
                constraints: BoxConstraints(
                  minHeight: style?.headerHeight ?? data.controlHeightMd,
                ),
                padding: EdgeInsetsDirectional.only(
                  start: data.spacingLg,
                  // The button's fill reaches past the edge of the code, its
                  // text does not.
                  end: widget.showCopyButton ? data.spacingSm : data.spacingLg,
                ),
                decoration: BoxDecoration(
                  color: style?.headerBackground,
                  border: Border(bottom: line),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: language == null
                          ? const SizedBox.shrink()
                          : Text(
                              language,
                              style: type.caption
                                  .copyWith(
                                    color: colors.mutedForeground,
                                    fontWeight: FontWeight.w500,
                                  )
                                  .merge(style?.headerStyle),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                    ),
                    if (widget.showCopyButton) _copyButton(context, style),
                  ],
                ),
              ),
            KeyboardScrollRegion(
              horizontal: _scroll,
              semanticLabel: widget.semanticLabel ?? widget.language ?? 'Code',
              child: SingleChildScrollView(
                controller: _scroll,
                scrollDirection: Axis.horizontal,
                padding:
                    style?.padding ??
                    EdgeInsets.symmetric(
                      horizontal: data.spacingLg,
                      vertical: data.spacingMd,
                    ),
                child: Text(
                  widget.code,
                  softWrap: false,
                  style: codeText(
                    data,
                    type.body,
                  ).copyWith(color: colors.foreground).merge(style?.codeStyle),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _copyButton(BuildContext context, RefractionCodeBlockStyle? style) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final copied = style?.copiedColor ?? colors.successText;
    final quiet = RefractionButtonStyle(
      foreground: colors.mutedForeground,
      hoverForeground: colors.accentForeground,
      height: data.controlHeightSm - data.spacingXs,
      padding: EdgeInsets.symmetric(horizontal: data.spacingSm),
    );
    final own = style?.copyButtonStyle?.merge(quiet) ?? quiet;
    return RefractionButton(
      variant: RefractionButtonVariant.ghost,
      size: RefractionButtonSize.sm,
      onPressed: _copy,
      style: _copied
          ? RefractionButtonStyle(
              foreground: copied,
              // The pointer is still over it; its fill would dull the color.
              hoverBackground: Colors.transparent,
            ).merge(own)
          : own,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: data.spacingXs,
        children: [
          Icon(
            _copied ? Icons.check : Icons.copy,
            size: data.resolvedTypography.body.fontSize,
          ),
          Semantics(
            liveRegion: needsLiveRegion(context),
            child: Text(_copied ? 'Copied' : 'Copy'),
          ),
        ],
      ),
    );
  }
}
