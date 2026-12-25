import 'package:flutter/material.dart';
import '../internal/dashed_border.dart';
import '../internal/focus_ring.dart';
import '../internal/press_look.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'icon_button.dart';

/// The current status of a [RefractionFileEntry].
enum RefractionFileStatus {
  /// The file is waiting to be uploaded.
  pending,

  /// The file is currently being uploaded.
  uploading,

  /// The upload has finished successfully.
  complete,

  /// The upload failed or the file was invalid.
  error,
}

/// Represents a single file tracked by [RefractionFileUpload].
class RefractionFileEntry {
  /// Unique identifier for this file.
  final String id;

  /// Original name of the file (e.g. `document.pdf`).
  final String name;

  /// File size in bytes.
  final int size;

  /// MIME type or extension of the file.
  final String type;

  /// Upload progress from `0.0` to `1.0`.
  final double progress;

  /// The current state of this file's upload.
  final RefractionFileStatus status;

  /// An error message, present only if [status] is [RefractionFileStatus.error].
  final String? error;

  /// Creates a [RefractionFileEntry].
  const RefractionFileEntry({
    required this.id,
    required this.name,
    required this.size,
    required this.type,
    this.progress = 0.0,
    this.status = RefractionFileStatus.pending,
    this.error,
  });

  /// Creates a copy of this entry with the given fields replaced.
  RefractionFileEntry copyWith({
    String? id,
    String? name,
    int? size,
    String? type,
    double? progress,
    RefractionFileStatus? status,
    String? error,
  }) {
    return RefractionFileEntry(
      id: id ?? this.id,
      name: name ?? this.name,
      size: size ?? this.size,
      type: type ?? this.type,
      progress: progress ?? this.progress,
      status: status ?? this.status,
      error: error ?? this.error,
    );
  }
}

/// The look of a [RefractionFileUpload].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionFileUploadStyle
    extends RefractionComponentStyle<RefractionFileUploadStyle> {
  /// The drop zone.
  final Color? background;

  /// The drop zone under the pointer.
  final Color? hoverBackground;

  /// The drop zone while it is held down.
  final Color? pressedBackground;

  /// The drop zone while files are held over it.
  final Color? draggingBackground;

  /// The dashed line around the drop zone.
  final Color? borderColor;

  /// That line under the pointer.
  final Color? hoverBorderColor;

  /// That line while files are held over it.
  final Color? draggingBorderColor;

  /// The width of that line.
  final double? borderWidth;

  /// The corners of the drop zone.
  final BorderRadius? borderRadius;

  /// The room inside the drop zone.
  final EdgeInsetsGeometry? padding;

  /// The upload icon and the icon of a file.
  final Color? iconColor;

  /// The tile behind those icons.
  final Color? iconBackground;

  /// The corners of that tile.
  final BorderRadius? iconBorderRadius;

  /// What to do. Merged over the theme's label text.
  final TextStyle? titleStyle;

  /// What is taken, and a file's size. Merged over the theme's caption.
  final TextStyle? hintStyle;

  /// The name of a file. Merged over the theme's label text.
  final TextStyle? nameStyle;

  /// A chosen file.
  final Color? itemBackground;

  /// The line around a chosen file.
  final Color? itemBorderColor;

  /// The corners of a chosen file.
  final BorderRadius? itemBorderRadius;

  /// The room inside a chosen file.
  final EdgeInsets? itemPadding;

  /// The tick of a file that is up.
  final Color? successColor;

  /// The icon and message of a file that failed.
  final Color? errorColor;

  /// The filled part of the progress bar.
  final Color? progressColor;

  /// The track of the progress bar.
  final Color? progressBackground;

  /// The height of the progress bar.
  final double? progressHeight;

  /// The focus ring of the drop zone.
  final Color? focusRingColor;

  /// The width of that ring.
  final double? focusRingWidth;

  /// Creates a style. Everything is optional.
  const RefractionFileUploadStyle({
    this.background,
    this.hoverBackground,
    this.pressedBackground,
    this.draggingBackground,
    this.borderColor,
    this.hoverBorderColor,
    this.draggingBorderColor,
    this.borderWidth,
    this.borderRadius,
    this.padding,
    this.iconColor,
    this.iconBackground,
    this.iconBorderRadius,
    this.titleStyle,
    this.hintStyle,
    this.nameStyle,
    this.itemBackground,
    this.itemBorderColor,
    this.itemBorderRadius,
    this.itemPadding,
    this.successColor,
    this.errorColor,
    this.progressColor,
    this.progressBackground,
    this.progressHeight,
    this.focusRingColor,
    this.focusRingWidth,
  });

  @override
  RefractionFileUploadStyle merge(RefractionFileUploadStyle? other) {
    if (other == null) return this;
    return RefractionFileUploadStyle(
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      pressedBackground: pressedBackground ?? other.pressedBackground,
      draggingBackground: draggingBackground ?? other.draggingBackground,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor: hoverBorderColor ?? other.hoverBorderColor,
      draggingBorderColor: draggingBorderColor ?? other.draggingBorderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      iconColor: iconColor ?? other.iconColor,
      iconBackground: iconBackground ?? other.iconBackground,
      iconBorderRadius: iconBorderRadius ?? other.iconBorderRadius,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      hintStyle: other.hintStyle?.merge(hintStyle) ?? hintStyle,
      nameStyle: other.nameStyle?.merge(nameStyle) ?? nameStyle,
      itemBackground: itemBackground ?? other.itemBackground,
      itemBorderColor: itemBorderColor ?? other.itemBorderColor,
      itemBorderRadius: itemBorderRadius ?? other.itemBorderRadius,
      itemPadding: itemPadding ?? other.itemPadding,
      successColor: successColor ?? other.successColor,
      errorColor: errorColor ?? other.errorColor,
      progressColor: progressColor ?? other.progressColor,
      progressBackground: progressBackground ?? other.progressBackground,
      progressHeight: progressHeight ?? other.progressHeight,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      focusRingWidth: focusRingWidth ?? other.focusRingWidth,
    );
  }
}

