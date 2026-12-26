import 'dart:async';
import 'package:flutter/material.dart';

import '../internal/overlay_surface.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'button.dart';
import 'dialog.dart';
import 'input.dart';

/// The type of feedback being collected.
enum RefractionFeedbackType {
  /// Feedback specific to text.
  text,

  /// Feedback specific to video.
  video,

  /// General feedback.
  general,
}

/// The data collected from the feedback form.
class RefractionFeedbackData {
  /// The user's comment.
  final String comment;

  /// The user's email address, if provided.
  final String? email;

  /// The type of feedback.
  final RefractionFeedbackType type;

  /// Any optionally selected text or context.
  final String? selectedText;

  /// Creates a [RefractionFeedbackData].
  const RefractionFeedbackData({
    required this.comment,
    this.email,
    required this.type,
    this.selectedText,
  });
}

/// The look of a [RefractionFeedbackDialog], down to the pixel.
///
/// What [dialog] leaves out comes from the theme's own [RefractionDialogStyle],
/// then from its tokens. The fields and buttons have the look of every
/// [RefractionInput] and [RefractionButton].
class RefractionFeedbackDialogStyle
    extends RefractionComponentStyle<RefractionFeedbackDialogStyle> {
  /// The dialog itself: its fill, corners, title and so on.
  final RefractionDialogStyle? dialog;

  /// The most it is wide when it asks about a video.
  final double? videoMaxWidth;

  /// The room between the fields.
  final double? fieldGap;

  /// The mark over the words of thanks.
  final Color? successColor;

  /// The words of thanks, on top of the theme's body text.
  final TextStyle? successStyle;

  /// Creates a style. Everything is optional.
  const RefractionFeedbackDialogStyle({
    this.dialog,
    this.videoMaxWidth,
    this.fieldGap,
    this.successColor,
    this.successStyle,
  });

  @override
  RefractionFeedbackDialogStyle merge(RefractionFeedbackDialogStyle? other) {
    if (other == null) return this;
    return RefractionFeedbackDialogStyle(
      dialog: dialog?.merge(other.dialog) ?? other.dialog,
      videoMaxWidth: videoMaxWidth ?? other.videoMaxWidth,
      fieldGap: fieldGap ?? other.fieldGap,
      successColor: successColor ?? other.successColor,
      successStyle: other.successStyle?.merge(successStyle) ?? successStyle,
    );
  }
}

/// The frame of the dialog in [context]: [own], then the feedback dialogs of
/// the theme, then its dialogs.
RefractionDialogStyle? _dialogStyle(
  BuildContext context,
  RefractionFeedbackDialogStyle? own,
) => RefractionComponentStyle.resolve(
  context,
  RefractionComponentStyle.resolve(context, own)?.dialog,
);

/// A modal dialog designed to collect user feedback.
///
/// Use the static [show] method to display the dialog over the current
/// navigator route. The component maintains internal state for the
/// feedback form, including honeypot verification and submit loading states.
class RefractionFeedbackDialog extends StatefulWidget {
  /// The title of the dialog.
  final String title;

  /// An optional description beneath the title.
  final String? description;

  /// The type of feedback being collected, which may alter the dialog's appearance.
  final RefractionFeedbackType type;

  /// The callback fired when the user submits the form.
  /// If it returns a [Future], the dialog displays a loading state until it completes.
  final FutureOr<void> Function(RefractionFeedbackData data)? onSubmit;

  /// The callback fired when the user cancels or closes the dialog.
  /// If null, [Navigator.pop] is called automatically.
  final VoidCallback? onCancel;

  /// The text for the submit button.
  final String submitText;

  /// The text for the submit button while the [onSubmit] future is pending.
  final String submittingText;

  /// The text for the cancel button.
  final String cancelText;

  /// The message displayed after a successful submission.
  final String successMessage;

  /// The text for the close button displayed after submission.
  final String closeText;

  /// The placeholder for the comment text area.
  final String commentPlaceholder;

  /// The placeholder for the email input.
  final String emailPlaceholder;

  /// The look of this one dialog, before the theme's own.
  final RefractionFeedbackDialogStyle? style;

  /// Creates a [RefractionFeedbackDialog].
  const RefractionFeedbackDialog({
    super.key,
    this.title = 'Send Feedback',
    this.description,
    this.type = RefractionFeedbackType.general,
    this.onSubmit,
    this.onCancel,
    this.submitText = 'Submit',
    this.submittingText = 'Submitting...',
    this.cancelText = 'Cancel',
    this.successMessage = 'Thank you for your feedback!',
    this.closeText = 'Close',
    this.commentPlaceholder = 'Your feedback...',
    this.emailPlaceholder = 'Email (optional)',
    this.style,
  });

  /// Displays the feedback dialog modally.
  static Future<void> show({
    required BuildContext context,
    String title = 'Send Feedback',
    String? description,
    RefractionFeedbackType type = RefractionFeedbackType.general,
    FutureOr<void> Function(RefractionFeedbackData data)? onSubmit,
    String submitText = 'Submit',
    String submittingText = 'Submitting...',
    String cancelText = 'Cancel',
    String successMessage = 'Thank you for your feedback!',
    String closeText = 'Close',
    String commentPlaceholder = 'Your feedback...',
    String emailPlaceholder = 'Email (optional)',
    RefractionFeedbackDialogStyle? style,
  }) {
    final data = RefractionTheme.of(context).data;
    return showOverlaySurface<void>(
      context: context,
      scrimColor: _dialogStyle(context, style)?.scrimColor,
      barrierDismissible: true,
      transition: (animation, child) =>
          dialogTransition(data, animation, child),
      builder: (context) => RefractionFeedbackDialog(
        title: title,
        description: description,
        type: type,
        onSubmit: onSubmit,
        onCancel: () => Navigator.of(context).pop(),
        submitText: submitText,
        submittingText: submittingText,
        cancelText: cancelText,
        successMessage: successMessage,
        closeText: closeText,
        commentPlaceholder: commentPlaceholder,
        emailPlaceholder: emailPlaceholder,
        style: style,
      ),
    );
  }

