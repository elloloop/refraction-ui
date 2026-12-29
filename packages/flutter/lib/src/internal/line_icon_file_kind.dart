import 'file_info.dart';
import 'line_icons.dart';

/// The icon of a kind of file, the same wherever a file is listed.
RefractionIconShape fileKindShape(RefractionFileKind kind) => switch (kind) {
  RefractionFileKind.image => RefractionIcons.fileImage,
  RefractionFileKind.video => RefractionIcons.fileVideo,
  RefractionFileKind.audio => RefractionIcons.fileAudio,
  RefractionFileKind.pdf => RefractionIcons.filePdf,
  RefractionFileKind.archive => RefractionIcons.fileArchive,
  RefractionFileKind.code => RefractionIcons.fileCode,
  RefractionFileKind.spreadsheet => RefractionIcons.fileSpreadsheet,
  RefractionFileKind.document => RefractionIcons.fileDocument,
  RefractionFileKind.presentation => RefractionIcons.filePresentation,
  RefractionFileKind.text => RefractionIcons.fileText,
  RefractionFileKind.other => RefractionIcons.fileOther,
};