/// A drop zone for files, and the list of the files chosen.
///
/// Handles the visual representation of an upload dropzone and its selected files.
/// This component is purely presentational: it does not open OS file pickers
/// or manage real drag-and-drop itself. The parent widget is responsible for
/// invoking pickers, managing the list of [RefractionFileEntry] objects, and
/// determining the drag state.
///
/// ```dart
/// RefractionFileUpload(
///   files: _myFiles,
///   isDragging: _isDragging,
///   onTapDropZone: () => _pickFiles(),
///   onFilesChange: (files) => setState(() => _myFiles = files),
///   onRetryFile: (id) => _upload(id),
/// )
/// ```
class RefractionFileUpload extends StatelessWidget {
  /// The list of files to display below the dropzone.
  final List<RefractionFileEntry> files;

  /// Whether a file is currently being dragged over the zone.
  /// Modifies the dropzone appearance.
  final bool isDragging;

  /// Whether the dropzone is disabled.
  final bool disabled;

  /// Invoked when the user taps the dropzone.
  /// Typically used to open a file picker.
  final VoidCallback? onTapDropZone;

  /// Invoked when the user clicks the remove ('X') icon on a file entry.
  final ValueChanged<String>? onRemoveFile;

  /// Invoked with the new list when the user removes a file or tries a failed
  /// one again. Show it by handing it back as [files].
  final ValueChanged<List<RefractionFileEntry>>? onFilesChange;

  /// Invoked with the id of a failed file that is to be uploaded again. Gives
  /// such a file its button.
  final ValueChanged<String>? onRetryFile;

  /// Optional widget displayed inside the dropzone.
  /// If null, a default icon and instruction text are shown.
  final Widget? dropZoneChild;

  /// Optional tooltip text to display when hovering over the dropzone.
  final String tooltipMessage;

  /// The look of this one upload. What it leaves out comes from the
  /// [RefractionFileUploadStyle] of the theme, and then from its tokens.
  final RefractionFileUploadStyle? style;

  /// Creates a [RefractionFileUpload] widget.
  const RefractionFileUpload({
    super.key,
    required this.files,
    this.isDragging = false,
    this.disabled = false,
    this.onTapDropZone,
    this.onRemoveFile,
    this.onFilesChange,
    this.onRetryFile,
    this.dropZoneChild,
    this.tooltipMessage = 'Drop files here or click to upload',
    this.style,
  });

  void _remove(RefractionFileEntry file) {
    onFilesChange?.call([
      for (final other in files)
        if (other.id != file.id) other,
    ]);
    onRemoveFile?.call(file.id);
  }

  void _retry(RefractionFileEntry file) {
    onFilesChange?.call([
      for (final other in files)
        if (other.id == file.id)
          RefractionFileEntry(
            id: file.id,
            name: file.name,
            size: file.size,
            type: file.type,
          )
        else
          other,
    ]);
    onRetryFile?.call(file.id);
  }