  @override
  State<RefractionFeedbackDialog> createState() =>
      _RefractionFeedbackDialogState();
}

class _RefractionFeedbackDialogState extends State<RefractionFeedbackDialog> {
  final TextEditingController _commentController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _honeypotController = TextEditingController();

  bool _isSubmitting = false;
  bool _isSubmitted = false;

  @override
  void dispose() {
    _commentController.dispose();
    _emailController.dispose();
    _honeypotController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final honeypot = _honeypotController.text;
    if (honeypot.isNotEmpty) return;

    final comment = _commentController.text.trim();
    if (comment.isEmpty) return;

    setState(() {
      _isSubmitting = true;
    });

    final data = RefractionFeedbackData(
      comment: comment,
      email: _emailController.text.trim().isNotEmpty
          ? _emailController.text.trim()
          : null,
      type: widget.type,
    );

    try {
      if (widget.onSubmit != null) {
        await widget.onSubmit!(data);
      }
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _isSubmitted = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _close() {
    if (widget.onCancel case final onCancel?) {
      onCancel();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final dialog = _dialogStyle(context, widget.style);

    return DialogPanel(
      style: dialog,
      maxWidth: widget.type == RefractionFeedbackType.video
          ? style?.videoMaxWidth ?? 512
          : 448,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _isSubmitted
            ? _thanks(theme, style, dialog)
            : _form(theme, style, dialog),
      ),
    );
  }

  List<Widget> _thanks(
    RefractionThemeData theme,
    RefractionFeedbackDialogStyle? style,
    RefractionDialogStyle? dialog,
  ) {
    final colors = theme.colors;
    return [
      ExcludeSemantics(
        child: Icon(
          Icons.check_circle_outline,
          size: 32,
          color: style?.successColor ?? colors.successText,
        ),
      ),
      SizedBox(height: theme.spacingMd),
      Semantics(
        liveRegion: true,
        child: Text(
          widget.successMessage,
          key: const Key('feedback-success-message'),
          style: theme.resolvedTypography.body
              .copyWith(
                color: colors.popoverForeground,
                fontWeight: FontWeight.w500,
              )
              .merge(style?.successStyle),
          textAlign: TextAlign.center,
        ),
      ),
      SizedBox(height: dialog?.actionsGap ?? theme.spacingXl),
      Center(
        child: RefractionButton(
          key: const Key('feedback-close-button'),
          variant: RefractionButtonVariant.outline,
          onPressed: _close,
          child: Text(widget.closeText),
        ),
      ),
    ];
  }

  List<Widget> _form(
    RefractionThemeData theme,
    RefractionFeedbackDialogStyle? style,
    RefractionDialogStyle? dialog,
  ) {
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    return [
      Semantics(
        header: true,
        child: Text(
          widget.title,
          style: type.title
              .copyWith(color: colors.popoverForeground)
              .merge(dialog?.titleStyle),
        ),
      ),
      if (widget.description case final description?) ...[
        SizedBox(height: dialog?.titleGap ?? theme.spacingSm),
        Text(
          description,
          style: type.body
              .copyWith(color: colors.mutedForeground)
              .merge(dialog?.contentStyle),
        ),
      ],
      SizedBox(height: theme.spacingLg),
      // The fields scroll when a keyboard leaves little room for them.
      Flexible(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RefractionInput(
                maxLines: 4,
                key: const Key('feedback-comment-input'),
                controller: _commentController,
                placeholder: widget.commentPlaceholder,
                disabled: _isSubmitting,
                onChanged: (v) => setState(() {}),
              ),
              SizedBox(height: style?.fieldGap ?? theme.spacingMd),
              RefractionInput(
                key: const Key('feedback-email-input'),
                controller: _emailController,
                placeholder: widget.emailPlaceholder,
                disabled: _isSubmitting,
              ),
              // A field that only a bot fills in: not seen, not read out, and
              // not reached with Tab.
              ExcludeSemantics(
                child: ExcludeFocusTraversal(
                  child: Opacity(
                    opacity: 0,
                    child: SizedBox(
                      height: 0,
                      width: 0,
                      child: TextField(
                        controller: _honeypotController,
                        key: const Key('feedback-honeypot-input'),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      SizedBox(height: dialog?.actionsGap ?? theme.spacingXl),
      SurfaceActions(
        children: [
          RefractionButton(
            key: const Key('feedback-cancel-button'),
            variant: RefractionButtonVariant.ghost,
            onPressed: _isSubmitting ? null : _close,
            child: Text(widget.cancelText),
          ),
          RefractionButton(
            key: const Key('feedback-submit-button'),
            variant: RefractionButtonVariant.primary,
            isLoading: _isSubmitting,
            onPressed: _isSubmitting || _commentController.text.trim().isEmpty
                ? null
                : _handleSubmit,
            child: Text(
              _isSubmitting ? widget.submittingText : widget.submitText,
            ),
          ),
        ],
      ),
    ];
  }
}
