import 'package:flutter/widgets.dart';

import '../internal/focus_ring.dart';
import '../internal/press_actions.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionSkipToContent]. What a field leaves out comes from
/// the theme's tokens.
class RefractionSkipToContentStyle
    extends RefractionComponentStyle<RefractionSkipToContentStyle> {
  /// The fill.
  final Color? background;

  /// The label.
  final Color? foreground;

  /// The line around it.
  final Color? borderColor;

  /// The width of that line.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The room around the label.
  final EdgeInsetsGeometry? padding;

  /// The least height of the link. A long label or a large text makes it
  /// higher.
  final double? height;

  /// How far it stands from the edges of the screen.
  final double? offset;

  /// The old name of [offset].
  @Deprecated('Use offset')
  final double? inset;

  /// The label, on top of the theme's text.
  final TextStyle? textStyle;

  /// The shadow below it.
  final List<BoxShadow>? shadow;

  /// The focus ring.
  final Color? focusRingColor;

  /// The time it takes to slide in and out.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionSkipToContentStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.padding,
    this.height,
    double? offset,
    @Deprecated('Use offset') this.inset,
    this.textStyle,
    this.shadow,
    this.focusRingColor,
    this.duration,
    // ignore: deprecated_member_use_from_same_package
  }) : offset = offset ?? inset;

  @override
  RefractionSkipToContentStyle merge(RefractionSkipToContentStyle? other) {
    if (other == null) return this;
    return RefractionSkipToContentStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      height: height ?? other.height,
      offset: offset ?? other.offset,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      shadow: shadow ?? other.shadow,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
    );
  }
}

/// The first link of a screen. It takes a person who uses the keyboard past the
/// navigation, straight to the content. Nobody sees it until it has the focus:
/// it then slides in at the top. A screen reader has it all along, where it
/// stands among the other widgets. Enter follows it, as a link.
///
/// Tell a screen reader which part is the content with a [Semantics] of the
/// role [SemanticsRole.main] around it.
///
/// ```dart
/// Stack(
///   children: [
///     RefractionSkipToContent(targetNode: contentNode),
///     Column(
///       children: [
///         navigation,
///         Semantics(
///           role: SemanticsRole.main,
///           child: Focus(focusNode: contentNode, child: content),
///         ),
///       ],
///     ),
///   ],
/// )
/// ```
class RefractionSkipToContent extends StatefulWidget {
  /// The node of the content, which gets the focus when the link is followed.
  final FocusNode targetNode;

  /// What the link says.
  final String label;

  /// Called when the link is followed, before the content gets the focus.
  final VoidCallback? onSkip;

  /// The look of this one link, before the theme's own style for it.
  final RefractionSkipToContentStyle? style;

  /// Creates a link that shows only while it has the keyboard's focus.
  const RefractionSkipToContent({
    super.key,
    required this.targetNode,
    this.label = 'Skip to main content',
    this.onSkip,
    this.style,
  });

  @override
  State<RefractionSkipToContent> createState() =>
      _RefractionSkipToContentState();
}

class _RefractionSkipToContentState extends State<RefractionSkipToContent>
    with SingleTickerProviderStateMixin {
  final FocusNode _focusNode = FocusNode(debugLabel: 'SkipToContent');
  final OverlayPortalController _portalController = OverlayPortalController();
  late AnimationController _animationController;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this);
    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.dismissed) {
        _portalController.hide();
      }
    });

    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
    _animationController.duration = motionOf(
      context,
      RefractionComponentStyle.resolve(context, widget.style)?.duration,
    );
    if (_focusNode.hasFocus) {
      _portalController.show();
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _activate() {
    widget.onSkip?.call();
    widget.targetNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    // Keys are heard without a node for them: one without any room would take
    // the link's own node with it when it is left out.
    return Shortcuts(
      shortcuts: linkShortcuts,
      includeSemantics: false,
      child: FocusableActionDetector(
        focusNode: _focusNode,
        actions: linkActions(_activate),
        includeFocusSemantics: false,
        child: Stack(
          clipBehavior: Clip.none,
          children: [_overlayLink(), _spokenLink()],
        ),
      ),
    );
  }

  /// The link as a screen reader has it, also while nobody sees it. It takes no
  /// room: a node without any size would be left out.
  Widget _spokenLink() => SizedBox.shrink(
    child: OverflowBox(
      alignment: AlignmentDirectional.topStart,
      minWidth: 0,
      minHeight: 0,
      maxWidth: 1,
      maxHeight: 1,
      child: Semantics(
        container: true,
        link: true,
        focusable: true,
        focused: _isFocused,
        label: widget.label,
        onTap: _activate,
        onFocus: _focusNode.requestFocus,
        child: const SizedBox.square(dimension: 1),
      ),
    ),
  );

  /// The link that is seen, above the screen.
  Widget _overlayLink() => OverlayPortal(
    controller: _portalController,
    child: const SizedBox.shrink(),
    overlayChildBuilder: (context) {
      final theme = context.refractionTheme;
      final colors = theme.colors;
      final type = theme.resolvedTypography;
      final style = RefractionComponentStyle.resolve(context, widget.style);
      final offset = style?.offset ?? theme.spacingLg;
      final corners =
          style?.borderRadius ?? BorderRadius.circular(theme.buttonRadius);
      return PositionedDirectional(
        top: offset,
        start: offset,
        end: offset,
        child: SafeArea(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: 1,
            child: _slide(
              // Its shadow and the room that a notch takes go too.
              room: 2 * offset + MediaQuery.paddingOf(context).top,
              curve: theme.motionCurve,
              // Said by the node in the page.
              child: ExcludeSemantics(
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: _activate,
                    child: Container(
                      constraints: BoxConstraints(
                        minHeight: style?.height ?? theme.controlHeightMd,
                      ),
                      padding:
                          style?.padding ??
                          EdgeInsets.symmetric(
                            horizontal: theme.spacingLg,
                            vertical: 6,
                          ),
                      decoration: BoxDecoration(
                        color: style?.background ?? colors.popover,
                        border: Border.all(
                          color: style?.borderColor ?? colors.border,
                          width: style?.borderWidth ?? theme.lineWidth,
                        ),
                        borderRadius: corners,
                        boxShadow: style?.shadow ?? theme.dropdownShadow,
                      ),
                      foregroundDecoration: focusRing(
                        shown: _isFocused,
                        color: style?.focusRingColor ?? colors.ring,
                        width: theme.focusRingWidth,
                        borderRadius: corners,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: 1,
                        heightFactor: 1,
                        child: Text(
                          widget.label,
                          style: type.body
                              .copyWith(
                                color:
                                    style?.foreground ??
                                    colors.popoverForeground,
                                fontWeight: type.label.fontWeight,
                                height: 1.375,
                              )
                              .merge(style?.textStyle),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  /// Holds the link above the screen by its own height, however high it is, and
  /// by [room], and lets it down as the animation runs.
  Widget _slide({
    required double room,
    required Curve curve,
    required Widget child,
  }) => AnimatedBuilder(
    animation: _animationController,
    child: child,
    builder: (context, child) {
      final hidden = 1 - curve.transform(_animationController.value);
      return FractionalTranslation(
        translation: Offset(0, -hidden),
        child: Transform.translate(
          offset: Offset(0, -hidden * room),
          child: child,
        ),
      );
    },
  );
}
