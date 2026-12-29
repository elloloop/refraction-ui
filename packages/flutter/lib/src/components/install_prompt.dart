import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../internal/focus_ring.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';

/// The look of a [RefractionInstallPrompt], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens. Its buttons follow the
/// theme's `RefractionButtonStyle`.
class RefractionInstallPromptStyle
    extends RefractionComponentStyle<RefractionInstallPromptStyle> {
  /// The fill.
  final Color? background;

  /// The message.
  final Color? foreground;

  /// The line above the banner.
  final Color? borderColor;

  /// The width of that line.
  final double? borderWidth;

  /// The shadow.
  final List<BoxShadow>? shadow;

  /// The room around the content. Where the device needs more, as for a home
  /// bar, it is that.
  final EdgeInsetsGeometry? padding;

  /// The room between the message and the buttons.
  final double? gap;

  /// The most its content is wide. The banner itself spans the screen.
  final double? maxWidth;

  /// The message, on top of the theme's body text. Its color is [foreground].
  final TextStyle? textStyle;

  /// How long the banner takes to come in. Defaults to 250 ms.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionInstallPromptStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.shadow,
    this.padding,
    this.gap,
    this.maxWidth,
    this.textStyle,
    this.duration,
  });

  @override
  RefractionInstallPromptStyle merge(RefractionInstallPromptStyle? other) {
    if (other == null) return this;
    return RefractionInstallPromptStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      maxWidth: maxWidth ?? other.maxWidth,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      duration: duration ?? other.duration,
    );
  }
}

/// A bottom banner prompting the user to install the application.
///
/// It waits for a specified [delay], and then shows itself once there is
/// something to install: see [canInstall]. Users can click the install or
/// dismiss buttons.
///
/// Mirrors the headless `@refraction-ui/install-prompt` and React/Astro adapters.
/// Note: Real PWA installation via `beforeinstallprompt` is a web-only API.
/// This component provides the UI and state management for handling such prompts
/// in a multi-platform way.
///
/// ```dart
/// RefractionInstallPrompt(
///   message: 'Install Northwind to read your maps without a connection',
///   dismissLabel: 'Not now',
///   initialDismissed: settings.installDismissed,
///   onDismiss: () => settings.installDismissed = true,
///   onInstall: install,
/// )
/// ```
class RefractionInstallPrompt extends StatefulWidget {
  /// Delay before showing the prompt. Defaults to 3 seconds.
  final Duration delay;

  /// Label for the install button. Defaults to 'Install'.
  final String installLabel;

  /// Label for the dismiss button. Defaults to 'Dismiss'.
  final String dismissLabel;

  /// Message text displayed in the prompt.
  final String message;

  /// What a screen reader calls the banner.
  final String semanticLabel;

  /// Callback when the install button is pressed.
  final VoidCallback? onInstall;

  /// Callback when the dismiss button is pressed.
  final VoidCallback? onDismiss;

  /// Whether it was dismissed before, so that it stays away. The package keeps
  /// nothing itself: remember it in [onDismiss], and give it back here.
  final bool initialDismissed;

  /// Whether there is something to install. Flutter cannot ask: in a web page
  /// pass false until the browser has offered it (`beforeinstallprompt`), and
  /// on a phone while the app knows of no way to be installed.
  final bool canInstall;

  /// The look of this one banner, before the theme's own install prompt style.
  final RefractionInstallPromptStyle? style;

  /// Creates a [RefractionInstallPrompt].
  const RefractionInstallPrompt({
    super.key,
    this.delay = const Duration(seconds: 3),
    this.installLabel = 'Install',
    this.dismissLabel = 'Dismiss',
    this.message = 'Install this app for a better experience',
    this.semanticLabel = 'Install application',
    this.onInstall,
    this.onDismiss,
    this.initialDismissed = false,
    this.canInstall = true,
    this.style,
  });

  @override
  State<RefractionInstallPrompt> createState() =>
      RefractionInstallPromptState();
}

