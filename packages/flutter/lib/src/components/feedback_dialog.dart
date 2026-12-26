import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/announce.dart';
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

  /// The least height of the comment field.
  final double? commentHeight;

  /// The room between the fields.
  final double? fieldGap;

  /// The words that say it could not be sent, on top of the theme's body text.
  final TextStyle? errorStyle;

  /// The mark over the words of thanks.
  final Color? successColor;

  /// The words of thanks, on top of the theme's body text.
  final TextStyle? successStyle;

  /// Creates a style. Everything is optional.
  const RefractionFeedbackDialogStyle({
    this.dialog,
    this.videoMaxWidth,
    this.commentHeight,
    this.fieldGap,
    this.errorStyle,
    this.successColor,
    this.successStyle,
  });

  @override
  RefractionFeedbackDialogStyle merge(RefractionFeedbackDialogStyle? other) {
    if (other == null) return this;
    return RefractionFeedbackDialogStyle(
      dialog: dialog?.merge(other.dialog) ?? other.dialog,
      videoMaxWidth: videoMaxWidth ?? other.videoMaxWidth,
      commentHeight: commentHeight ?? other.commentHeight,
      fieldGap: fieldGap ?? other.fieldGap,
      errorStyle: other.errorStyle?.merge(errorStyle) ?? errorStyle,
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
  /// When it throws, the form says [errorMessage] and keeps the text; log the
  /// error yourself where you need it.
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

  /// Said when [onSubmit] throws. What was written stays in the form.
  final String errorMessage;

  /// The text for the close button displayed after submission.
  final String closeText;

  /// The name of the comment field, for a screen reader.
  final String commentLabel;

  /// The placeholder for the comment text area.
  final String commentPlaceholder;

  /// The name of the email field, for a screen reader.
  final String emailLabel;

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
    this.errorMessage = 'Your feedback could not be sent. Please try again.',
    this.closeText = 'Close',
    this.commentLabel = 'Feedback comment',
    this.commentPlaceholder = 'Your feedback...',
    this.emailLabel = 'Email',
    this.emailPlaceholder = 'Email (optional)',
    this.style,
  });

  /// Displays the feedback dialog modally.
  ///
  /// The comment field takes the focus. A press beside the dialog or Escape
  /// closes it, and what was written goes with it.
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
    String errorMessage = 'Your feedback could not be sent. Please try again.',
    String closeText = 'Close',
    String commentLabel = 'Feedback comment',
    String commentPlaceholder = 'Your feedback...',
    String emailLabel = 'Email',
    String emailPlaceholder = 'Email (optional)',
    RefractionFeedbackDialogStyle? style,
  }) {
    final data = RefractionTheme.of(context).data;
    final dialog = _dialogStyle(context, style);
    return showOverlaySurface<void>(
      context: context,
      scrimColor: dialog?.scrimColor,
      barrierDismissible: true,
      duration: dialog?.duration,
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
        errorMessage: errorMessage,
        closeText: closeText,
        commentLabel: commentLabel,
        commentPlaceholder: commentPlaceholder,
        emailLabel: emailLabel,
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
  final FocusNode _commentFocus = FocusNode();
  final FocusNode _submitFocus = _around('Submit feedback');
  final FocusNode _closeFocus = _around('Close feedback');

  bool _isSubmitting = false;
  bool _isSubmitted = false;
  bool _isFailed = false;

  /// A node around a button, which takes no focus itself.
  static FocusNode _around(String label) =>
      FocusNode(debugLabel: label, canRequestFocus: false, skipTraversal: true);

  @override
  void initState() {
    super.initState();
    _afterFrame(_commentFocus.requestFocus);
  }

  /// Runs [then] once what this frame shows can take the focus.
  void _afterFrame(VoidCallback then) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) then();
      });

  void _focusIn(FocusNode around) => _afterFrame(
    () => around.traversalDescendants.firstOrNull?.requestFocus(),
  );

  @override
  void dispose() {
    _commentFocus.dispose();
    _submitFocus.dispose();
    _closeFocus.dispose();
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
      _isFailed = false;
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
        announce(context, widget.successMessage);
        // The pressed button is gone with the form, so the focus moves along.
        _focusIn(_closeFocus);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _isFailed = true;
        });
        announce(
          context,
          widget.errorMessage,
          assertiveness: Assertiveness.assertive,
        );
        // It could take no focus while the feedback was sent.
        _focusIn(_submitFocus);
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
        // It names the dialog now, in place of the title.
        namesRoute: defaultTargetPlatform != TargetPlatform.iOS,
        container: true,
        liveRegion: needsLiveRegion(context),
        child: Text(
          widget.successMessage,
          key: const Key('feedback-success-message'),
          style: theme.resolvedTypography.body
              // The size of the body text a step up: 16 where it is 14.
              .apply(fontSizeFactor: 8 / 7)
              .copyWith(
                color: dialog?.foreground ?? colors.popoverForeground,
                fontWeight: FontWeight.w500,
              )
              .merge(style?.successStyle),
          textAlign: TextAlign.center,
        ),
      ),
      SizedBox(height: _gap(dialog)),
      Center(
        child: Focus(
          focusNode: _closeFocus,
          includeSemantics: false,
          child: RefractionButton(
            key: const Key('feedback-close-button'),
            variant: RefractionButtonVariant.outline,
            onPressed: _close,
            child: Text(widget.closeText),
          ),
        ),
      ),
    ];
  }

  /// The room between the heading, the fields and the buttons.
  double _gap(RefractionDialogStyle? dialog) => dialog?.gap ?? 20;

  /// The room over the buttons, under the old name of it too.
  double _actionsGap(RefractionDialogStyle? dialog) =>
      // ignore: deprecated_member_use_from_same_package
      dialog?.actionsGap ?? _gap(dialog);

  List<Widget> _form(
    RefractionThemeData theme,
    RefractionFeedbackDialogStyle? style,
    RefractionDialogStyle? dialog,
  ) {
    final colors = theme.colors;
    return [
      SurfaceHeading(
        title: Text(widget.title),
        description: switch (widget.description) {
          final description? => Text(description),
          null => null,
        },
        foreground: dialog?.foreground,
        titleStyle: dialog?.titleStyle,
        descriptionStyle:
            dialog?.contentStyle?.merge(dialog.descriptionStyle) ??
            dialog?.descriptionStyle,
        gap: dialog?.titleGap,
      ),
      SizedBox(height: _gap(dialog)),
      // The fields scroll when a keyboard leaves little room for them.
      Flexible(
        child: SurfaceScroll(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                label: widget.commentLabel,
                child: RefractionInput(
                  maxLines: 4,
                  key: const Key('feedback-comment-input'),
                  controller: _commentController,
                  focusNode: _commentFocus,
                  placeholder: widget.commentPlaceholder,
                  disabled: _isSubmitting,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (v) => setState(() {}),
                  style: RefractionInputStyle(
                    height: style?.commentHeight ?? 112,
                  ),
                ),
              ),
              SizedBox(height: style?.fieldGap ?? theme.spacingMd),
              Semantics(
                label: widget.emailLabel,
                child: RefractionInput(
                  key: const Key('feedback-email-input'),
                  controller: _emailController,
                  placeholder: widget.emailPlaceholder,
                  disabled: _isSubmitting,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  autocorrect: false,
                ),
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
      if (_isFailed) ...[
        SizedBox(height: _gap(dialog)),
        Semantics(
          container: true,
          liveRegion: needsLiveRegion(context),
          child: Text(
            widget.errorMessage,
            key: const Key('feedback-error-message'),
            style: theme.resolvedTypography.body
                .copyWith(color: colors.destructiveText)
                .merge(style?.errorStyle),
          ),
        ),
      ],
      SizedBox(height: _actionsGap(dialog)),
      SurfaceActions(
        gap: dialog?.footerGap,
        children: [
          RefractionButton(
            key: const Key('feedback-cancel-button'),
            variant: RefractionButtonVariant.outline,
            onPressed: _isSubmitting ? null : _close,
            child: Text(widget.cancelText),
          ),
          Focus(
            focusNode: _submitFocus,
            includeSemantics: false,
            child: RefractionButton(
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
          ),
        ],
      ),
    ];
  }
}
