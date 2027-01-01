/// Long pastes as one token that stands for the whole text: when a paste is
/// one, and how a value with such tokens reads in full.
library;

import 'composer_types.dart';

/// The [ComposerToken.type] of a collapsed paste.
const composerPasteTokenType = 'paste';

/// The lines of [text]; a Windows line break counts once.
int countPastedLines(String text) =>
    text.replaceAll('\r\n', '\n').split('\n').length;

/// Whether a paste of [text] becomes one token by [rules].
bool shouldCollapsePaste(String text, ComposerPasteCollapse? rules) =>
    rules != null &&
    text.trim().isNotEmpty &&
    (countPastedLines(text) >= rules.minLines || text.length >= rules.minChars);

/// [value] with every token that stands for other text written out, and where
/// each token is in it. [tokens] are in order.
ComposerDocument expandComposerTokens(
  String value,
  List<ComposerToken> tokens,
) {
  final text = StringBuffer();
  final expanded = <ComposerToken>[];
  var cursor = 0;
  for (final token in tokens) {
    text.write(value.substring(cursor, token.start));
    final display = token.expandsTo ?? token.display;
    expanded.add(
      ComposerToken(
        type: token.type,
        id: token.id,
        display: display,
        start: text.length,
      ),
    );
    text.write(display);
    cursor = token.end;
  }
  text.write(value.substring(cursor));
  return ComposerDocument(
    plainText: text.toString(),
    tokens: List.unmodifiable(expanded),
  );
}
