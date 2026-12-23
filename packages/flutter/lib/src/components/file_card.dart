import 'package:flutter/material.dart';

import '../internal/clock_text.dart';
import '../internal/file_info.dart';
import '../internal/label_tooltip.dart';
import '../internal/pressable.dart';
import '../theme/refraction_theme.dart';
import 'icon_button.dart';

export '../internal/file_info.dart' show RefractionFileKind;

/// Where the upload of a [RefractionFileCard]'s file is.
enum RefractionFileCardStatus { uploading, failed, done }

/// The words a [RefractionFileCard] shows and says.
class RefractionFileCardLabels {
  /// The name of each kind of file.
  final Map<RefractionFileKind, String> kinds;

  /// Said while the file uploads.
  final String uploading;

  /// Said when the upload failed and no reason is given.
  final String failed;

  /// The name of the button that stops an upload.
  final String cancel;

  /// The name of the button that tries an upload again.
  final String retry;

  /// The name of the button that downloads.
  final String download;

  /// The name of the progress bar.
  final String Function(String name) progress;

  /// Creates the words of a file card. A kind left out of [kinds] has no name.
  const RefractionFileCardLabels({
    this.kinds = const {
      RefractionFileKind.image: 'Image',
      RefractionFileKind.video: 'Video',
      RefractionFileKind.audio: 'Audio',
      RefractionFileKind.pdf: 'PDF',
      RefractionFileKind.archive: 'Archive',
      RefractionFileKind.code: 'Code',
      RefractionFileKind.spreadsheet: 'Spreadsheet',
      RefractionFileKind.document: 'Document',
      RefractionFileKind.presentation: 'Presentation',
      RefractionFileKind.text: 'Text',
      RefractionFileKind.other: 'File',
    },
    this.uploading = 'Uploading',
    this.failed = 'Upload failed',
    this.cancel = 'Cancel upload',
    this.retry = 'Retry upload',
    this.download = 'Download',
    this.progress = _progress,
  });

  static String _progress(String name) => 'Uploading $name';
}

/// A file in a message or a list: what it is, how big, and how its upload goes.
///
/// A long name is shortened in the middle, so that its extension stays; a
/// screen reader and the tooltip have all of it. Pressing the card calls
/// [onOpen]; its buttons are apart from that.
///
/// ```dart
/// RefractionFileCard(
///   name: 'quarterly-report.pdf',
///   mimeType: 'application/pdf',
///   sizeBytes: 2400000,
///   onOpen: open,
///   onDownload: save,
/// )
/// ```
class RefractionFileCard extends StatelessWidget {
  /// The file's name.
  final String name;

  /// The file's media type. With the name it tells the [kind].
  final String? mimeType;

  /// The kind, when the type and the name would tell it wrongly.
  final RefractionFileKind? kind;

  /// The size in bytes.
  final int? sizeBytes;

  /// How long an audio or video file plays.
  final Duration? duration;

  /// The size in pixels of a picture or a video.
  final Size? dimensions;

  /// Where the upload is.
  final RefractionFileCardStatus status;

  /// How much is uploaded, from 0 to 1. Leave it out when that is not known.
  final double? progress;

  /// Why the upload failed.
  final String? error;

  /// Drawn in place of the icon of the kind, such as a thumbnail.
  final Widget? thumbnail;

  /// Opens the file.
  final VoidCallback? onOpen;

  /// Stops the upload. Shown while uploading.
  final VoidCallback? onCancel;

  /// Tries the upload again. Shown once it has failed.
  final VoidCallback? onRetry;

  /// Downloads the file. Shown once it is uploaded.
  final VoidCallback? onDownload;

  /// More buttons, after the card's own.
  final List<Widget> actions;

  /// The longest name shown, in characters. Null shows all of it.
  final int? maxNameLength;

  /// Writes [sizeBytes] in place of the default, `2.4 MB` in steps of 1024.
  final String Function(int bytes)? formatSize;

  /// The words the card shows and says.
  final RefractionFileCardLabels labels;

  /// Creates a file card.
  const RefractionFileCard({
    super.key,
    required this.name,
    this.mimeType,
    this.kind,
    this.sizeBytes,
    this.duration,
    this.dimensions,
    this.status = RefractionFileCardStatus.done,
    this.progress,
    this.error,
    this.thumbnail,
    this.onOpen,
    this.onCancel,
    this.onRetry,
    this.onDownload,
    this.actions = const [],
    this.maxNameLength = 32,
    this.formatSize,
    this.labels = const RefractionFileCardLabels(),
  });

