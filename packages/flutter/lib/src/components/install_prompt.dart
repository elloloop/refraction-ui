import 'dart:async';

import 'package:flutter/material.dart';

import '../internal/rise_in.dart';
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
/// Simulates a PWA install prompt. It waits for a specified [delay],
/// and then shows itself. Users can click the install or dismiss buttons.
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
    if (!_isVisible) return const SizedBox.shrink();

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
      container: true,
      label: widget.semanticLabel,
      child: RiseIn(
        duration: style?.duration ?? const Duration(milliseconds: 250),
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
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Large text needs more of the width.
                    final width =
                        constraints.maxWidth /
                        MediaQuery.textScalerOf(context).scale(1);
                    return width >= 272
                        ? Row(
                            children: [
                              Expanded(child: message),
                              SizedBox(width: gap),
                              buttons,
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            spacing: gap,
                            children: [
                              SizedBox(width: double.infinity, child: message),
                              buttons,
                            ],
                          );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