class RefractionInstallPromptState extends State<RefractionInstallPrompt> {
  bool _isVisible = false;
  bool _isDismissed = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _isDismissed = widget.initialDismissed;
    _startTimer();
  }

  @override
  void didUpdateWidget(RefractionInstallPrompt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDismissed != oldWidget.initialDismissed) {
      _isDismissed = widget.initialDismissed;
      if (_isDismissed) {
        setState(() {
          _isVisible = false;
        });
        _timer?.cancel();
      } else if (!_isVisible) {
        _startTimer();
      }
    } else if (widget.delay != oldWidget.delay &&
        !_isVisible &&
        !_isDismissed) {
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    if (!_isDismissed) {
      _timer = Timer(widget.delay, () {
        if (mounted && !_isDismissed) {
          setState(() {
            _isVisible = true;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _handleInstall() {
    widget.onInstall?.call();
    setState(() {
      _isVisible = false;
    });
  }

  void _handleDismiss() {
    widget.onDismiss?.call();
    setState(() {
      _isVisible = false;
      _isDismissed = true;
    });
  }

  /// Manually trigger the prompt to show, ignoring the delay.
  /// Will not show if it has been dismissed.
  void show() {
    if (!_isDismissed) {
      setState(() {
        _isVisible = true;
      });
    }
  }

  /// Programmatically dismiss the prompt.
  void dismiss() {
    _handleDismiss();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible || !widget.canInstall) return const SizedBox.shrink();

    final theme = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final colors = theme.colors;
    final body = theme.resolvedTypography.body;
    final line = style?.borderWidth ?? theme.lineWidth;
    final gap = style?.gap ?? theme.spacingLg;
    final padding =
        (style?.padding ??
                EdgeInsets.symmetric(
                  horizontal: theme.spacingLg,
                  vertical: theme.spacingMd,
                ))
            .resolve(Directionality.of(context));

    final message = Text(
      widget.message,
      style: body
          .copyWith(fontWeight: FontWeight.w500, height: 1.375)
          .merge(style?.textStyle)
          .copyWith(color: style?.foreground ?? colors.popoverForeground),
    );
    final buttons = Wrap(
      alignment: WrapAlignment.end,
      spacing: theme.spacingSm,
      runSpacing: theme.spacingSm,
      children: [
        RefractionButton(
          variant: RefractionButtonVariant.ghost,
          onPressed: _handleDismiss,
          child: Text(widget.dismissLabel),
        ),
        RefractionButton(
          onPressed: _handleInstall,
          child: Text(widget.installLabel),
        ),
      ],
    );

    return Semantics(
      role: SemanticsRole.region,
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      // From below the edge of the screen, its own height.
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 1, end: 0),
        duration: motionOf(
          context,
          style?.duration ?? const Duration(milliseconds: 250),
        ),
        curve: _slide,
        builder: (context, below, child) =>
            FractionalTranslation(translation: Offset(0, below), child: child),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: style?.background ?? colors.popover,
            border: line > 0
                ? Border(
                    top: BorderSide(
                      color: style?.borderColor ?? colors.border,
                      width: line,
                    ),
                  )
                : null,
            boxShadow: style?.shadow ?? theme.elevationLg,
          ),
          child: SafeArea(
            top: false,
            minimum: padding,
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: style?.maxWidth ?? 1024),
                child: _MessageAndActions(
                  gap: gap,
                  actionGap: theme.spacingSm,
                  // Large text needs more of the width.
                  messageMinWidth: MediaQuery.textScalerOf(
                    context,
                  ).scale(_messageMinWidth),
                  message: message,
                  actions: buttons,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The curve of the web page's entrance.
const _slide = Cubic(0.16, 1, 0.3, 1);

/// The least room the message has beside the buttons.
const _messageMinWidth = 96.0;

/// The message with the buttons at its end or, where that would leave it less
/// than [messageMinWidth], below it.
class _MessageAndActions extends MultiChildRenderObjectWidget {
  _MessageAndActions({
    required this.gap,
    required this.actionGap,
    required this.messageMinWidth,
    required Widget message,
    required Widget actions,
  }) : super(children: [message, actions]);

  final double gap;

  /// The room between two buttons, which a [Wrap] leaves out of its width.
  final double actionGap;

  final double messageMinWidth;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMessageAndActions()..update(this, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderMessageAndActions).update(
        this,
        Directionality.of(context),
      );
}

class _Place extends ContainerBoxParentData<RenderBox> {}

class _RenderMessageAndActions extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Place>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Place> {
  late double _gap;
  late double _actionGap;
  late double _messageMinWidth;
  late TextDirection _direction;

  void update(_MessageAndActions widget, TextDirection direction) {
    _gap = widget.gap;
    _actionGap = widget.actionGap;
    _messageMinWidth = widget.messageMinWidth;
    _direction = direction;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Place) child.parentData = _Place();
  }

  @override
  void performLayout() {
    final message = firstChild!;
    final actions = lastChild!;
    final width = constraints.maxWidth;
    final wanted = math.min(
      width,
      actions.getMaxIntrinsicWidth(double.infinity) + _actionGap,
    );
    final beside = _messageMinWidth + _gap + wanted <= width;
    actions.layout(
      BoxConstraints(maxWidth: beside ? wanted : width),
      parentUsesSize: true,
    );
    final room = beside ? width - _gap - actions.size.width : width;
    message.layout(BoxConstraints.tightFor(width: room), parentUsesSize: true);
    final height = beside
        ? math.max(message.size.height, actions.size.height)
        : message.size.height + _gap + actions.size.height;
    size = constraints.constrain(Size(width, height));

    final rtl = _direction == TextDirection.rtl;
    (message.parentData! as _Place).offset = Offset(
      rtl ? width - room : 0,
      beside ? (height - message.size.height) / 2 : 0,
    );
    (actions.parentData! as _Place).offset = Offset(
      rtl ? 0 : width - actions.size.width,
      beside
          ? (height - actions.size.height) / 2
          : height - actions.size.height,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