  String _formatFileSize(int bytes) {
    if (bytes == 0) return '0 B';
    const units = ['B', 'KB', 'MB', 'GB'];
    var i = 0;
    double size = bytes.toDouble();
    while (size >= 1024 && i < units.length - 1) {
      size /= 1024;
      i++;
    }
    return '${size.toStringAsFixed(i == 0 ? 0 : 1)} ${units[i]}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final look = RefractionComponentStyle.resolve(context, style);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: theme.spacingSm,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: files.isEmpty ? 0 : theme.spacingSm),
          child: _dropZone(theme, look),
        ),
        for (final file in files) _item(theme, look, file),
      ],
    );
  }

  Widget _dropZone(RefractionThemeData theme, RefractionFileUploadStyle? look) {
    final colors = theme.colors;
    final radius = look?.borderRadius ?? BorderRadius.circular(theme.radiusLg);
    final hover = look?.hoverBackground ?? colors.muted.withValues(alpha: 0.5);
    final dragging =
        look?.draggingBackground ?? colors.primary.withValues(alpha: 0.06);

    final zone = PressLook(
      onPressed: disabled ? null : onTapDropZone,
      builder: (context, hovered, focused, pressed) {
        final active = isDragging && !disabled;
        return CustomPaint(
          foregroundPainter: DashedBorderPainter(
            color: active
                ? look?.draggingBorderColor ?? colors.primary
                : hovered || pressed
                ? look?.hoverBorderColor ??
                      colors.mutedForeground.withValues(alpha: 0.7)
                : look?.borderColor ??
                      colors.mutedForeground.withValues(alpha: 0.4),
            width: look?.borderWidth ?? theme.borderWidth.clamp(1, 4),
            borderRadius: radius,
          ),
          child: AnimatedContainer(
            duration: motionOf(context),
            curve: theme.motionCurve,
            width: double.infinity,
            padding:
                look?.padding ??
                EdgeInsets.symmetric(
                  horizontal: theme.spacingXl,
                  vertical: theme.spacingXl + theme.spacingSm,
                ),
            decoration: BoxDecoration(
              color: active
                  ? dragging
                  : pressed
                  ? look?.pressedBackground ??
                        look?.hoverBackground ??
                        colors.muted
                  : hovered
                  ? hover
                  : look?.background ?? hover.withValues(alpha: 0),
              borderRadius: radius,
            ),
            foregroundDecoration: focusRing(
              shown: focused,
              color: look?.focusRingColor ?? colors.ring,
              width: look?.focusRingWidth ?? theme.focusRingWidth,
              borderRadius: radius,
            ),
            child: dropZoneChild ?? _instructions(theme, look),
          ),
        );
      },
    );

    if (disabled) {
      return MouseRegion(
        cursor: SystemMouseCursors.forbidden,
        child: Opacity(opacity: theme.disabledOpacity, child: zone),
      );
    }
    if (tooltipMessage.isEmpty) return zone;
    return Tooltip(
      message: tooltipMessage,
      // The text inside already says it.
      excludeFromSemantics: dropZoneChild == null,
      child: zone,
    );
  }

  Widget _instructions(
    RefractionThemeData theme,
    RefractionFileUploadStyle? look,
  ) {
    final type = theme.resolvedTypography;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _tile(theme, look, Icons.upload_file, extent: 40, iconSize: 20),
        SizedBox(height: theme.spacingMd),
        Text(
          'Drop files here or click to upload',
          style: type.label
              .copyWith(color: theme.colors.foreground)
              .merge(look?.titleStyle),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: theme.spacingXs),
        Text(
          'Any file type is supported',
          style: _hint(theme, look),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  TextStyle _hint(RefractionThemeData theme, RefractionFileUploadStyle? look) =>
      theme.resolvedTypography.caption
          .copyWith(color: theme.colors.mutedForeground)
          .merge(look?.hintStyle);

  Widget _tile(
    RefractionThemeData theme,
    RefractionFileUploadStyle? look,
    IconData icon, {
    required double extent,
    required double iconSize,
    Color? color,
  }) => Container(
    width: extent,
    height: extent,
    decoration: BoxDecoration(
      color: look?.iconBackground ?? theme.colors.muted,
      borderRadius:
          look?.iconBorderRadius ?? BorderRadius.circular(theme.radiusMd),
    ),
    child: Icon(
      icon,
      size: iconSize,
      color: color ?? look?.iconColor ?? theme.colors.mutedForeground,
    ),
  );

  Widget _item(
    RefractionThemeData theme,
    RefractionFileUploadStyle? look,
    RefractionFileEntry file,
  ) {
    final colors = theme.colors;
    final isError = file.status == RefractionFileStatus.error;
    final isComplete = file.status == RefractionFileStatus.complete;
    final isUploading = file.status == RefractionFileStatus.uploading;
    final errorColor = look?.errorColor ?? colors.destructiveText;
    final padding =
        look?.itemPadding ??
        EdgeInsets.symmetric(
          horizontal: theme.spacingMd,
          vertical: theme.spacingSm + 2,
        );
    final hint = _hint(theme, look);
    final canRemove = onRemoveFile != null || onFilesChange != null;
    final canRetry = isError && onRetryFile != null;
    final percent = '${(file.progress.clamp(0.0, 1.0) * 100).round()}%';

    return Container(
      // A button brings its own room, and so sits further out.
      padding: canRemove || canRetry
          ? padding.copyWith(right: padding.right / 3)
          : padding,
      decoration: BoxDecoration(
        color: look?.itemBackground ?? colors.card,
        borderRadius:
            look?.itemBorderRadius ?? BorderRadius.circular(theme.radiusLg),
        border: Border.all(
          color: look?.itemBorderColor ?? colors.border,
          width: theme.borderWidth,
        ),
      ),
      child: Row(
        children: [
          Semantics(
            label: isComplete ? 'Uploaded' : null,
            child: _tile(
              theme,
              look,
              isError
                  ? Icons.error
                  : isComplete
                  ? Icons.check_circle
                  : Icons.insert_drive_file,
              extent: 32,
              iconSize: 16,
              color: isError
                  ? errorColor
                  : isComplete
                  ? look?.successColor ?? colors.successText
                  : null,
            ),
          ),
          SizedBox(width: theme.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  file.name,
                  style: theme.resolvedTypography.label
                      .copyWith(color: colors.foreground)
                      .merge(look?.nameStyle),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_formatFileSize(file.size), style: hint),
                    if (isUploading)
                      ExcludeSemantics(
                        child: Text(
                          percent,
                          style: hint.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                  ],
                ),
                if (isError && file.error != null) ...[
                  const SizedBox(height: 2),
                  Semantics(
                    container: true,
                    liveRegion: true,
                    child: Text(
                      file.error!,
                      style: hint.copyWith(color: errorColor),
                    ),
                  ),
                ],
                if (isUploading) ...[
                  SizedBox(height: theme.spacingSm),
                  Semantics(
                    label: 'Uploading ${file.name}',
                    value: percent,
                    child: _progressBar(theme, look, file.progress),
                  ),
                ],
              ],
            ),
          ),
          // The keys keep the two apart: without them the focus of a retry
          // button that goes away would land on the one that removes the file.
          if (canRetry)
            Padding(
              key: const ValueKey('retry'),
              padding: EdgeInsetsDirectional.only(start: theme.spacingXs),
              child: RefractionIconButton(
                icon: const Icon(Icons.refresh),
                label: 'Retry ${file.name}',
                size: RefractionIconButtonSize.xs,
                showTooltip: false,
                onPressed: () => _retry(file),
              ),
            ),
          if (canRemove)
            Padding(
              key: const ValueKey('remove'),
              padding: EdgeInsetsDirectional.only(start: theme.spacingXs),
              child: RefractionIconButton(
                icon: const Icon(Icons.close),
                label: 'Remove ${file.name}',
                size: RefractionIconButtonSize.xs,
                showTooltip: false,
                onPressed: () => _remove(file),
              ),
            ),
        ],
      ),
    );
  }

  Widget _progressBar(
    RefractionThemeData theme,
    RefractionFileUploadStyle? look,
    double progress,
  ) => Container(
    height: look?.progressHeight ?? 4,
    clipBehavior: Clip.antiAlias,
    decoration: ShapeDecoration(
      color:
          look?.progressBackground ??
          theme.colors.foreground.withValues(alpha: 0.1),
      shape: const StadiumBorder(),
    ),
    alignment: AlignmentDirectional.centerStart,
    child: FractionallySizedBox(
      widthFactor: progress.clamp(0.0, 1.0),
      heightFactor: 1,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: look?.progressColor ?? theme.colors.primary,
          shape: const StadiumBorder(),
        ),
      ),
    ),
  );
}