  static IconData _icon(RefractionFileKind kind) => switch (kind) {
    RefractionFileKind.image => Icons.image_outlined,
    RefractionFileKind.video => Icons.movie_outlined,
    RefractionFileKind.audio => Icons.audiotrack_outlined,
    RefractionFileKind.pdf => Icons.picture_as_pdf_outlined,
    RefractionFileKind.archive => Icons.folder_zip_outlined,
    RefractionFileKind.code => Icons.code,
    RefractionFileKind.spreadsheet => Icons.table_chart_outlined,
    RefractionFileKind.document => Icons.article_outlined,
    RefractionFileKind.presentation => Icons.slideshow_outlined,
    RefractionFileKind.text => Icons.notes,
    RefractionFileKind.other => Icons.insert_drive_file_outlined,
  };

  String get _facts {
    final size = sizeBytes;
    final length = duration;
    final pixels = dimensions;
    return [
      labels.kinds[kind ?? fileKind(name, mimeType)] ?? '',
      if (size != null && size >= 0)
        formatSize?.call(size) ?? fileSizeText(size),
      if (length != null && !length.isNegative) clockText(length),
      if (pixels != null && pixels.width > 0 && pixels.height > 0)
        '${pixels.width.round()} × ${pixels.height.round()}',
    ].where((fact) => fact.isNotEmpty).join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final failed = status == RefractionFileCardStatus.failed;
    final uploading = status == RefractionFileCardStatus.uploading;
    final share = progress == null || progress!.isNaN
        ? null
        : progress!.clamp(0.0, 1.0);
    final percent = share == null ? null : '${(share * 100).round()}%';
    final facts = _facts;
    final reason = error?.trim() ?? '';
    final state = uploading
        ? [labels.uploading, ?percent].join(' · ')
        : failed
        ? (reason.isEmpty ? labels.failed : reason)
        : null;
    final limit = maxNameLength;
    final shown = limit == null ? name : truncateFileName(name, limit);
    final small = theme.textStyle.copyWith(
      fontSize: 12,
      color: colors.mutedForeground,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final radius = BorderRadius.circular(theme.radiusLg);

    final information = Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        spacing: 12,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 40,
              height: 40,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: failed
                    ? colors.destructive.withValues(alpha: 0.1)
                    : colors.muted,
                borderRadius: BorderRadius.circular(theme.radiusMd),
              ),
              child:
                  thumbnail ??
                  Icon(
                    _icon(kind ?? fileKind(name, mimeType)),
                    size: 20,
                    color: failed ? colors.destructive : colors.mutedForeground,
                  ),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  shown,
                  semanticsLabel: name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyle.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: colors.cardForeground,
                  ),
                ),
                if (facts.isNotEmpty) Text(facts, style: small),
                if (state != null)
                  Semantics(
                    liveRegion: failed,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          if (failed)
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 4,
                                ),
                                child: Icon(
                                  Icons.error_outline,
                                  size: 12,
                                  color: colors.destructive,
                                ),
                              ),
                            ),
                          TextSpan(text: state),
                        ],
                      ),
                      style: failed
                          ? small.copyWith(color: colors.destructive)
                          : small,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    final open = onOpen;
    Widget main = open == null
        ? MergeSemantics(child: information)
        : Pressable(
            onPressed: open,
            builder: (context, hovered, focused) => Container(
              decoration: BoxDecoration(
                color: hovered ? colors.accent.withValues(alpha: 0.5) : null,
                borderRadius: radius,
              ),
              foregroundDecoration: focused
                  ? BoxDecoration(
                      borderRadius: radius,
                      border: Border.all(color: colors.ring, width: 2),
                    )
                  : null,
              child: information,
            ),
          );
    if (shown != name) main = LabelTooltip(label: name, child: main);

    Widget button(IconData icon, String label, VoidCallback onPressed) =>
        RefractionIconButton(
          icon: Icon(icon),
          label: label,
          size: RefractionIconButtonSize.sm,
          onPressed: onPressed,
        );
    final buttons = [
      if (uploading && onCancel != null)
        button(Icons.close, labels.cancel, onCancel!),
      if (failed && onRetry != null)
        button(Icons.refresh, labels.retry, onRetry!),
      if (status == RefractionFileCardStatus.done && onDownload != null)
        button(Icons.download, labels.download, onDownload!),
      ...actions,
    ];
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return Container(
      constraints: const BoxConstraints(maxWidth: 384),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: colors.card, borderRadius: radius),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: failed ? colors.destructive : colors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: main),
              if (buttons.isNotEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Row(children: buttons),
                ),
            ],
          ),
          if (uploading)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 12),
              child: LinearProgressIndicator(
                // Still, without a figure, when motion is unwelcome.
                value: share ?? (reduceMotion ? 1 / 3 : null),
                minHeight: 6,
                borderRadius: BorderRadius.circular(theme.radiusPill),
                color: colors.primary,
                backgroundColor: colors.muted,
                semanticsLabel: labels.progress(name),
                semanticsValue: percent,
              ),
            ),
        ],
      ),
    );
  }
}
